# FIL-50: minimalna lista sygnałów filler ↔ stacja CIP / line control

Źródło docelowe: `Filler_Integration.xlsx` (arkusze „Table Signals” i „CIP sequence”), 2026-12-16.
Stan obecny: FL1 (FL2 identyczny). Propozycja – do akceptacji, kod bez zmian.

## 1. Stan obecny w PLC – trzy warstwy

| Warstwa | Gdzie | Ile | Skąd dane |
|---|---|---|---|
| `FillerProcessCom.Command` / `.Status` | `MACHINE_MES/PROCESS/JONESBORO/*.struct`, `GVL_FillerProcess` | ok. 55 + 40 pól | interfejs MES Jonesboro (do usunięcia w FIL-45); dziś zasila go tylko `worker_MES_Sim` |
| `CIP_Inputs : CIP_IN` / `CIP_Outputs : CIP_OUT` | `TANK_AUTO_CLEAN/CIP_struct` | 16 + 14 | wejścia pisze tylko symulacja (`ProcessComSimulation_Signals`); `CIP_BlowReady`, `CIP_Stage`, `CIP_OilFlushStarted` nie są pisane nigdzie |
| zmienne luźne | GVL | 5 | `CIP_BypassCleaning_stage`, `CIP_TankCleaning_stage`, `CIP_NozzlesCleaning_stage`, `CIP_Drain_Stage`, `CIP_DrainValveOpen` – tylko symulacja |

Dodatkowo `opcUA_CIP_Inputs/Outputs` (kopia dla OPC UA).

## 2. Lista docelowa (z pliku) – jedna struktura na filler

Ten sam kod w FL1 i FL2: każdy filler ma własny zestaw (bez numeru fillera w nazwie). Typy do potwierdzenia.

**Filler → CIP / line control (`ST_CipOut`)**

| Sygnał | Typ | Znaczenie (z pliku) | Źródło w PLC dziś |
|---|---|---|---|
| `Heartbeat` | BOOL | kontrola komunikacji | `FillerProcessCom.Status.Heartbeat` (nieużywany) – nowy toggle 1 s |
| `ReadyForCIP` | BOOL | stacja CIP może myć ten filler | `CIP_Outputs.CIP_ready` (dziś ustawiany w trakcie sekwencji, po ustawieniu ciśnienia) |
| `ReadyForPig` | BOOL | można wpuścić PIG do fillera | `Status.FillerReadyForPig` (dziś = echo `RequestToPig`) |
| `ProductRequest` | BOOL | filler gotowy do napełniania – żądanie produktu | `Status.FillerReadyForProduct` |
| `RunPermissive` | BOOL | sterowanie poziomem w CIP: TRUE = niski poziom, FALSE = wysoki (pauza pompy CIP) | `Status.RunPermissive` / `io.out.RunPermissive` (`WORK_TANK_AUTO`) |
| `RequestToPurge` | BOOL | żądanie opróżnienia/odpowietrzenia – produkt na dren | `CIP_Outputs.CIP_purge_request` / `Status.RequestToPurgeToTote` |

**CIP / line control → filler (`ST_CipIn`)**

| Sygnał | Typ | Znaczenie (z pliku) | Zastępuje dziś |
|---|---|---|---|
| `Heartbeat` | BOOL | kontrola komunikacji | – (nowy watchdog → alarm) |
| `CipInProgress` | BOOL | CIP pracuje – start sekwencji mycia w fillerze | `CIP_running`, `CIP_Ready`, `CIP_Route_ok`, `Command.CIPInProgress` |
| `PigInProgress` | BOOL | przygotowanie do końca produkcji | `Command.PigInProgress` |
| `PigFinished` | BOOL | start stanu PackML Completing | nowy |
| `ProductDeliveryInProgress` | BOOL | potwierdzenie podawania produktu – kontrola, czy poziom rośnie | `Command.ProductDeliveryInProgress` |
| `CipTimeRemaining` | DINT [s] | czas do końca bieżącego etapu CIP | `CIP_remaining_time_stage`, `Command.TimeRemainingInCIP` |
| `CipStageTotalTime` | DINT [s] | stały czas bieżącego etapu CIP | `CIP_total_time`, `Command.TotalCIPStageTime` |
| `ReadyForPurge` | BOOL | line control gotowy przyjąć produkt z drenu | `CIP_Purge_ready`, `Command.PurgeToToteFillerRequestAcknowledged` |

Razem 6 + 8 sygnałów na filler (dziś ok. 30 w `CIP_IN/OUT` + 96 w `FillerProcessCom` + 5 luźnych).

## 3. Co filler liczy sam (zamiast sygnałów z CIP)

Zgodnie z arkuszem „CIP sequence” podział etapu robi PLC fillera z `CipStageTotalTime` i `CipTimeRemaining`:

| Etap w fillerze | Udział czasu etapu CIP | Zawory | Zastępuje |
|---|---|---|---|
| Bypass (przyłącze): D → A+F → A+N+O → P → R → S | 30 % (parametr HMI) | jak dziś `FB_CLEAN_CONNECTION` | `CIP_BypassCleaning_stage` |
| Zbiornik: T, H, I (+F) | 30 % | `FB_TANK_CLEANING` | `CIP_TankCleaning_stage` |
| Dysze: kolejno | 40 % (reszta czasu) | `FB_CLEAN_NOZZLES` | `CIP_NozzlesCleaning_stage` |
| Spust / dren | gdy CIP przechodzi do drenu (patrz P1) | – | `CIP_Drain_Stage`, `CIP_DrainValveOpen` |
| Przedmuch wewnętrzny | po końcu CIP (patrz P1) | `FB_BLOW_NOZZLES` | `CIP_End`, `CIP_BlowReady` |

Przykład z pliku: etap 240 s → bypass 72 s, zbiornik 72 s, dysze 96 s. Każdy etap CIP (hot rinse, wash, cold rinse, sanitize) powtarza ten sam podział.
To rozstrzyga K1 z `FIL-50_sekwencje_mycia.md`: kolejność ustala PLC, a stacja CIP podaje tylko „pracuję” i czasy. K2 też znika: `CIP_BlowReady` nie jest potrzebny.

## 4. Do usunięcia

- **Wejścia `CIP_IN`:** `CIP_Ready`, `CIP_Route_ok`, `CIP_Return_pump_running`, `CIP_State`, `CIP_Stage`, `CIP_BypassStage`, `CIP_TankStage`, `CIP_NozzlesStage`, `CIP_BlowReady`, `CIP_OilFlushStarted`, `CIP_remaining_time` (całkowity), `CIP_End` (wyliczany lokalnie).
- **Wyjścia `CIP_OUT`:** `CIP_return_pump_cmd`, `CIP_supply`, `CIP_open_drain`, `CIP_blow_request`, `CIP_ready_next_stage`, `CIP_Circuit`, `CIP_Object`, `CIP_pump_speed`, `CIP_return_pump_speed`, oraz sygnały oil flush (`CIP_Ready_for_OilFlush`, `CIP_OilFlush_Completed`, `CIP_OilFlush_Drain`) – patrz P4.
- Uwaga: `CIP_supply` i `CIP_ready` sterują dziś też wyjściem `ExternalPump` (`worker_cip_ds`) – zostaną zastąpione wewnętrznym stanem sekwencji mycia.
- **Luźne:** `CIP_*_stage`, `CIP_DrainValveOpen`.
- **`FillerProcessCom`** (Jonesboro) w całości, razem z FIL-45; mapowanie do HMI (`MB_REFRESH_Tank`: `FL_CIP_remaining_time`, stany pigging) przepiąć na nowe struktury.

## 5. Pytania / luki w pliku

- **P1. Dren i koniec CIP.** Arkusz „CIP sequence” używa „CIP Draining”, „CIP End” i „Current CIP Stage (1=Air blow … 6=Drain, 7=End)”, ale tej zmiennej nie ma w „Table Signals”. Propozycja: dodać `CipStage : DINT` (1–7) albo przyjąć: koniec CIP = zbocze opadające `CipInProgress`, dren = `CipTimeRemaining = 0` przy `CipInProgress`. Co wybieramy?
- **P2. Literówki w pliku:** w „To Filler” dwa razy „CIP in Progress – Filler 1” i dwa razy „PIG in Progress – Filler 2”; opisy „Product Delivery”, „Time Remaining” i „Total stage time” dla Filler 2 mówią „Filler 1”. Zakładam: po jednym sygnale na każdy filler.
- **P3. Medium i adresacja.** Czy to EtherNet/IP z line control (arkusz „0 – Standard Array”, DINT[10] `CommInFiller/CommOutFiller`) i czy każdy filler ma własne połączenie? Jeśli line control rozmawia tylko z FL1, FL1 musi przekazywać sygnały FL2 przez NVL (dodatkowe opóźnienie).
- **P4. Oil flush** (`CIP_OilFlushStarted`, `CIP_Ready_for_OilFlush` …) nie ma w pliku – usuwamy oil flush z PLC (w HMI menu jest nieaktywne)?
- **P5. Flushing** (`RequestToFlush`, `FlushInProgress`, `TimeRemainingFlushing`) nie ma w pliku – czy płukanie produktem/wodą jest jednym z etapów CIP (`CipInProgress`), czy znika?
- **P6. Odpowietrzanie** używa dziś `CIP_Purge_ready`. W nowej liście: `RequestToPurge` → `ReadyForPurge` – tak samo dla odpowietrzania i opróżniania (zgodnie z opisem w pliku)?
- **P7. „Standard Array”** (prędkości, tryby, liczniki, heartbeat bit 7.31) – to osobny interfejs line control, poza CIP. Wchodzi do tego samego zadania czy osobno?

## 6. Decyzje (16.12.2026) i zmiany w kodzie

**Odpowiedzi:**
- **P1.** Dren zaczyna się po `CIP_End` i trwa czas z HMI, potem następuje przedmuch.
- **P2.** Literówki potwierdzone: powinno być „CIP in Progress – Filler 1/2” i „PIG in Progress – Filler 1/2”.
- **P3.** Integracja zostanie ustalona później. Na teraz jest symulator etapów do testów mycia bez stacji CIP.
- **P4.** Oil flush zostaje jako opcja, ale nie jest obsługiwany.
- **P5.** Flushing usunięty, zostaje tylko CIP.
- **Wybór etapu:** filler sam dzieli czas etapu CIP. Przyłącze (bypass) 30 %, zbiornik 30 %, dysze reszta.
- **Parametr drenu:** na razie tylko w PLC (`%MW3110`). Menu HMI zostanie dodane później.
- **Symulator:** działa automatycznie przy `lineConfig.MES = SIMULATION`.

**`worker_autoCleaning` (FL1 = FL2):**
- **Flagi etapów** `CIP_BypassCleaning_stage` / `CIP_TankCleaning_stage` / `CIP_NozzlesCleaning_stage` liczy filler z `CIPInProgress`, `TotalCIPStageTime` i `TimeRemainingInCIP`:
  - udział upłyniętego czasu etapu `< rCipSplitBypass` → przyłącze;
  - `< rCipSplitBypass + rCipSplitTank` → zbiornik;
  - reszta → dysze.
  - Gdy brak CIP, czas = 0 albo jest `CIP_End`, żaden etap nie jest aktywny.
  - Flagi dalej sterują `StageEnd` w `WORK_TANK_DRIVES`.
- **SELECT_STAGE (60):**
  - `CIP_End` → DRAIN_OPEN_ALL;
  - inaczej etap wg flag: przyłącze / zbiornik / dysze.
  - Każdy etap po zakończeniu wraca do 60. Między etapami CIP (czas = 0) sekwencja czeka w 60.
- **Usunięte:**
  - gałąź Flush (`RequestToFlush`, `TimeRemainingFlushing`);
  - `RequestToCIP`;
  - martwe kroki 500–505 (WAIT_TIME_END, COMM_DELAY, CHECK_TIME_REMAINING, CHECK_PROCESS_STATE) wraz z wartościami w `E_AutoCleaningStep`;
  - zmienna `CIP_Drain_Stage`.
- **DRAIN_OPEN_ALL (600)** otwiera zawory i dysze na `wMB_AutoClean_DrainTime` (`%MW3110`, [s], 0 = 30 s), potem przechodzi do DRAIN_CLOSE_ALL (605) → BLOWING_START (510).

**Symulator stacji CIP** (`worker_MES_Sim` / `ProcessComSimulation_Signals`):
- Odpowiada na `ReadyForCIP` fillera (`CIP_Outputs.CIP_ready`).
- Wystawia:
  - `CIPInProgress`;
  - `TotalCIPStageTime` [s];
  - `TimeRemainingInCIP` (odliczany);
  - `CurrentCIPStage` 2…5;
  - po ostatnim etapie `CIP_End`;
  - `CIP_BlowReady` jest zawsze TRUE (zmiana z 17.12.2026, opis niżej).
- Bez `CIP_BlowReady` `FB_BLOW_NOZZLES` stoi w WAIT_CIP_BLOW_READY.
- Ustawienia online:
  - `tSimCipStageTime` (domyślnie 3 min);
  - `iSimCipStages` (2);
  - `tSimCipStageGap` (5 s).
- Spadek `ReadyForCIP` (STOP, ERROR, koniec przedmuchu) cofa symulator do stanu spoczynku.
- Symulator nie ustawia już flag etapów ani `CIP_Drain_Stage`.

**Zostaje na później (integracja):**
- mapowanie sygnałów z pliku na `CIP_Inputs` (`CIP_End`, `CIP_BlowReady`, `CIP_running`, `CIP_Ready`, `CIP_Route_ok`, `CIP_DrainValveOpen`);
- Flush w ręcznych workerach `worker_connection_cleaning`, `worker_tank_cleaning`, `worker_nozzles_cleaning` oraz w `MB_REFRESH_Tank`;
- `rCipSplitBypass` / `rCipSplitTank` jako parametry HMI;
- menu HMI dla `%MW3110` (Modbus 403111).

## 7. Mycie kolektora przeniesione do mycia dysz (16.12.2026)

**`FB_CLEAN_CONNECTION`:**
- Po CLEAN_INLET (220) sekwencja zamyka F i przechodzi do CHECK_STAGE_END.
- Kroki OPEN_MANIFOLD_O … CLEAN_MANIFOLD_S (230–305) zostają w kodzie, ale są pomijane.

**`FB_CLEAN_NOZZLES`:**
- OPEN_INLET_VALVE (110) nie otwiera już N.
- Potem dla sekcji O, P, R, S po kolei:
  1. **MANIFOLD_WAIT_LVL_MAX (150):** N zamknięty, czekanie na poziom ≥ `setTankLvlMax`.
  2. **MANIFOLD_OPEN (160):** otwarcie N i zaworu sekcji.
  3. **MANIFOLD_CLEAN (170):** mycie sekcji raz przez `wMB_ManifoldCleaningTime`. Gdy poziom spadnie poniżej `setTankLvlMin`, N się zamyka, czas jest wstrzymany (pamiętany w `timManifoldDone`), a sekwencja wraca do 150.
  4. **MANIFOLD_CLOSE (180):** zamknięcie zaworu sekcji.
- Po sekcji S sekwencja przechodzi do istniejącego CLOSE_MANIFOLD_VALVES (230): otwiera J1/J2, potem mycie dysz. N zostaje otwarty, jak wcześniej.
- `maintainTankLevel()` działa we wszystkich krokach kolektora.
- `StageEnd` w krokach kolektora → STAGE_END_OPEN_INLET_DRAIN.

## 8. Opróżnianie: sekcje kolektora i dysze pojedynczo (16.12.2026)

Zmiany w `FB_TANK_EMPTYING` (`workEmptying`), po opróżnieniu zbiornika przez F:

- **Spust przez F (zmiana 29.12.2026):** czas pochodzi z `wMB_TankClean_EmptyingDrainTime` (%MW3112, [s]). Przy 0 etap jest pomijany: A zostaje zamknięty, F otwiera się i od razu zaczyna się opróżnianie zbiornika z regulacją ciśnienia. W czasie spustu A jest otwarty, a zbiornik bez ciśnienia. Regulacja ciśnienia startuje dopiero po zamknięciu A (SET_PRESSURE, 205). Kroki WAIT_PRESSURE_OK (30) i DRAIN_SET_PRESSURE (120) usunięte.
- **OPEN_MANIFOLD_VALVES (310):** zamyka F, otwiera N, J1 i J2. Zaworów O–S już nie otwiera.
- **Sekcje kolektora (312–316), po kolei N+O, N+P, N+R, N+S:** otwarcie zaworu sekcji, opróżnianie przez `timDrainingBySection`, zamknięcie.
  - Czas pochodzi z `wMB_TankClean_EmptyingSectionTime` (%MW3111, [s], 0 = 5 s).
  - Czas liczy się tylko przy `CIP_Purge_ready`.
- **Dysze (320–335):** otwarta jest tylko jedna dysza, od 1 do `iNrNozzlesInMachine`.
  - Każda opróżnia przez `timDrainingByNozzle`; to `wMB_TankClean_EmptyingNozzleTime`, teraz liczony **na dyszę**.
  - Dysza jest otwarta tylko przy `CIP_Purge_ready`.
  - Po zamknięciu dyszy jest 0,5 s przerwy przed następną.
- **Usunięte:** sprawdzanie `xAllNozzleOpen` na sztywno dla 32 dysz.

## 9. FIL-50b: zatrzymanie bez rozlewania (16.12.2026)

Kolektor myjący dysz to odcinek między zaworami J a wylewkami, uszczelniany przez `sealingCleanValve`. Ciecz płynie przez niego tylko w Emptying i Nozzle Cleaning.

Do tej pory stop albo alarm od razu zamykał wszystkie zawory i zwalniał uszczelnienie. Kolektor zostawał pod ciśnieniem, więc ciecz się rozlewała.

**Nowe zachowanie przy stopie lub alarmie, gdy emergency jest OK:**

1. Wszystkie zawory się zamykają, oprócz J1/J2. Dysze też się zamykają.
2. J1 i J2 zostają otwarte jeszcze przez **10 s**, aż z kolektora zejdzie ciśnienie.
3. Dopiero potem zamykają się J1/J2 i zwalnia się uszczelnienie.

**Brak emergency (`machine.state.emergencyDelayed = FALSE`)** zatrzymuje wszystko od razu, także w trakcie tych 10 s.

| Miejsce | Zmiana |
|---|---|
| `FB_CLEAN_NOZZLES` | ERROR (tu trafia stop i alarm) nie zamyka J1/J2. Jeśli J był otwarty i emergency jest OK, przechodzi do nowego kroku `COLLECTOR_RELEASE` (1005): dysze zamknięte, J1/J2 otwarte 10 s, potem `END_CLOSE_VALVES`. |
| `FB_TANK_EMPTYING` | `END_STOP_VALVES` nie zamyka J1/J2 od razu. Przy stopie lub alarmie z otwartym J i emergency OK przechodzi do `COLLECTOR_RELEASE` (1005); zwykłe zakończenie i timeout zamykają J od razu. |
| Oba FB | Nowe wejście `xEmergencyOk` (podłączone w WORK_TANK_DRIVES do `machine.state.emergencyDelayed`). Nowe pole `state.collectorRelease` = trwa odciążanie. |
| `worker_nozzles_cleaning`, `worker_tank_emptying` (uruchamiane z HMI) | Krok END zwalnia uszczelnienie dopiero, gdy FB skończy odciążanie (`state.collectorRelease = FALSE`). Czeka co najmniej 0,5 s, maksymalnie 20 s. Bez emergency zwalnia od razu. |
| `worker_autoCleaning` STOP | STOP nie zamyka już J1/J2. `STOP_WAIT_PRESSURE` trwa 10 s zamiast 5 s i czeka, aż FB skończą odciążanie. `STOP_SEALING_VALVE` zwalnia uszczelnienie i zamyka J1/J2. |
| `worker_autoCleaning` ERROR | Jeśli uszczelnienie jest załączone i emergency jest OK, przechodzi do nowego kroku `ERROR_COLLECTOR_RELEASE` (5010): dysze zamknięte, J1/J2 otwarte 10 s, potem zwolnienie uszczelnienia i zamknięcie J. W przeciwnym razie wszystko jest wyłączane od razu. |

Czas 10 s jest stały w kodzie. Na razie nie ma dla niego parametru HMI.

## 10. FIL-50c: start, master/slave, utrata komunikacji (16.12.2026)

**Decyzje:**

1. **Brak etapu CIP:** CIP przerwał albo skończył się czas etapu bez `CIP_End`. Filler zostaje w `SELECT_STAGE`. Operator decyduje: wciska Stop na HMI albo czeka na wznowienie na stacji CIP. Nie ma timeoutu.
2. **Utrata komunikacji:** wszystkie sygnały od stacji CIP są zerowane. O stanie komunikacji decyduje `Heartbeat` z tabeli sygnałów.
3. **Start mycia:** tylko z HMI.
4. **Master/slave:** chodzi o filler i stację CIP.
   - W SIMULATION filler jest sam sobie masterem: symulator CIP odpowiada na `ReadyForCIP`.
   - Przy integracji ze stacją CIP filler jest slave: etapy i czasy przychodzą ze stacji.

**Zmiany w kodzie:**

| Miejsce | Zmiana |
|---|---|
| `MACHINE_MES/PROCESS/worker_CIP_Comm` (nowy, POU_Medium, po źródle sygnałów CIP) | **Filler → CIP:** `FillerProcessCom.Status.Heartbeat` zmienia stan co 1 s. **CIP → filler:** `FillerProcessCom.Command.Heartbeat` musi się zmienić co najmniej co `timHeartbeatTimeout` (5 s), inaczej `CIP_CommOk = FALSE`. Wtedy co cykl są zerowane `FillerProcessCom.Command`, `CIP_Inputs` i `CIP_DrainValveOpen`. |
| `GV_CIP_Signals` | Nowa zmienna `CIP_CommOk`. |
| `worker_MES_Sim` / `ProcessComSimulation_Signals` | Symuluje Heartbeat stacji CIP (zmiana stanu co 1 s). Zmienna testowa `xSimHeartbeatLost := TRUE` zatrzymuje heartbeat, czyli symuluje odłączenie komunikacji. Stan symulatora jest w zmiennych lokalnych i co cykl przepisywany do `Command` / `CIP_Inputs`, więc po powrocie komunikacji sygnały same wracają. |
| Integracja z fabryką | Worker mapujący sygnały stacji CIP ma być wywołany w POU_Medium **przed** `worker_CIP_Comm` i przepisywać sygnały co cykl. |

**Zachowanie przy utracie komunikacji w trakcie mycia:**
- `CIPInProgress = 0`, więc kończy się bieżący etap fillera i sekwencja wraca do `SELECT_STAGE`. Tam czeka.
- `CIP_ready` (`ReadyForCIP`) zostaje ustawiony.
- Po powrocie heartbeatu mycie toczy się dalej według czasu podanego przez stację.

## 11. Przedmuch: dmuchanie przez H, I, T, D przed spustem zbiornika (16.12.2026)

W `FB_BLOW_NOZZLES`, po osiągnięciu ciśnienia w zbiorniku (`WAIT_PRESSURE_OK`) i przed `TANK_BLOW_OPEN_DRAIN`, są nowe kroki:

| Krok | Działanie |
|---|---|
| `INLET_BLOW_OPEN` (40) | Otwiera H, I, T, D. Czeka na potwierdzenie otwarcia wszystkich czterech. |
| `INLET_BLOW` (50) | Dmuchanie przez `timInletBlow` = 30 s (stała w FB). |
| `INLET_BLOW_CLOSE` (60) | Zamyka H, I, T, D. Po potwierdzeniu zamknięcia przechodzi do `TANK_BLOW_OPEN_DRAIN`. |

- Dmuchanie odbywa się raz, przed pierwszym cyklem spustu przez F. Kolejne cykle spustu (`TANK_BLOW_NEXT_CYCLE`) go nie powtarzają.
- **Pauza:** przy utracie `CIP_BlowReady` blok przechodzi do pauzy, jak w pozostałych krokach przedmuchu.
- **Stop lub alarm:** blok przechodzi do `END_SET_BURKERT`, potem do `END_CLOSE_NOZZLES`. Ten krok zamyka teraz też I i T.
- `FB_BLOW_NOZZLES` ma nowe wejścia `vI_sprayBolls` i `vT_CIPValve`. Są podłączone w WORK_TANK_DRIVES.

## 12. `CIP_BlowReady` w symulacji zawsze TRUE (17.12.2026)

**Problem:** `FB_CLEAN_NOZZLES` w kroku `STAGE_END_OPEN_INLET_DRAIN` (koniec mycia dysz w każdym etapie CIP) czeka na `CIP_BlowReady`. Symulator dawał ten sygnał dopiero po ostatnim etapie CIP. Przy 2 lub więcej etapach filler stał na końcu mycia dysz w pierwszym etapie i pomijał kolejne.

**Zmiana:** symulator ustawia `CIP_BlowReady := TRUE` na stałe. Skutki:
- przedmuch (`FB_BLOW_NOZZLES`) rusza od razu po `CIP_End`;
- pauza przedmuchu przy utracie `CIP_BlowReady` nie występuje w symulacji.

**Do integracji z fabryką:** w tabeli sygnałów nie ma `CIP_BlowReady` (K2). Są dwie możliwości:
- worker mapujący sygnały stacji ustawia go na TRUE na stałe, tak jak symulator;
- czekanie na ten sygnał zostaje usunięte z `FB_CLEAN_NOZZLES` i `FB_BLOW_NOZZLES`.

## 13. Czas etapu CIP w symulatorze dobierany do mycia dysz (17.12.2026)

**Problem:** etap CIP w symulatorze trwał stałe 3 min. Na mycie dysz przypada 40 % etapu, czyli 72 s. Pełne mycie dysz przy parametrach receptury 55 trwa 4 × 2 s (sekcje) + 32 × (3 s + 0,5 s) = 120 s. Mycie kończyło się w okolicy dyszy 18, a każdy etap CIP zaczyna od dyszy 1, więc dysze 19–32 nie były myte.

**Zmiana (`worker_MES_Sim`, akcja `ProcessComSimulation_Signals`):** na starcie każdego etapu CIP symulator liczy czas etapu:
- mycie dysz z parametrów `FB_CLEAN_NOZZLES` = 4 × czas sekcji + dysze:
  - pojedynczo: 32 × (czas dyszy + 0,5 s);
  - po 8: 4 × (czas dyszy + 0,5 s);
  - wszystkie: tylko sekcje;
- udział dysz = 100 % − `rCipSplitBypass` − `rCipSplitTank` (z `worker_autoCleaning`);
- `tSimCipStageTime = MAX(tSimCipStageTimeMin, mycie dysz × rSimNozzleReserve / udział dysz)`.

Nowe zmienne (ustawiane online):
- `tSimCipStageTimeMin` = 3 min: minimalny czas etapu;
- `rSimNozzleReserve` = 1,25: zapas na czekanie na poziom i ruch zaworów.

Przy recepturze 55: 120 s × 1,25 / 40 % = 375 s, czyli etap 6 min 15 s. Mycie automatyczne z 2 etapami trwa ok. 14 min.

**Do integracji z fabryką:** czasy etapów podaje stacja CIP. Przy etapie 240 s z Filler_Integration.xlsx okno dysz ma 96 s, czyli mniej niż 120 s. Trzeba z Unileverem ustalić odpowiednio długie etapy albo zmienić parametry mycia dysz (czas dyszy, grupowanie, podział etapu).

## 14. Poprawki po przeglądzie symulacji mycia (17.12.2026)

Przegląd kroków na stronie `docs/symulacja_mycia_FL1.html`. Decyzje:

| # | Uwaga | Decyzja |
|---|---|---|
| 1 | Mycie dysz nie mieściło się w oknie etapu CIP | poprawione w symulatorze (sekcja 13) |
| 2 | Przedmuch dysz: liczba cykli o 1 mniejsza od parametru, przy przejściu do następnej dyszy tylko `close := TRUE` | poprawione, niżej |
| 3 | `CLEAN_INLET` używa czasu mycia odpływów D, F zamiast `wMB_TankDrainTime` | poprawione: `CLEAN_INLET` (220) liczy czas z `wMB_TankDrainTime` (`timMainInletValveCleaningDuration`) |
| 4 | D zostaje otwarty na końcu mycia wlotu, zbiornika i dysz oraz w `DRAIN_CLOSE_ALL` | zostaje: chroni przed uderzeniem hydraulicznym, gdy pompa stacji CIP pracuje ciągle |
| 5 | `ERROR` w `worker_autoCleaning` nie zamykał N i I | poprawione, niżej |
| 6 | Opróżnianie: kroki 540–570 kończą się przez timeout 30 s | zostaje (decyzja 17.12.2026), opis niżej |
| 7 | Wydmuch zbiornika na końcu mycia zbiornika przy czasie 0 s | zostaje |

**Przedmuch (`FB_BLOW_NOZZLES.workNozzlesBlowing`):**
- `NOZZLE_NEXT` ustawia dla poprzedniej dyszy `open := FALSE` i `close := TRUE`;
- `NOZZLE_NEXT_CYCLE`: licznik startuje od 1 (ustawiany po kolektorze), warunek końca zmieniony z `>=` na `>`. Liczba cykli dysz = `iCntNozzleCycleBlow` (`wMB_BlowingReapeatCycle`), minimum 1.

**`worker_autoCleaning`, krok `ERROR`:** zamyka też `vI_sprayBollsValve` i `vN_ManifoldValve`.

**Opróżnianie (6):** nawet z potwierdzeniem `CIP_DrainValveOpen` od stacji koniec idzie przez timeout:
- 530 czeka na otwarcie, potem 540 (CIP off);
- 550 czeka na otwarcie, potem 560;
- 570 czeka na zamknięcie i wtedy wraca do 540;
- 550 czeka na ponowne otwarcie, którego już nie ma, i kończy się po 30 s.

Rozważano przejście z 570 po zamknięciu zaworu wprost do `END_STOP_VALVES` (1000). Decyzja: zostaje bez zmian.
