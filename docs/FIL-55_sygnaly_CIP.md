# FIL-55: sygnały integracji ze stacją CIP (FillerProcessCom)

Porównanie pól `FillerProcessComCommand` (CIP → filler) i `FillerProcessComStatus` (filler → CIP) ze specyfikacją `Filler_Integration.xlsx` (arkusze „Table Signals” i „CIP sequence”). Stan kodu: FL1 = FL2, 21.12.2026.

## Jak to dziś działa

- Stacja CIP wymienia dane z fillerem przez OPC UA. Na FL1 w symbolach jest `GVL_FillerProcess.FillerProcessCom`; na FL2 tej zmiennej w symbolach nie ma.
- `worker_MES_Sim` (akcja `ProcessComSimulation_Signals`) działa tylko przy `machine.lineConfig.MES = SIMULATION`. Robi trzy rzeczy:
  1. symuluje stację CIP: zapisuje `Command` (heartbeat, CIPInProgress, czasy, etap);
  2. przepisuje `Command` → `CIP_Inputs` (CIP_End, CIP_Ready, CIP_running, CIP_Purge_ready, CIP_BlowReady, CIP_Route_ok, czasy) – wiele z nich na stałe TRUE;
  3. przepisuje `CIP_Outputs` i stan maszyny → `Status` (ReadyForCIP, RequestToPurgeToTote, RunPermissive, zawory itd.).
- **Poza symulacją punkty 2 i 3 nie są wykonywane przez nic.** Na prawdziwej maszynie `CIP_Inputs` (z których korzysta logika mycia) i `Status` (który czyta stacja CIP) zostają zerowe, poza `Status.Heartbeat` (`worker_CIP_Comm`) i `Status.OilFlushInProgress`.

## Status (filler → CIP), 40 pól

| Sygnał w specyfikacji | Pole | Dziś | Propozycja |
|---|---|---|---|
| Heartbeat | `Heartbeat` | `worker_CIP_Comm` | zostaje |
| Filler Ready for CIP | `FillerReadyForCIP` | tylko symulacja (`CIP_Outputs.CIP_ready`) | zostaje, wypełniać w logice produkcyjnej |
| Filler Ready for Pig | `FillerReadyForPig` | tylko symulacja (= `RequestToPig`) | zostaje, wypełniać w logice produkcyjnej (warunek do ustalenia) |
| Filler Product request | `FillerReadyForProduct` | tylko symulacja | zostaje, wypełniać w logice produkcyjnej |
| Run permissive during CIP | `RunPermissive` | tylko symulacja | zostaje, wypełniać w logice produkcyjnej. Uwaga: specyfikacja mówi „True przy niskim poziomie w zbiorniku podczas CIP”, a symulacja liczy co innego |
| Request to Purge | `RequestToPurgeToTote` | tylko symulacja (`CIP_Outputs.CIP_purge_request`) | zostaje, wypełniać w logice produkcyjnej |
| – (oil flush, opcja) | `OilFlushInProgress` | `worker_tank_oilFlush`, HMI `FL_CIP_signals.5` | do decyzji |
| – | `SideBowlLevelHiHi`, `SpeedBPM`, `FillerReadyForFlush`, `EStopActive`, `RequestToOpenDrainValve`, `TankLevel`, `ProductionSetpoint`, 15 pól zaworów (`*ValveOpen/Closed/Faulted`) | tylko symulacja | usunąć |
| – | `ProductCodeConfirmation`, `ConfirmationCodeRequestAcknowledged`, `VentingWay1/2`, `VentingDrain`, `RequestToBlowing`, `CIP_Stage_running`, `TankPressure`, `CIPStage`, `OilFlushComplete`, `OilFlush_Drain` | brak odwołań | usunąć |

## Command (CIP → filler), 56 pól

| Sygnał w specyfikacji | Pole | Dziś | Propozycja |
|---|---|---|---|
| Heartbeat | `Heartbeat` | `worker_CIP_Comm` | zostaje |
| CIP in Progress | `CIPInProgress` | `worker_autoCleaning`, HMI | zostaje |
| PIG in Progress | `PigInProgress` | `worker_production` (koniec produkcji) | zostaje |
| PIG finished | – (brak pola) | `worker_production` używa `RequestToPig` + `PigInProgress`: oba FALSE = koniec | do decyzji: mapowanie na `RequestToPig` / nowe pole |
| Product Delivery in Progress | `ProductDeliveryInProgress` | brak odwołań | zostaje (sprawdzanie wzrostu poziomu – osobne zadanie) |
| Time Remaining in CIP | `TimeRemainingInCIP` | mycie, HMI | zostaje |
| CIP Total stage time | `TotalCIPStageTime` | mycie, HMI | zostaje |
| Ready for purge | `PurgeToToteFillerRequestAcknowledged` | brak odwołań | zostaje, podpiąć do `CIP_Inputs.CIP_Purge_ready` |
| Current CIP Stage 1–7 (arkusz „CIP sequence”) | `CurrentCIPStage` | HMI | zostaje (7 = CIP end → `CIP_End`?) |
| – | `RequestToPig` | `worker_production` | do decyzji (patrz PIG finished) |
| – | `RequestToCIP`, `CIPProcessState` | tylko HMI (`MB_REFRESH_Tank`) | do decyzji |
| – | `OilFlushReadyToStart` | HMI `FL_CIP_signals.4` | do decyzji (opcja oil flush) |
| – (Flush usunięty w FIL-50) | `RequestToFlush`, `FlushInProgress`, `CurrentFlushStage`, `TimeRemainingFlushing`, `TotalFlushStageTime`, `FlushingProcessState` | HMI i warunki `TimeRemainingFlushing = 0 OR …` w workerach mycia | usunąć razem z warunkami i gałęzią Flush w `MB_REFRESH_Tank` |
| – | `CIPDestination` | tylko symulacja | usunąć |
| – | pozostałe 30 pól (Pig/RelayTank/FeedPump/ProductCode/receptury `*_Bypass/Sprayballs`, `ReadyToBlow`, `HandshakeConuter` …) | brak odwołań | usunąć |

## Otwarte pytania (stan przed decyzjami)

1. PIG: jak sygnały „PIG in Progress” i „PIG finished” mają się do `RequestToPig` i `PigInProgress` w `worker_production`?
2. Skąd w produkcji mają się brać `CIP_Inputs` (`CIP_End`, `CIP_Ready`, `CIP_running`, `CIP_Purge_ready`, `CIP_BlowReady`, `CIP_Route_ok`)? Specyfikacja ich nie ma. Propozycja: liczyć je z `Command` w `worker_CIP_Comm` (np. `CIP_End` = `CurrentCIPStage = 7`, `CIP_Purge_ready` = `PurgeToToteFillerRequestAcknowledged`).
3. Oil flush, `RequestToCIP`, `CIPProcessState`: zostają (HMI) czy usuwamy?
4. Specyfikacja ma osobne sygnały Filler 1 / Filler 2. Czy każdy filler ma własną `FillerProcessCom` (FL2 nie ma jej w symbolach OPC UA)?

## Decyzje i wykonanie (21.12.2026)

1. PIG: na razie bez pola „PIG finished”; zostają `RequestToPig` i `PigInProgress` (koniec = oba FALSE).
2. `CurrentCIPStage` usunięty. Nowe pole `Command.CIP_End`, przepisywane w `worker_CIP_Comm` na `CIP_Inputs.CIP_End`. Tam też `PurgeToToteFillerRequestAcknowledged` → `CIP_Inputs.CIP_Purge_ready`.
3. Oil flush (`OilFlushReadyToStart`, `OilFlushInProgress`), `RequestToCIP`, `CIPProcessState`: usunięte.
4. Medium komunikacji ze stacją CIP (OPC UA / NVL / EtherNet/IP) ustalone zostanie przy integracji; symbole OPC UA bez zmian.

**Command po zmianach (9 pól):** `Heartbeat`, `CIPInProgress`, `CIP_End`, `RequestToPig`, `PigInProgress`, `ProductDeliveryInProgress`, `TimeRemainingInCIP`, `TotalCIPStageTime`, `PurgeToToteFillerRequestAcknowledged`.

**Status po zmianach (6 pól):** `Heartbeat`, `FillerReadyForCIP`, `FillerReadyForPig`, `FillerReadyForProduct`, `RunPermissive`, `RequestToPurgeToTote` – wypełniane w `worker_CIP_Comm` (także poza SIMULATION), formuły przeniesione z symulacji bez zmian. `RunPermissive` nadal wg formuły z symulacji (produkt podawany lub filler gotowy do CIP), a nie wg opisu ze specyfikacji (niski poziom podczas CIP) – do ustalenia.

**Pozostaje otwarte:** `CIP_Inputs.CIP_Ready`, `CIP_running`, `CIP_BlowReady`, `CIP_Route_ok`, `CIP_Return_pump_running` nadal ustawia tylko symulacja (stałe TRUE); w produkcji nie mają źródła, a specyfikacja ich nie ma.
