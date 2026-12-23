# FIL-50: sekwencje mycia – stan obecny i propozycja docelowa

Stan kodu na 2026-12-16 (FL1 wzorzec; logika mycia FL1 i FL2 jest identyczna, różnią się tylko `nozzlesPos_Clean` 2850/2700, podłączenie zaworu K i blokada `ClnVentActive`).

> **Aktualizacja 21.12.2026 (FIL-56):** blokada FL1↔FL2 `ClnVentActive` i zawór X są usunięte z kodu (dreny osobne, fillery odseparowane). Opisy `ClnVentActive` i zaworu X poniżej dotyczą stanu sprzed zmiany.
>
> **Aktualizacja 21.12.2026 (FIL-63):** zawory H i I usunięte (kule zasila sam T), J1 i J2 zastąpione jednym zaworem J. Kroki z H/I poniżej działają teraz tylko przez T.
Opis stanu obecnego powstał z czytania kodu, nie z testów na maszynie. Szczegóły każdej sekwencji (tabele wszystkich kroków) są w załącznikach S1–S3 na końcu.

Legenda zaworów (pełna w S3 §0.2): **A** wlot główny zbiornika, **D** spust przyłącza wlotowego, **F** spust dna zbiornika, **H/I** kule myjące, **K** mycie odpowietrzenia (pulsowany), **N** zbiornik → rozdzielacz dysz, **O/P/R/S** spusty sekcji rozdzielacza (dysze 1–8 … 25–32), **J1/J2** spust kolektora pod dyszami, **T** zasilanie CIP kul, **sealing** uszczelnienie dysz w pozycji mycia, **dysze 1–32**, **ciśnienie** powietrza w zbiorniku.

## 1. Stan obecny w skrócie

| Sekwencja | Start (HMI) | Worker + FB | Co robi | Koniec normalny | Stop / błąd dziś |
|---|---|---|---|---|---|
| Opróżnianie zbiornika (Emptying) | `wMBRun_Cleaning.0` | `worker_tank_emptying` + `FB_TANK_EMPTYING` | dysze do pozycji mycia → ciśnienie → spust A+F (30 s stałe) → zbiornik przez F do poziomu pustego → spust przez N, O–S, dysze, J1/J2 → zrzut ciśnienia → handshake zaworu spustowego CIP → dysze z powrotem | koniec często przez cichy timeout 30 s (pętla 540–570) | jeden cykl `fastStop` wszystkiego + zrzut ciśnienia; dysze mogą zostać na dole z otwartym sealing |
| Mycie przyłącza (Connection) | `wMBRun_Cleaning.1` (też z autoCleaning) | `worker_connection_cleaning` + `FB_CLEAN_CONNECTION` | CIP kolejno przez D → A+F → N+O → P → R → S, poziom trzymany zaworem D, powtarza rundy do końca etapu CIP | `StageEnd` → **D zostaje otwarte** | `fastStop` (bez D) + zrzut ciśnienia, brak opróżnienia |
| Mycie zbiornika (Tank) | `wMBRun_Cleaning.2` (też z autoCleaning) | `worker_tank_cleaning` + `FB_TANK_CLEANING` | w praktyce tylko krok 300: F, H, I, T otwarte, K pulsuje, poziom zaworem D; kroki naprzemienne H/I (200–270) martwe | `StageEnd`; przy starcie z HMI etap praktycznie nie trwa (StageEnd=TRUE poza symulacją) | jw.; D zostaje otwarte |
| Mycie dysz (Nozzles) | `wMBRun_Cleaning.3` (też z autoCleaning) | `worker_nozzles_cleaning` + `FB_CLEAN_NOZZLES` | wszystkie 32 dysze otwarte do końca etapu; mycie rozdzielacza (120–220) martwe; krok 435 czeka na `CIP_BlowReady` | **zawisa w 435**: `CIP_BlowReady` nigdzie nie jest zapisywany (A, N, D otwarte, zbiornik pod ciśnieniem) | krok 300 nie reaguje na stop; dysze nie wracają z pozycji mycia |
| Przedmuch dysz (Blowing) | z HMI / autoCleaning | `worker_blowing` + `FB_BLOW_NOZZLES` | przedmuch zbiornika, rozdzielacza i dysz powietrzem, cykle wg parametrów | jak wyżej – krok 5 czeka na `CIP_BlowReady` (bez wymuszenia nie ruszy) | ERROR ustawia `done` → wywołujący traktuje przerwanie jak sukces |
| Mycie automatyczne (AutoCleaning) | `wMBRun_Cleaning.5` | `worker_autoCleaning` | dysze do mycia → wybór etapu wyłącznie z flag stacji CIP (Bypass > Tank > Nozzles > Drain) → po `CIP_End` przedmuch → STOP | przez STOP 3000 – ta sama ścieżka co przerwanie; `xCleaningProcedureDone` nigdy TRUE | STOP: 5 s spustu bez kontroli poziomu; ERROR: bez zrzutu ciśnienia, bez spustu, bez powrotu dysz |

## 2. Problemy wspólne (sprawdzone w kodzie)

1. **Sygnały stacji CIP pochodzą tylko z symulacji** (`worker_MES_Sim`, `lineConfig.MES = SIMULATION`). `CIP_BlowReady` i `CIP_Stage` nie są zapisywane nigdzie – sprawdzone w FL1 i FL2. Z prawdziwą stacją CIP sekwencje stanęłyby bez timeoutu.
2. *(Poprawione w FIL-19: próg `TANK_PRESSURE_RELEASED` = 0,2 bar w `GV_Tank`, wspólny z przedmuchem; opis niżej i w tabelach kroków to stan z analizy.)* **Warunek zrzutu ciśnienia jest zawsze spełniony:** `rPressureValue < 10`, a `rPressureValue` jest w barach (`…_Bar/100`, `worker_tank_pressure`) – 4 miejsca (Emptying ×2, Tank, Nozzles). Sekwencje nie czekają na zrzut ciśnienia.
3. **Brak kontrolowanego stopu:** stop = jeden cykl `fastStop` wszystkich zaworów + zrzut ciśnienia. Brak opróżnienia, kolejności zamykania i powrotu dysz; FB-y i master piszą równolegle do tych samych zaworów.
4. **ERROR ustawia `done := TRUE`** we wszystkich FB – wywołujący nie odróżnia błędu od sukcesu.
5. **Zawór D zostaje otwarty** po zakończeniu Connection, Tank i Nozzles (END/ERROR go pomijają, `STAGE_END_CLOSE_VALVES` wręcz go otwiera).
6. **Zanik safety/powietrza:** `xSafetyOff` wymusza krańcówki zaworów na TRUE, więc kroki czekające na potwierdzenie zaworu przechodzą „na ślepo”.
7. **Brak timeoutów** w krokach oczekiwania (CIP, ciśnienie, krańcówki, pusty zbiornik, ruch dysz).
8. **Urządzenie mycia dysz** (`FB_NOZZLE_POS_CLEAN`, task Faster) ignoruje `stop()` i `enable` w trakcie ruchu; sealing może zostać otwarty bez zamknięcia.
9. **Blokady:** AutoCleaning z HMI nie ma blokad względem odpowietrzania i pojedynczych sekwencji. Blokada FL1↔FL2 (`ClnVentActive`) działa tylko w jedną stronę: FL2 nie ustawia `ETH_FL2ToFL1_ClnVentActive`, a sam sprawdza tę niezasilaną flagę zamiast `ETH_OtherFL_ClnVentActive`.
10. **Martwy kod:** AutoCleaning 100–130, 500–505, 2000; Emptying 60; Tank 200–270, 510–550; Nozzles 120–220; `worker_cip_param` nie jest wywoływany przy starcie mycia (PackML starting omija krok 1000). Część parametrów HMI nie ma przez to wpływu.
11. **Parametry:** `timeDrainingByDrain` 30 s na sztywno; przy `CleaningParamLatch` zła zmienna dla `timeTankEmptying` i inna skala `setTankLvlMin` (/100 zamiast /10); `xAllNozzleOpen` sprawdza na sztywno 32 dysze.

## 3. Propozycja docelowa (do akceptacji w FIL-50a)

### 3.1 Wspólny szkielet każdego etapu

Każdy FB etapu (Emptying, Connection, Tank, Nozzles, Blowing) dostaje te same stany nadrzędne, a własne kroki tylko wewnątrz EXECUTE:

| Stan | Opis | Wyjście |
|---|---|---|
| IDLE | czeka na `start()` | → PREPARE |
| PREPARE | sprawdzenie blokad (alarm, safety, powietrze, drugi filler, inny etap mycia/odpowietrzania aktywny), dysze w pozycji mycia, sealing zamknięty na dyszach | OK → WAIT_SUPPLY; blokada → ABORTED z kodem |
| WAIT_SUPPLY | handshake ze źródłem (stacja CIP / woda / powietrze), timeout z parametru | → PRESSURE |
| PRESSURE | zadanie ciśnienia i czekanie na `xPressureValueOk` (timeout) | → EXECUTE |
| EXECUTE | kroki etapu (tabele 3.2); każdy krok oczekiwania ma timeout | koniec → DRAIN; `stop()` → STOPPING; błąd → STOPPING (z kodem) |
| DRAIN | opróżnienie tego, co etap napełnił (patrz kolumna „Bezpieczny stop”) do poziomu pustego lub czasu | → SAFE_CLOSE |
| STOPPING | kontrolowany stop: 1. odcięcie zasilania (A, T, D, CIP_supply), 2. opróżnienie jak w DRAIN (czas/poziom), 3. zrzut ciśnienia z realnym progiem (np. < 0,05 bar) | → SAFE_CLOSE |
| SAFE_CLOSE | zamknięcie **wszystkich** zaworów etapu (z D), zamknięcie dysz, zrzut ciśnienia, sygnały CIP off | → DONE / ABORTED / ERROR |
| DONE / ABORTED / ERROR | trzy różne wyniki dla wywołującego, kod przyczyny dla HMI | `reset()` → IDLE |

Zasady wspólne:
- Przy zaniku safety/powietrza (zawory i tak spadają) sekwencja przechodzi od razu do ERROR, bez wymuszonych krańcówek (`xSafetyOff` nie może dawać `outOK`).
- Pozycja mycia dysz i sealing należą do sekwencji nadrzędnej (master), nie do etapów. Dysze wracają dopiero po SAFE_CLOSE i zrzucie ciśnienia.
- Jedna funkcja „bezpieczny stan zaworów mycia” używana przez wszystkie etapy i przez master.

### 3.2 Etapy – kroki docelowe

**E. Opróżnianie zbiornika**

| Krok | Działanie | Przejście / timeout | Bezpieczny stop |
|---|---|---|---|
| E1 | ciśnienie zadane opróżniania | `xPressureValueOk` / timeout | – |
| E2 | otwórz A (powrót z przyłącza) + F | krańcówki / timeout | zamknij A, zostaw F do E3 |
| E3 | spust przez F do `xTankEmpty` | poziom pusty + czas po opróżnieniu / timeout → alarm | F otwarte do pustego, potem zamknij |
| E4 | zamknij F; otwórz N, O–S, J1/J2, dysze (sealing zamknięty) | krańcówki (liczba dysz z konfiguracji) | – |
| E5 | spust przez dysze do kolektora (czas) | czas | dysze otwarte do zrzutu ciśnienia, potem zamknij |
| E6 | zrzut ciśnienia, zamknij dysze, N, O–S, J1/J2 | ciśnienie < próg | – |

**C. Mycie przyłącza (bypass)**

| Krok | Działanie | Przejście / timeout | Bezpieczny stop |
|---|---|---|---|
| C1 | D otwarte, A zamknięte; CIP przez linię → D | czas etapu (`InletValveCleaningTime`) | odetnij CIP, zamknij D |
| C2 | A + F otwarte, D zamknięte; linia → zbiornik → F; poziom trzymany A/D | czas | odetnij CIP (A), opróżnij przez F |
| C3–C6 | N + O, P, R, S kolejno (zawsze otwórz następny przed zamknięciem poprzedniego) | czas na sekcję | odetnij CIP, opróżnij zbiornik i rozdzielacz przez F i otwartą sekcję |
| C7 | koniec etapu CIP: zamknij A, N, O–S; opróżnij przez F | `xTankEmpty` / timeout | – |

**T. Mycie zbiornika**

| Krok | Działanie | Przejście / timeout | Bezpieczny stop |
|---|---|---|---|
| T1 | T + H, F otwarte, K pulsuje | czas H (`SprayballCleanTime`) | zamknij T, H, K; opróżnij przez F |
| T2 | T + I (boczna) | czas I | jw. |
| T3 | powtórz T1–T2 `SprayballRepeat` razy (przywrócenie martwych kroków 200–270 – decyzja K3) | licznik | – |
| T4 | zamknij T, H, I, K; opróżnij przez F | `xTankEmpty` / timeout | – |

**N. Mycie dysz i rozdzielacza**

| Krok | Działanie | Przejście / timeout | Bezpieczny stop |
|---|---|---|---|
| N1 | dysze w pozycji mycia, sealing otwarty (zapewnia master) | – | – |
| N2 | rozdzielacz: N + O–S (przywrócenie kroków 120–220 – decyzja K3) | czas `ManifoldCleaningTime` | zamknij A/N, opróżnij przez O–S i J1/J2 |
| N3 | dysze grupami (`NozzleCleanGroup`), czas na dyszę, liczba cykli | czas / licznik | zamknij A/N, dysze otwarte do zrzutu ciśnienia, potem zamknij |
| N4 | zamknij A/N; opróżnij przez dysze i J1/J2 | czas / poziom | – |

**B. Przedmuch**

| Krok | Działanie | Przejście / timeout | Bezpieczny stop |
|---|---|---|---|
| B1 | zbiornik pusty, ciśnienie przedmuchu | `xPressureValueOk` / timeout (bez czekania na `CIP_BlowReady`, decyzja K2) | zrzut ciśnienia |
| B2 | przedmuch zbiornika (F) cyklami | czas / licznik (poprawić liczenie o 1) | zamknij F po zrzucie |
| B3 | przedmuch rozdzielacza O–S | czas | jw. |
| B4 | przedmuch dysz grupami, J1/J2 otwarte | czas / licznik | dysze otwarte do zrzutu ciśnienia |
| B5 | zrzut ciśnienia, zamknij wszystko | ciśnienie < próg | – |

**M. Mycie automatyczne (master)**

| Krok | Działanie | Przejście |
|---|---|---|
| M1 | blokady startu (jak PREPARE) + zgłoszenie „mycie aktywne” do drugiego fillera | OK → M2 |
| M2 | opróżnienie zbiornika po produkcji (E) – dziś pomijane | DONE → M3 |
| M3 | dysze do pozycji mycia, sealing | potwierdzenie / timeout |
| M4 | etapy w stałej kolejności z PLC: C → T → N (każdy z czasem z receptury mycia; stacja CIP tylko zasila i potwierdza) – albo wg żądań stacji CIP (decyzja K1) | DONE każdego etapu |
| M5 | przedmuch (B) | DONE |
| M6 | dysze z pozycji mycia, sealing zamknięty, `xCleaningProcedureDone` | → koniec PackML Complete |
| Stop | `stop()` aktywnego etapu → czekaj na ABORTED → zrzut ciśnienia → dysze z powrotem | wznowienie: od początku przerwanego etapu (M4) |

### 3.3 Role master/slave (propozycja)

- **Każdy filler jest masterem własnego mycia** (własny zbiornik, dysze i zawory). Nie ma sterowania zaworami drugiego fillera.
- **Wspólne zasoby** – stacja CIP i (jeśli dotyczy) kolektor/zawór X – mają jednego właściciela naraz: token „CIP zajęty przez FLx”, wymieniany przez NVL w obie strony (`ClnVentActive` FL1→FL2 i FL2→FL1, naprawić FL2).
- **Slave = drugi filler**: przy myciu lub odpowietrzaniu FLx nie może wystartować mycia, odpowietrzania ani opróżniania (blokada w PREPARE, nie tylko przy starcie z HMI). Produkcja drugiego fillera jest dozwolona (decyzja K4).
- **Utrata komunikacji FL1↔FL2** (watchdog NVL): trwające mycie kończy bieżący etap i przechodzi do STOPPING (bezpieczny stop), nowe mycie nie startuje, alarm na HMI obu fillerów.

## 4. Do decyzji

- **K1. Kto wyznacza kolejność etapów** – PLC (stała kolejność C → T → N → B z czasami z HMI), czy stacja CIP/MES (dzisiejsze flagi `CIP_*_stage`, dziś tylko symulowane)? Od tego zależy, czy zostaje handshake CIP.
- **K2. `CIP_BlowReady`** – dziś nigdy nie jest ustawiany, Nozzles i Blowing czekają w nieskończoność. Usunąć warunek, czy jest prawdziwa stacja CIP, która ma go dawać?
- **K3. Martwe kroki** – przywrócić mycie naprzemienne kul H/I (Tank 200–270) i mycie rozdzielacza (Nozzles 120–220), czy usunąć razem z parametrami HMI?
- **K4. Mycie jednego fillera w trakcie produkcji drugiego** – dozwolone? Które zasoby są wspólne fizycznie (stacja CIP, zawór X, powietrze)?
- **K5. Pojedyncze sekwencje z HMI** (`wMBRun_Cleaning.0–3`) – zostawić dla serwisu (z tymi samymi blokadami), czy tylko mycie automatyczne?
- **K6. Kryteria „pusty”** – poziom (`iTankZeroLevel` = 10) + czas po opróżnieniu, czy tylko czas (dziś warunek poziomu jest zakomentowany w kroku 130)?
- **K7. Zawór K** – fizycznie podłączony tylko w FL2 (FL1: wyjście na sztywno FALSE) – potwierdzić na schemacie (też D8 w FIL-30a).

---

# Załączniki – stan obecny, szczegóły

# FIL-50 / S1 – Stan obecny: Opróżnianie zbiornika (Emptying) i Mycie przyłącza (Connection cleaning)

Źródło: FL1 (wzorzec), `Application.application.xml.v3^/`. FL2 porównany plik po pliku – różnice na końcu każdego rozdziału i w rozdz. 4.
Ścieżki skrócone względem folderu Application.

---

## 0. Kontekst wspólny (dotyczy obu sekwencji)

### 0.1 Kolejność wywołań i taski
- `MAST` (prio 15) → `POU_Main` → `POU_Tank_Manual()` (w nim `WORK_CTRL_ESTOP`) → `POU_Tank_Main()`.
- `POU_Tank_Main`: najpierw `WORK_TANK_DRIVES()` (tu **wywołania FB** `machine.tankEmptying.drive(...)` i `machine.connectionCleaning.drive(...)`), potem `worker_tank_valves*`, a dopiero potem workery: `worker_tank_emptying()`, `worker_connection_cleaning()`, `worker_nozzles_cleaning()`, `worker_tank_cleaning()`, `worker_blowing()`, `worker_autoCleaning()`, …, `worker_tank_pressure()`.
  → komenda workera (`startEmptying()`/`stop()`) działa w FB **w następnym cyklu MAST**.
- Urządzenie dysz do mycia `machine.nozzlePosCleaning` (FB_NOZZLE_POS_CLEAN) i zawór `machine.sealingCleanValve` są wołane w `TASK/worker_nozzle_for_clean` ← `POU_Faster` (task `Faster`, prio 1) – **inny task niż workery** (metody init/start/back/fastStart wołane z MAST).
- Dysze dozujące: `fillerMachine.nozzles[i].open/close` (impuls) są konsumowane w `worker_flowmeter` (task `Fastest`, prio 0) → `nozzleDosing[i].drive.openNozzle/closeNozzle` → `machine.io.out.Nozzle[i]`. FB dozowania sam zamyka dyszę przy `NOT enable (=emergencyDelayed)` lub `extError (=globalAlarm)`.
- Wyjścia Festo (`worker_festo_out`) są zapisywane w `worker_flowmeter` (Fastest).

### 0.2 Zawory (fizyczne znaczenie, mapowanie)
FB_ACTUATOR: `fastStart()` / `fastStop()` ustawiają `state.out` **natychmiast i zatrzaskowo** (bez opóźnień); `outOK/inOK` z krańcówek; przy `param.ctrl=TRUE` timeout krańcówki → `outErr/inErr` → alarm `xTank_MBErr_*` (tylko gdy `emergencyDelayed AND xAirPressureOK`).

| Litera | Zmienna | Wyjście (FL1 Festo / FL2 Festo) | Znaczenie (nazwy HMI / io) | Krańcówki / kontrola |
|---|---|---|---|---|
| A | `machine.vA_MainInletValve` | `io.out.A_MainInletValve` (FL_Out2.8 / FL_Out1.0) | główny zawór wlotowy produktu/CIP do zbiornika (`xMB_InletValve1_A`) | open/close, ctrl=`MainValveAirPressureSensor`, 4 s |
| D | `machine.vD_inletDrainValve` | `io.out.D_InletDrainValve` (2.9 / 1.1) | spust/bypass przed zaworem A – linia wlotowa → odpływ/powrót CIP (`xMB_DrainInletValve_D`, `FillerProcessCom.Status.InletDrainValveOpen`) | open/close, 4 s |
| F | `machine.vF_TankDrainValve` | `io.out.F_TankDrainValve` (2.10 / 1.2) | spust dna zbiornika (na HMI `xMB_OverpressureValve_F`) | **brak krańcówek** (`F_TankDrainValveOpen/Close := TRUE` w worker_festo_in), `ctrl:=FALSE` |
| N | `machine.vN_ManifoldValve` | `N_ManifoldValve` (2.14 / 1.6) | zawór zbiornik → kolektor (manifold) dysz | open/close, 6.5 s |
| O/P/R/S | `vO/vP/vR/vS_ManifoldValve` | `O_Manifold_1_8_DrainValve`, `P_..._9_16`, `R_..._17_24`, `S_..._25_32` (2.15,3.0–3.2 / 1.7–1.10) | spusty kolektora dla grup dysz 1-8, 9-16, 17-24, 25-32 | open/close |
| J1/J2 | `vJ1/vJ2_collectorDrainValve` | `J1_/J2_CollectorDrainValve` (3.3,3.4 / 1.11,1.12) | spust kolektora zbiorczego pod dyszami (J2 na HMI „AddValveForCleaning_J2”) | open/close |
| H | `vH_sprayBollsValve` | `H_SprayballValve` | sprayball zbiornika | – (tylko zamykany w END) |
| K | `vK_cleaningValve` | `io.out.K_cleaningValve` – **FL1: brak mapowania na fizyczne wyjście**, FL2: `qwModule_12_QW0.5` | „PropCleaningValve” | ctrl=FALSE |
| – | `machine.sealingCleanValve` | `io.out.NozzleSealingCleanValve` (FL_Out3.5 / FL_Out1.13) | zawór „sealing clean” urządzenia mycia dysz (uszczelnienie/docisk dysz w pozycji mycia) | **brak krańcówek** (`inEndSensor/outEndSensor := TRUE`), `active:=manualMode` |

`xSafetyOff := NOT(safetyStatus.fillerRDY AND airPressure.xAirPressureOK AND state.mainAirValve_fl AND mainAirValve_tank)` – jest **OR-owane do krańcówek wszystkich zaworów** (worker_tank_valves, worker_tank_valves_AL_OP_RST). **UWAGA:** przy braku safety/powietrza każdy zawór raportuje jednocześnie `outOK` (jeśli out) / `inOK` – kroki czekające na krańcówkę przechodzą „na ślepo”.

Wyjście `DrainPneumaticPump := F OR I OR J1` i `RefillPneumaticPump := io.out.D_TankDirectInput` – nie są nigdzie zmapowane na fizyczne wyjście (martwe).

### 0.3 Reakcja globalna na stop/safety (poza sekwencjami)
- `WORK_CTRL_ESTOP` (POU_Tank_Manual, przed FB): zbocze `NOT fillerRDY` → krok 20 (jednorazowo): `xTank_Flag_RUN:=FALSE`, `VALVE_OFF()`, `xMB_TankPressure_OFF:=TRUE`, `tankPressure.stop()+releasePressure()`.
  `VALVE_OFF` zamyka: A, D, F, H, K, N, O, P, R, S + `AirpressureFeedingBuffertank:=FALSE`. **Nie zamyka:** J1, J2, I, T, X/Y/Z, `sealingCleanValve`, dysz.
- `WORK_TANK_DRIVES` (distep_SafetyHandle 20): przy utracie `fillerRDY` zamyka tylko N.
- `machine.state.emergencyDelayed := xMB_PWR (= io.in.Estop_OK AND io.in.Guard_OK)`; `machine.state.globalAlarm := xMBErr_FAULT OR xTank_MBErr_FAULT`. Wejście `xAlarm` obu FB = to samo `xMBErr_FAULT OR xTank_MBErr_FAULT`.
- `tankPressure.drive(enable := emergencyDelayed)`.
- POU_Tank_Main: `NOT axisYhomed OR NOT axisPhomed` → `xMB_EmptyingTankAutoClean:=FALSE` (nie dotyczy Connection).
- PackML `stop.act` (worker_Filler_packTagStCtrl): kasuje `xMB_EmptyingTankAutoClean` (nie Connection).
- `MAN_INIT` CLEANING_OFF_INIT: kasuje `xMB_EmptyingTankAutoClean`, czeka (20 s) na `NOT tankEmptying.state.running` i `NOT nozzlePosCleaning.state.runing`.

### 0.4 Ciśnienie w zbiorniku
- `worker_tank_pressure`: gdy aktywne emptying (`xMB_EmptyingTankAutoClean OR tankEmptying.state.running`) → `tankPressure.param.rSetPressure := wMB_EmptyingPointPressureMeasureBuffertank/100` (%MW3139, [0.01 bar]); gdy connection (`xMB_ConnectionTankAutoClean OR connectionCleaning.state.running`) → `wMB_CleanSetPointPressureMeasureBuffertank/100` (%MW3158).
- W obu FB wejście `rSetPressure := wMB_EmptyingPointPressureMeasureBuffertank/100` służy **tylko** do decyzji `start()` vs `releasePressure()`.
- `tankPressure.state.rPressureValue` jest w **barach** (`rPressureMeasureBuffertank_Bar/100`, max param 5 bar). **UWAGA:** warunki `rPressureValue < 10` (kroki 10 i 510 Emptying) są zawsze prawdziwe → nie czekają na zrzut ciśnienia (prawdopodobnie relikt jednostek 0.01 bar; zamierzone 0.10 bar).

### 0.5 Sygnały CIP
`CIP_Inputs/CIP_Outputs` (GV_CIP_Signals), `CIP_DrainValveOpen`, `CIP_BypassCleaning_stage`. **Jedynym miejscem zapisu `CIP_Inputs.*`, `CIP_DrainValveOpen`, `CIP_*_stage` jest symulacja** `MACHINE_MES/SIMULATION/worker_MES_Sim ^ProcessComSimulation_Signals` (task Task_Modbus/POU_Medium, aktywne bo `lineConfig.MES := SIMULATION` – jedyna wartość enumu). W symulacji: `CIP_Purge_ready = CIP_Route_ok = CIP_running = TRUE`, `CIP_DrainValveOpen = TRUE` na stałe, `CIP_Stage` nigdy nie zapisywane (=0), `FillerProcessCom.Command.TimeRemainingFlushing` nigdy nie zapisywane (=0). Wyjścia: `CIP_purge_request → RequestToPurgeToTote`, `CIP_open_drain → RequestToOpenDrainValve`, `CIP_ready → FillerReadyForCIP/Flush`.
**UWAGA:** bez symulacji (realny MES/CIP) nie ma kodu mapującego wejścia CIP – obie sekwencje zatrzymałyby się na pierwszym kroku CIP bez timeoutu.

### 0.6 Urządzenie mycia dysz – FB_NOZZLE_POS_CLEAN (`machine.nozzlePosCleaning`)
Wołane w `worker_nozzle_for_clean` (Faster): `enable := emergencyDelayed`, `extError := globalAlarm`, `trayInSensor := io.in.TrayInSens`, `barrierSensor := xNozzleBarrierOK`, osie `MovePos_Nozzle` (pionowa oś dysz, poz. mycia `config.nozzlesPos_Clean` = **2850 FL1 / 2700 FL2**, norm = 0) i `MovePos_P1` (oś push/centrowania, clean = norm = `wMB_ServoPush_PosWait` → praktycznie brak ruchu).
- `init()` – kasuje flagi i błędy; `start()` – żądanie pozycji mycia; `back()` – żądanie powrotu; `stop()` – ustawia `xStopCleanPos`, którego **żaden krok nie sprawdza**.
- Start (krok 0 wymaga `enable AND NOT extError`): 50/60 oś dysz w górę do 0 (UpSpeed 1000) → 110/120 P1 do pozycji clean (OutSpeed 500) → 130/140 oś dysz w dół do `NozzlesPos_Clean` (DownSpeed 500) → **150: `sealingCleanValve.fastStart()` + `xPositionerValvesOpen:=TRUE`** (otwarcie wszystkich pozycjonerów Burkert) → 160 `state.done:=TRUE` → 6000/6010 koniec (`sealingCleanValve.deactive()` – nie zmienia `state.out`, zawór zostaje otwarty).
- Powrót: 200 `sealingCleanValve.fastStop()` → 210 czekaj 2 s → 300/310 oś dysz do 0 → 320/330 P1 do norm → 340 `state.doneBack:=TRUE`.
- W ruchach (60/120/140/310/330): błąd osi → `err_AxisNozzle/err_AxisP1`; brak tacy (`NOT tray.state.inOK AND NOT trayInSensor`) → `err_Tray`; przerwana bariera (`NOT barrierSensor`, poza P1) → `err_Barrier`; `extError` → `stopMove` → 5000 (deactive, reset żądań, krok 0). **Brak** reakcji na `enable=FALSE` w trakcie ruchu (tylko w kroku 0) i na `stop()`. Brak timeoutów kroków.
- Błędy mapowane w worker_nozzle_for_clean na `xMBErr_Centr`, `xMBErr_NozzleAxis`, `xMBErr_NozzleXX_Extended`, `xMBErr_LightCurtain`, `xMBErr_DripTray`, potem `clr_error()`.
- `machine.state.nozzleOnCleaningPos` = oś dysz w ±20 od `NozzlesPos_Clean`.

---

## 1. Opróżnianie zbiornika (Emptying) – `worker_tank_emptying` + `FB_TANK_EMPTYING`

### 1.1 Cel i wyzwalanie
- Cel: wypchnięcie produktu z linii wlotowej (purge do tote, przez A→zbiornik→F), opróżnienie zbiornika przez F pod ciśnieniem, następnie spuszczenie kolektora i dysz (otwarte dysze w pozycji mycia, spust przez O/P/R/S/N/J1/J2), zrzut ciśnienia, handshake zaworu spustowego CIP, powrót urządzenia dysz.
- Start HMI: `wMBRun_Cleaning.0` (%MW80.0) → `xMBRun_EmptyingTankAutoClean` → `xMB_EmptyingTankAutoClean:=TRUE` **tylko gdy** `NOT xMB_AutoVentingStart AND NOT xMB_AutoCleaning AND NOT xMB_OilFlush AND NOT ETH_OtherFL_ClnVentActive`. Bit HMI kasowany zawsze (odrzucenie startu bez komunikatu).
- Stop HMI: `wMBStop_Cleaning.0` (%MW81.0) → `xMB_EmptyingTankAutoClean:=FALSE`.
- Inne kasowania `xMB_EmptyingTankAutoClean`: osie Y/P nie zbazowane (POU_Tank_Main), PackML Stop (stop.act), MAN_INIT, worker_autoCleaning STOP/FINISH_RESET/ERROR.
- Nie jest trybem PackML. W `worker_autoCleaning` kroki `EMPTYING_PREPARE/START/WAIT/STOP` istnieją, ale **żadne przejście nie prowadzi do EMPTYING_PREPARE** (martwe) – FB_TANK_EMPTYING uruchamia wyłącznie worker_tank_emptying.
- Task: MAST (`POU_Main → POU_Tank_Main`).
- Flaga do drugiego fillera: `ETH_FL1ToFL2_ClnVentActive := xMB_EmptyingTankAutoClean OR xMB_AutoVentingStart OR xMB_AutoCleaning OR xMB_OilFlush` (WORK_ETH_CHG, FL1).

### 1.2 Warunki startu (blokady) – stan obecny
| Blokada | Jest? |
|---|---|
| Inna sekwencja (venting / autoCleaning / oil flush) | tak (przy przyjęciu bitu) |
| Drugi filler w myciu/ventingu (`ETH_OtherFL_ClnVentActive`) | tak, ale w FL1 **nieskuteczna** – FL2 nie zapisuje `ETH_FL2ToFL1_ClnVentActive` (patrz 4) |
| Connection cleaning / tank cleaning / nozzles cleaning / blowing (standalone) | **nie** (wspólne zawory!) |
| Alarm globalny / E-stop przy starcie | nie przy przyjęciu; worker sprawdza dopiero od kroku 30 |
| Poziom w zbiorniku, ciśnienie, tryb PackML (idle?), produkcja (`xTank_Flag_RUN`) | **nie** (worker tylko ustawia `xStopTank:=TRUE` → MB_REFRESH_Tank zatrzymuje napełnianie zbiornika) |
| Osie zbazowane | pośrednio (POU_Tank_Main kasuje komendę) |
| Pozycja dysz | sekwencja sama zjeżdża do pozycji mycia |

### 1.3 Worker `worker_tank_emptying` – `distep_EmptyingTankAutoClean : E_TankEmptyingWorkerStep`
Wspólne warunki przerwania (oznaczone **[ABORT-W]**): `NOT xMB_EmptyingTankAutoClean` OR `NOT machine.state.emergencyDelayed` OR `machine.state.globalAlarm` → `END`.

| Krok (enum, nr) | Co robi | Przejście | Timeout / alarm | Parametr HMI |
|---|---|---|---|---|
| IDLE (0) | – | `xMB_EmptyingTankAutoClean` → `xStopTank:=TRUE`, `xMB_TankPressure_OFF:=FALSE` → NOZZLE_CLEAN_INIT | – | `wMBRun_Cleaning.0` |
| NOZZLE_CLEAN_INIT (10) | `nozzlePosCleaning.drive.init()` | → 20 (1 cykl) | – | – |
| NOZZLE_CLEAN_START (20) | `nozzlePosCleaning.drive.start()` (zjazd dysz do pozycji mycia, zob. 0.6) | → 30 | – | – |
| NOZZLE_CLEAN_WAIT (30) | czeka na urządzenie dysz | `state.done` → `sealingCleanValve.fastStart()` → CLEAN_START; `state.error` → END; [ABORT-W] → END | **brak timeoutu**; błędy z FB dysz | – |
| CLEAN_START (100) | `tankEmptying.drive.startEmptying()` (co cykl) | `tankEmptying.state.running` → CLEAN_WAIT; [ABORT-W] → END | brak timeoutu | – |
| CLEAN_WAIT (110) | czeka na FB | `tankEmptying.state.done` → CLEAN_STOP; [ABORT-W] → END | brak timeoutu (całe FB) | – |
| CLEAN_STOP (120) | `tankEmptying.drive.stop()` | → SEALING_VALVE_CLOSE | – | – |
| SEALING_VALVE_CLOSE (300) | `sealingCleanValve.fastStop()` | `sealingCleanValve.state.inOK` (natychmiast – brak krańcówek) → reset `stoptankDelay` → 305 | brak abortu | – |
| WAIT_AFTER_EMPTYING (305) | odczekanie (ociekanie) | `stoptankDelay` (TON) → NOZZLE_CLEAN_BACK; [ABORT-W] → END | czas = param | `wMB_TankClean_AfterEmptyingTankTime` (%MW3127) [s] |
| NOZZLE_CLEAN_BACK (310) | `nozzlePosCleaning.drive.back()` | → 320 | – | – |
| NOZZLE_CLEAN_BACK_WAIT (320) | czeka na powrót dysz | `state.doneBack` → `sealingCleanValve.fastStop()` → PASS_330; `globalAlarm` / `initializationRunning` / `NOT initializationStatus` → `nozzlePosCleaning.stop()` → END | **brak timeoutu; nie reaguje na Stop HMI ani na `emergencyDelayed`** | – |
| PASS_330 (330) | przelotowy | → END | – | – |
| END (1000) | `CIP_Outputs.CIP_purge_request:=FALSE`, `xMB_TankPressure_OFF:=FALSE`, `xMB_EmptyingTankAutoClean:=FALSE`, `sealingCleanValve.fastStop()` (2×), regulator ciśnienia: `ControlViaHMI:=FALSE`, `ControlViaPLC:=TRUE`, `rSetPointPLC_AdjValvePressureControlBuffertank := iMin_...`, `nozzlePosCleaning.drive.stop()`, `tankEmptying.drive.stop()` | → IDLE | – | – |

### 1.4 FB `FB_TANK_EMPTYING` – `distep_FB_TankEmptying : E_TankEmptyingStep`
Podłączenie (WORK_TANK_DRIVES): `volumeMeasureBuffertank := rVolumeMeasureBuffertank_L`, `rSetPressure := wMB_EmptyingPointPressureMeasureBuffertank/100`, `xAlarm := xMBErr_FAULT OR xTank_MBErr_FAULT`, `iNrNozzlesInMachine := config.iNozzleNumbers`, `draingValveOpen := CIP_DrainValveOpen`, `vD_tankDirectInput` **i** `vE_inletDrainValve` := oba `machine.vD_inletDrainValve`, `nozzles := fillerMachine.nozzles`, `CIP_input := CIP_Inputs`, `CIP_output := CIP_Outputs`.
Parametry (`xMBParam_CleaningParamLatch = wMBPar_Tank.4` = FALSE / TRUE):
- `timeDrainingByNozzle` = `wMB_TankClean_EmptyingNozzleTime` (%MW3144) [s] / `cleaning_param.tankEmptying_timeDrainingByNozzle`
- `timeDrainingByDrain` = **30.0 na sztywno** / `cleaning_param.tankEmptying_timeDrainingByDrain`
- `timeTankEmptying` = `wMB_TankClean_EmptyingTankTime` (%MW3128) [s] / **`cleaning_param.tankEmptying_timeAfterEmptying` (błąd – zła zmienna)**
- `tankEmptyLevel` = `iTankZeroLevel` (=10, MB_ParamTank) / `cleaning_param.tankEmptying_tankEmptyLevel`
- `timeAfterEmptying` = `wMB_TankClean_AfterEmptyingTankTime` – w FB **nieużywany** (`timAfterEmptying` liczony, nieużyty).
- `CIPreturnPumpSpeed` – nigdzie nie ustawiany (=0) → gdy `xTankStartEmptying`: `CIP_output.CIP_return_pump_speed := 0`.
- `xTankEmpty` = `volume <= tankEmptyLevel` przez 1 s (`TON_CheckTankEmpty`).

Oznaczenia: **[STOP]** = `NOT xTankStartEmptying`; **[ALM]** = `xAlarm`.

| Krok (enum, nr) | Co robi | Przejście | Timeout / alarm | Parametr |
|---|---|---|---|---|
| IDLE (0) | – | `xTankStartEmptying` → `done:=FALSE`, `running:=TRUE`, `tankPressure.stop()+releasePressure()` → 5 | – | – |
| WAIT_CIP_PURGE_READY (5) | `CIP_return_pump_cmd:=TRUE`, `CIP_purge_request:=TRUE` (co cykl) | `CIP_Route_ok AND CIP_Purge_ready` → 10; [STOP] → 1000; [ALM] → 5000 | **brak timeoutu** | – |
| WAIT_PRESSURE_LOW (10) | – | `rPressureValue < 10` (bar – zawsze TRUE) → 20; [STOP] → 1000; [ALM] → 5000 | brak | – |
| SET_PRESSURE (20) | `rSetPressure>0` → `tankPressure.start()` (zadane `wMB_EmptyingPointPressure…`), inaczej `releasePressure()` | → 30 | – | `wMB_EmptyingPointPressureMeasureBuffertank` (%MW3139) |
| WAIT_PRESSURE_OK (30) | – | `tankPressure.state.xPressureValueOk` (±`wMB_PressureTolerance`) → **100** (pomija 60); [STOP] → **5000**; [ALM] → 5000 | **brak timeoutu** | `wMB_PressureTolerance` |
| SELECT_DRAIN_MODE (60) | wybór F / zbiornik / dysze wg param>0 | → 100 / 200 / 300 | – | **MARTWY – nic tu nie prowadzi** |
| OPEN_DRAIN_VALVES (100) | `vN.fastStop()`, `vA.fastStart()`, `vF.fastStart()` (co cykl) | `vF.outOk AND vA.outOK` → 110; [STOP] lub [ALM] → 1000 | brak timeoutu kroku (tylko alarm krańcówki A po 4 s) | – |
| DRAIN_TIMER_RESET (110) | reset `TON_DrainingByDrain` | → 120 | – | – |
| DRAIN_SET_PRESSURE (120) | `rSetPressure>0` → `tankPressure.start()` | → 130 | – | – |
| DRAIN_BY_DRAIN (130) | A+F otwarte, ciśnienie, purge do tote; `TON_DrainingByDrain(IN:=CIP_Purge_ready, PT:=timeDrainingByDrain)` | TON.Q → 200 (warunek `xTankEmpty` zakomentowany); [STOP]/[ALM] → 1000 | czas 30 s | (30 s stałe) |
| CLOSE_INLET_VALVE (200) | `vA.fastStop()` | `vA.inOK` → 210; [STOP]/[ALM] → 1000 | brak | – |
| EMPTY_TIMER_RESET (210) | reset `TON_EmptyingTank` | → 220 | – | – |
| EMPTY_TIMER_RESET_2 (220) | reset (drugi raz) | → 230 | – | – |
| EMPTY_TANK (230) | F otwarte, ciśnienie – zbiornik opróżnia się przez F; `TON_EmptyingTank(IN := xTankEmpty AND CIP_Purge_ready, PT:=timeTankEmptying)` | TON.Q → 300; [STOP]/[ALM] → 1000 | **brak timeoutu – jeśli poziom nie spadnie ≤ tankEmptyLevel, czeka w nieskończoność** | `wMB_TankClean_EmptyingTankTime` |
| NOZZLE_TIMER_RESET (300) | reset `TON_DrainingByNozzle` | → 310 | – | – |
| OPEN_MANIFOLD_VALVES (310) | `vF.fastStop()`; `fastStart` O, P, R, S, N, J1, J2 | `vF.inOK AND vJ1.outOk AND vJ2.outOk AND vN.outOK` → 320; [STOP]/[ALM] → 1000 | brak (O/P/R/S nie sprawdzane) | – |
| OPEN_NOZZLES (320) | `nozzles[1..iNrNozzles].open:=TRUE` | `xAllNozzleOpen` (AND na sztywno `nozzles[1..32].opened`) → 330; [STOP]/[ALM] → 1000 | brak; przy <32 dyszach – zawiśnie | – |
| DRAIN_BY_NOZZLES (330) | dysze otwarte gdy `CIP_Purge_ready`, inaczej zamykane; spust zbiornik→N→kolektor→dysze→kubki→J1/J2 + O/P/R/S; `TON_DrainingByNozzle(IN:=CIP_Purge_ready)` | TON.Q → 340; [STOP]/[ALM] → 1000 | czas = param | `wMB_TankClean_EmptyingNozzleTime` |
| PASS_340 (340) | przelotowy | → 500 | – | – |
| STOP_PRESSURE (500) | `tankPressure.stop()+releasePressure()` | → 510 | – | – |
| WAIT_PRESSURE_RELEASED (510) | – (dysze i O/P/R/S/N/J1/J2 nadal otwarte) | `rPressureValue < 10` (zawsze) → 520; [STOP] → 1000; [ALM] → 5000 | brak | – |
| MANIFOLD_TIMER_RESET (520) | reset `TON_WaitForPressurInManifoldOff` (1 s PT) | → 530 | – | – |
| WAIT_DRAIN_VALVE_OPEN (530) | – | TON 30 s → 1000 (bez alarmu); `draingValveOpen` → 540; [STOP] → 1000; [ALM] → 5000 | 30 s (cichy) | – |
| CIP_OFF (540) | `CIP_supply`, `CIP_return_pump_cmd`, `CIP_purge_request := FALSE`; reset TON | → 550 | – | – |
| WAIT_DRAIN_VALVE_OPEN_2 (550) | – | TON 30 s → 1000; `draingValveOpen` → 560; [STOP] → 1000; [ALM] → 5000 | 30 s (cichy) | – |
| TIMER_RESET_2 (560) | reset TON | → 570 | – | – |
| WAIT_DRAIN_VALVE_CLOSED (570) | – | TON 30 s → 1000; `NOT draingValveOpen` → **540 (pętla wstecz)**; [STOP] → 1000; [ALM] → 5000 | 30 s (cichy). W symulacji (`CIP_DrainValveOpen`≡TRUE) **normalny koniec następuje przez ten 30-s timeout** | – |
| END_STOP_VALVES (1000) | `fastStop`: A, D, F, D(=E), H, J1, J2, K, N, O, P, R, S; `tankPressure.stop()+releasePressure()`; `CIP_supply/return_pump_cmd/purge_request := FALSE` | → 1010 | – | – |
| END_CLOSE_NOZZLES (1010) | `nozzles[1..n].close:=TRUE` | → 1020 | – | – |
| END_CIP_OFF (1020) | CIP off ponownie; reset TON | → 1030 | – | – |
| END_WAIT_DRAIN_VALVE (1030) | – | TON 30 s → 1040; `draingValveOpen` → 1040; [ALM] → 5000 | 30 s | – |
| END_DONE (1040) | `done:=TRUE`, `running:=FALSE`, `xTankStartEmptying:=FALSE` | → IDLE | – | – |
| ERROR (5000) | `done:=TRUE`, `running:=FALSE`, `xTankStartEmptying:=FALSE` (bez kodu błędu) | → 1000 | – | – |

### 1.5 Zakończenie normalne – stan końcowy
FB: wszystkie zawory A, D, F, H, J1, J2, K, N, O, P, R, S zamknięte; dysze zamknięte; ciśnienie zatrzymane + zrzut; CIP supply/return/purge OFF. Worker: `sealingCleanValve` zamknięty (przed odczekaniem `AfterEmptyingTankTime`), dysze wracają do pozycji 0, regulator ciśnienia na PLC/min. Uwaga: J1/J2 (spust kolektora) zamykane w FB **przed** odczekaniem i podniesieniem dysz → resztki/ociekanie zostają w kolektorze/kubkach.
Czas trwania końcówki (realny CIP): 0–90 s cichych timeoutów 30 s; w symulacji zawsze +30 s.

### 1.6 Zachowanie przy stopie / błędzie / zaniku safety
| Moment | Stop HMI (`wMBStop_Cleaning.0`) / PackML Stop | Alarm globalny | Zanik E-stop/osłony (`emergencyDelayed=FALSE`) / `fillerRDY` |
|---|---|---|---|
| Worker 10–30 (zjazd dysz) | worker → END: `sealingCleanValve.fastStop()`, `nozzlePosCleaning.stop()` (nieskuteczne), `tankEmptying.stop()`. **UWAGA:** FB dysz kontynuuje zjazd i w kroku 150 **otwiera `sealingCleanValve` po zakończeniu workera – zawór zostaje otwarty bez właściciela**; dysze zostają w pozycji mycia. | FB dysz: `extError` → stopMove → 5000 (sealing nie otwierany). Worker → END. | Oś zwykle traci zasilanie; FB dysz nie reaguje na `enable` (czeka na błąd osi). Worker → END. |
| FB 5–30 (purge request, ciśnienie) | FB → 1000 (w kroku 30 przez 5000): wszystko zamknięte, zrzut ciśnienia. Purge request zdejmowany natychmiast. | j.w. | WORK_CTRL_ESTOP: VALVE_OFF + zrzut ciśnienia; worker → END → FB 1000 w następnym cyklu. |
| FB 100–130 (A+F otwarte, ciśnienie, purge do tote) | FB → 1000: A, F zamknięte, pompa powrotna CIP i purge OFF **w tym samym cyklu** (brak sekwencji: najpierw źródło, potem zawory). **UWAGA:** produkt pozostaje w linii i zbiorniku; ciśnienie zrzucane – brak rozlania, ale linia/zbiornik częściowo pełne, a stan „przerwanego purge” nie jest zapamiętany (ponowny start zaczyna od nowa). | j.w. | Krańcówki fałszowane `xSafetyOff` → krok 100 może „przejść” do 110/120 przed reakcją workera (1–2 cykle). Zawory fizycznie opadają (brak powietrza). |
| FB 200–230 (F otwarte, zbiornik się opróżnia) | → 1000 zamknięcie F, zrzut ciśnienia. Zbiornik częściowo pełny. | j.w. | j.w. |
| FB 310–330 (N, O, P, R, S, J1, J2 + dysze otwarte) | → 1000/1010: zawory i dysze zamknięte jednocześnie. Worker: END → `sealingCleanValve.fastStop()` **bez podniesienia dysz**. **UWAGA (rozlanie):** kolektor/kubki mogą być pełne (J1/J2 zamknięte w tej samej chwili), uszczelnienie zwolnione, dysze zostają w dolnej pozycji mycia → ryzyko wycieku z kubków/tacy; kolejna produkcja wymaga ręcznego powrotu dysz (inicjalizacja). | FB dozowania dysz zamyka dysze (extError); FB → 5000 → 1000. Reszta j.w. | VALVE_OFF **nie zamyka J1, J2, sealing, dysz** – dysze zamyka FB dozowania (`enable=FALSE`), J1/J2 zamyka dopiero FB w kroku 1000 (po reakcji workera). |
| FB 510–570 (bez ciśnienia, dysze i spusty otwarte, handshake drain CIP) | → 1000. | → 5000 → 1000. **UWAGA:** przy trwałym alarmie i `draingValveOpen=FALSE` FB krąży 1000→1010→1020→1030→5000→1000… (timer 30 s resetowany w 1020), nigdy nie wraca do IDLE dopóki alarm trwa (zawory zamknięte, więc bez rozlania). | j.w. |
| Worker 300–320 (po FB, powrót dysz) | 300 – brak reakcji na stop (przejście natychmiastowe), 305 → END (dysze zostają na dole, sealing zamknięty), **320 – Stop HMI i E-stop ignorowane** (czeka na `doneBack`; wyjście tylko przez globalAlarm / `initializationRunning` / `NOT initializationStatus`). | 320: `nozzlePosCleaning.stop()` (nieskuteczne) → END. | FB dysz w kroku 0 czeka na `enable` → worker wisi, dopóki init nie zgaśnie. |

Ogólne: brak „kontrolowanego zatrzymania” – każdy stop = natychmiastowy `fastStop` wszystkich zaworów + zrzut ciśnienia + wyłączenie CIP w jednym cyklu; brak zapamiętania kroku do wznowienia; `ERROR` ustawia `done:=TRUE` (worker nie odróżnia błędu od sukcesu – przy błędzie FB bez globalAlarmu worker przechodzi normalną ścieżką CLEAN_STOP → powrót dysz).

### 1.7 Zależności od FL2 / drugiego fillera
- Start blokowany przez `ETH_OtherFL_ClnVentActive` (FL1: `:= ETH_FL2ToFL1_ClnVentActive`; FL2: `:= ETH_FL1ToFL2_ClnVentActive`).
- FL1 publikuje `ETH_FL1ToFL2_ClnVentActive` (WORK_ETH_CHG l.136). **FL2 nie ma odpowiedniego przypisania** `ETH_FL2ToFL1_ClnVentActive` (zmienna tylko zadeklarowana w GV_ETH_FL2_TO_FL1) → w FL1 blokada „drugi filler myje” nigdy nie zadziała; działa tylko kierunek FL1 → FL2.
- Blokada sprawdzana tylko przy przyjęciu bitu startu – brak reakcji, gdy drugi filler wystartuje później (zależność jednostronna, brak master/slave).
- FL2: `MainValveAirPressureSensor` (ctrl kontroli krańcówek A, D, N, O, P, R, S, J1, J2) pochodzi z FL1 przez NVL (`ETH_FL1ToFL2_xIn_MainValveAirPressureSensor`).

### 1.8 Znalezione problemy (Emptying)
1. `SELECT_DRAIN_MODE (60)` martwy – parametry `timeDrainingByDrain/timeTankEmptying = 0` nie pomijają faz; zawsze A+F 30 s → zbiornik → dysze.
2. `timeDrainingByDrain` = 30.0 na sztywno (bez latch); przy latch `timeTankEmptying := tankEmptying_timeAfterEmptying` (zła zmienna); `timeAfterEmptying`, `CIPreturnPumpSpeed` nieużywane.
3. `rPressureValue < 10` (kroki 10, 510) zawsze TRUE (bary) – brak czekania na zrzut ciśnienia.
4. Brak timeoutów: 5, 30, 100, 200, 230 (zależy od czujnika poziomu), 310, 320, worker 30, 100, 110, 320.
5. Kroki 530–570: logika handshake zaworu spustowego CIP zapętlona (570 → 540 gdy zawór się zamknie) i kończona cichymi 30-s timeoutami bez alarmu; w symulacji koniec zawsze po timeout 30 s.
6. `OPEN_NOZZLES`: `xAllNozzleOpen` sprawdza na sztywno 32 dysze niezależnie od `iNrNozzlesInMachine`.
7. `WAIT_PRESSURE_OK`: stop → ERROR (inne kroki → END_STOP_VALVES) – niespójne, efekt ten sam.
8. `ERROR` bez kodu przyczyny; `done:=TRUE` także przy błędzie.
9. `vD_tankDirectInput` i `vE_inletDrainValve` to ten sam obiekt `machine.vD_inletDrainValve` (relikt).
10. Pętla 1000→…→5000 przy trwałym alarmie i braku sygnału drain CIP.
11. Worker: `nozzlePosCleaning.stop()` nie działa (FB dysz ignoruje `xStopCleanPos`) → sealing valve może zostać otwarty po przerwaniu (patrz 1.6); kroki 300/320 bez obsługi stopu; brak blokady wobec Connection/Tank/Nozzles cleaning standalone.
12. Wyścig startu: jeśli FB jest jeszcze w ścieżce END (do 30 s w 1030) w chwili ponownego startu, `END_DONE` kasuje `xTankStartEmptying` → worker wisi w CLEAN_START bez timeoutu.
13. FL1/FL2: FB i worker identyczne; różnice tylko w mapowaniu ETH (pkt 1.7), pozycji mycia dysz (2850/2700) i K (FL2 ma fizyczne wyjście).

---

## 2. Mycie przyłącza (Connection cleaning / bypass) – `worker_connection_cleaning` + `FB_CLEAN_CONNECTION`

### 2.1 Cel i wyzwalanie
- Cel: mycie medium CIP linii zasilającej i armatury zbiornika: (a) linia do spustu D (bypass, A zamknięte), (b) zawór A z przepływem przez zbiornik do spustu F, (c) kolejno spusty kolektora O → P → R → S (przez N). Utrzymanie poziomu w zbiorniku (`maintainTankLevel`). Pętla rund aż do końca etapu CIP „bypass” (`StageEnd`).
- Start HMI: `wMBRun_Cleaning.1` (%MW80.1) → `xMB_ConnectionTankAutoClean:=TRUE` **tylko gdy** `NOT xTank_Flag_RUN AND NOT xMB_AutoCleaning`. Stop HMI: `wMBStop_Cleaning.1` (%MW81.1).
- Ten sam FB woła też `worker_autoCleaning` (kroki CONNECTION_START/WAIT/STOP, gdy `CIP_BypassCleaning_stage` w SELECT_STAGE) – to właściwe użycie w CIP z PackML (tryb cleaning). `worker_autoCleaning` STOP/FINISH_RESET kasuje też `xMB_ConnectionTankAutoClean`.
- `StageEnd := NOT CIP_BypassCleaning_stage` (WORK_TANK_DRIVES).
- Kasowanie `xMB_ConnectionTankAutoClean`: tylko Stop HMI, worker END, worker_autoCleaning STOP/FINISH/ERROR. **Nie** kasuje: PackML Stop, MAN_INIT, brak bazowania osi.
- Task: MAST.

### 2.2 Warunki startu (blokady)
| Blokada | Jest? |
|---|---|
| Produkcja/zbiornik w RUN (`xTank_Flag_RUN`) | tak (przy przyjęciu) |
| AutoCleaning (PackML) | tak (ale autoCleaning NIE sprawdza `xMB_ConnectionTankAutoClean` → możliwe równoległe sterowanie tym samym FB) |
| Emptying, venting, oil flush, tank/nozzles cleaning, blowing standalone | **nie** |
| Drugi filler (`ETH_*ClnVentActive`) | **nie**; `xMB_ConnectionTankAutoClean` nie wchodzi do `ETH_FL1ToFL2_ClnVentActive` |
| Pozycja dysz w myciu / sealing / taca | **nie** (worker nie zjeżdża dyszami; autoCleaning sprawdza `nozzleOnCleaningPos`) |
| Alarm / E-stop | od kroku 30 workera |
| Poziom, ciśnienie | nie |

### 2.3 Worker `worker_connection_cleaning` – `distep_ConnectonTankAutoClean : E_ConnectionWorkerStep`
**[ABORT-W]** = `NOT xMB_ConnectionTankAutoClean` OR `NOT emergencyDelayed` OR `globalAlarm` → END.

| Krok (enum, nr) | Co robi | Przejście | Timeout / alarm | Parametr HMI |
|---|---|---|---|---|
| IDLE (0) | – | `xMB_ConnectionTankAutoClean` → `xStopTank:=TRUE`, `xMB_TankPressure_OFF:=FALSE` → 10 | – | `wMBRun_Cleaning.1` |
| PASS_10 (10), PASS_20 (20) | przelotowe (martwe) | → 20 → 30 | – | – |
| CHECK_START (30) | – | domyślnie → 100; [ABORT-W] → END | – | – |
| CLEAN_START (100) | `connectionCleaning.drive.startClean()` | `state.running` → 110; [ABORT-W] → END | brak | – |
| CLEAN_WAIT (110) | – | `state.done` → 120; [ABORT-W] → END | brak (całe FB) | – |
| CLEAN_STOP (120) | `connectionCleaning.drive.stop()` | → 300 | – | – |
| CHECK_TIME_REMAINING (300) | – | `TimeRemainingFlushing = 0 OR TimeRemainingInCIP = 0` (praktycznie zawsze TRUE – `TimeRemainingFlushing` nigdy nie zapisywany) → 301; [ABORT-W] → END | – | – |
| CHECK_CIP_END (301) | – | `CIP_Inputs.CIP_End` → 310; `(TimeRemainingFlushing>0 OR TimeRemainingInCIP>0) AND CIP_running` → **100 (kolejna runda)**; [ABORT-W] → END | **brak timeoutu** (gdy ani End, ani running) | – |
| PASS_310 (310) | przelotowy | → 320 | – | – |
| CHECK_INIT (320) | – | domyślnie → 330; `globalAlarm`/`initializationRunning`/`NOT initializationStatus` → END (to samo) | – | – |
| PASS_330 (330) | przelotowy | → END | – | – |
| END (1000) | `CIP_Outputs.CIP_ready:=FALSE`, `CIP_open_drain:=FALSE`, `xMB_TankPressure_OFF:=FALSE`, `xMB_ConnectionTankAutoClean:=FALSE`, regulator ciśnienia PLC/min, `nozzlePosCleaning.drive.stop()`, `connectionCleaning.drive.stop()` | → IDLE | – | – |

### 2.4 FB `FB_CLEAN_CONNECTION` – `distep_FB_ConnectionClean : E_ConnectionCleaningStep`
Podłączenie: jak Emptying (`rSetPressure := wMB_EmptyingPointPressure…/100`, `xAlarm := xMBErr_FAULT OR xTank_MBErr_FAULT`, `vD_tankInletDrain := machine.vD_inletDrainValve`), `StageEnd := NOT CIP_BypassCleaning_stage`.
Parametry (latch FALSE / TRUE):
- `inletDrainCleaningDuration` = `wMB_TankClean_InletValveCleaningTime` (%MW3129) [s] / `cleaning_param.connectionCleaning_inletDrainCleaningDuration` – używany dla fazy D **i** fazy A.
- `mainInletValveCleaningDuration` = `wMB_TankDrainTime` (%MW474) [s] (oba przypadki) – mimo nazwy używany dla faz O, P, R, S (każda osobno).
- `setTankLvlMax` = `wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10` (%MW3148, [0.1 L]) / `cleaning_param.connectionCleaning_setTankLvlMax`.
- `setTankLvlMin` = `wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10` (%MW3157) / **`…/100` przy latch (niespójna skala)**.
- `timeAfterEmptying`, `CIPsupplyPumpSpeed`, `CIPreturnPumpSpeed` – nieustawiane/nieużywane (prędkości pomp CIP = 0 wpisywane gdy `xStartConnectionClean`); `xTankEmpty`, `TON_EmptyingTank`, `timWaitAfterEmptying` – martwe.
- Ciśnienie zadane faktycznie: `wMB_CleanSetPointPressureMeasureBuffertank` (worker_tank_pressure), ale start/zrzut decyduje `wMB_EmptyingPointPressure…>0`.

`maintainTankLevel()` (kroki 220, 245, 265, 285, 305): jeśli `lineConfig.maintainTankLevel_bypass_Cleaning` (=TRUE w konfiguracji) → `volume > setTankLvlMax` ⇒ `vD.fastStart()`, `volume < setTankLvlMin+2` ⇒ `vD.fastStop()`; w przeciwnym razie histereza na A (`fastStop` przy max, `fastStart` przy min+2).

**[STOP]** = `NOT xStartConnectionClean`; **[ALM]** = `xAlarm`; **[SE]** = `StageEnd`; **[CIPX]** = `NOT CIP_input.CIP_running` → ERROR.

| Krok (enum, nr) | Co robi (zawory / CIP / ciśnienie) | Przejście | Timeout / alarm | Parametr |
|---|---|---|---|---|
| IDLE (0) | – | `xStartConnectionClean` → `done:=FALSE`, `running:=TRUE`, `tankPressure.stop()+releasePressure()` → 5 | – | – |
| WAIT_CIP_READY (5) | `CIP_Stage<>1` → `CIP_open_drain:=TRUE`, `CIP_blow_request:=FALSE`; `=1` → odwrotnie | `CIP_Route_ok AND CIP_Ready AND ((Stage<>1 AND CIP_DrainValveOpen) OR (Stage=1 AND CIP_BlowReady))` → 10; [STOP] → 1000; [ALM] → 5000 | **brak** | – |
| RESET_TIMERS (10) | reset TON | → 20 | – | – |
| SET_PRESSURE (20) | `rSetPressure>0` → `tankPressure.start()` (zadane Clean SP) inaczej `releasePressure()` | → 30 | – | `wMB_CleanSetPointPressureMeasureBuffertank`, `wMB_EmptyingPointPressureMeasureBuffertank` |
| WAIT_PRESSURE_OK (30) | – | `xPressureValueOk` → 100; [STOP] → 5000; [ALM] → 5000 | **brak** | `wMB_PressureTolerance` |
| OPEN_INLET_DRAIN (100) | `vN.fastStop()`, `vD.fastStart()` | `vD.outOK` → 105; [STOP] → 1000; [ALM] → 5000 | brak (alarm krańcówki D 4 s) | – |
| CLOSE_INLET_VALVE (105) | po 1 s: `fastStop` A, N, O, P, R, S | `vA.inOK` → 110; [STOP] → 1000; [ALM] → 5000 | brak | – |
| WAIT_CIP_RUNNING (110) | `CIP_ready:=TRUE`, `CIP_supply:=TRUE`, `CIP_open_drain:=FALSE` | `CIP_running AND CIP_remaining_time_stage>0` → `CIP_ready_next_stage:=FALSE`, `CIP_return_pump_cmd:=TRUE` → 120; [STOP] → 1000; [ALM] → 5000 | **brak** | – |
| INLET_DRAIN_TIMER_RESET (120) | reset | → 130 | – | – |
| CLEAN_INLET_DRAIN (130) | CIP płynie linią → D (A zamknięte) | TON → 200; [SE] → 500; [STOP] → 1000; [ALM] → 5000; [CIPX] → 5000 | czas | `wMB_TankClean_InletValveCleaningTime` |
| OPEN_DRAIN_INLET (200) | `vF.fastStart()`, `vA.fastStart()` (D nadal otwarte) | `vF.outOK AND vA.outOK` → 205; [STOP] → 1000; [ALM] → 5000 | brak | – |
| CLOSE_INLET_DRAIN (205) | po 1 s `vD.fastStop()` | `vD.inOK` → 210; [STOP]/[ALM] | brak | – |
| INLET_TIMER_RESET (210) | reset | → 220 | – | – |
| CLEAN_INLET (220) | CIP: linia → A → zbiornik → F; `maintainTankLevel()` | TON → 230; [SE] → 500; [STOP] → 1000; [ALM] → 5000; [CIPX] → 5000 | czas | `wMB_TankClean_InletValveCleaningTime`, MAX/MIN_CLEAN |
| OPEN_MANIFOLD_O (230) | `fastStart` N, O | `vN.outOK AND vO.outOK` → 235; [STOP]/[ALM] | brak | – |
| CLOSE_DRAIN (235) | po 1 s `vF.fastStop()` | `vF.inOK` → 240 | brak | – |
| MANIFOLD_O_TIMER_RESET (240) | reset | → 245 | – | – |
| CLEAN_MANIFOLD_O (245) | CIP: A → zbiornik → N → kolektor → O; `maintainTankLevel()` | TON → 250; [SE] → 500; [STOP]; [ALM]; [CIPX] | czas | `wMB_TankDrainTime` |
| OPEN_MANIFOLD_P (250) | `vP.fastStart()` | `vN.outOK AND vP.outOK` → 255 | brak | – |
| CLOSE_MANIFOLD_O (255) | po 1 s `vO.fastStop()` | `vO.inOK` → 260 | brak | – |
| MANIFOLD_P_TIMER_RESET (260) / CLEAN_MANIFOLD_P (265) | jak O, spust P | TON → 270; [SE] → 500; … | czas | `wMB_TankDrainTime` |
| OPEN_MANIFOLD_R (270) / CLOSE_MANIFOLD_P (275) / MANIFOLD_R_TIMER_RESET (280) / CLEAN_MANIFOLD_R (285) | jak wyżej, R; zamknięcie P | … → 290 | czas | `wMB_TankDrainTime` |
| OPEN_MANIFOLD_S (290) / CLOSE_MANIFOLD_R (295) / MANIFOLD_S_TIMER_RESET (300) / CLEAN_MANIFOLD_S (305) | jak wyżej, S; zamknięcie R | TON → 310 | czas | `wMB_TankDrainTime` |
| CHECK_STAGE_END (310) | – | [SE] → 500; inaczej → **100 (kolejna runda w FB)** – zawór S i N pozostają otwarte do 105 | – | – |
| STAGE_END_OPEN_INLET_DRAIN (500) | `vD.fastStart()`, `CIP_open_drain:=FALSE` | → 505 | – | – |
| STAGE_END_DELAY (505) | 1 s | → 510 | – | – |
| STAGE_END_CLOSE_VALVES (510) | `fastStop` A, F, N, O, P, R, S; **`vD.fastStart()` (D zostaje otwarte)** | → 1000 | – | – |
| END (1000) | `done:=TRUE`, `running:=FALSE`, `xStartConnectionClean:=FALSE` | → 1010 | – | – |
| END_CLOSE_VALVES (1010) | `fastStop` A, F, H, J1, J2, K, N, O, P, R, S (**bez D**); `tankPressure.stop()+releasePressure()`; `CIP_supply:=FALSE`, `CIP_return_pump_cmd:=FALSE` (CIP_ready/open_drain bez zmian) | → 1020 | – | – |
| END_CLOSE_NOZZLES (1020) | `nozzles[].close:=TRUE` | → 1030 | – | – |
| END_DONE (1030) | – | → IDLE | – | – |
| ERROR (5000) | `done:=TRUE`, `running:=FALSE`, `xStartConnectionClean:=FALSE` | → 1010 | – | – |

Uwaga do kroków z timerem 1 s (105, 205, 235, 255, 275, 295): przejście [STOP]/[ALM] sprawdzane niezależnie od timera; brak timeoutu na krańcówkę.

### 2.5 Zakończenie normalne – stan końcowy
Koniec etapu bypass (`StageEnd`): 500→510→1000→1010: A, F, N, O, P, R, S, H, J1, J2, K zamknięte; **D otwarte** (celowo 500/510 – odpływ resztek z linii, ale nikt go potem nie zamyka: ani FB, ani worker_connection_cleaning END; zamyka dopiero worker_autoCleaning STOP/FINISH_RESET lub VALVE_OFF przy safety); ciśnienie zrzucone; CIP supply i pompa powrotna OFF; `CIP_ready` i `CIP_open_drain` zostają aż do END workera. W zbiorniku pozostaje medium CIP (brak opróżnienia w tej sekwencji).
Między rundami workera (CHECK_CIP_END → CLEAN_START) FB przechodzi pełne END: zamknięcie zaworów, **wyłączenie CIP supply/pompy i zrzut ciśnienia**, potem ponownie 5→…→110 – cykliczne wyłączanie/załączanie CIP.

### 2.6 Zachowanie przy stopie / błędzie / zaniku safety
| Moment | Stop HMI / koniec autoCleaning | Alarm | E-stop / `fillerRDY` / brak powietrza |
|---|---|---|---|
| 5–30 | → 1000/5000 → 1010: zamknięcie, zrzut ciśnienia; `CIP_open_drain` zostaje TRUE do END workera (1 cykl później). | → 5000 → 1010 | VALVE_OFF + zrzut; worker END → FB stop. |
| 100–130 (D otwarte, CIP do D) | → 1010: **D nie jest zamykany** → linia wlotowa zostaje otwarta do odpływu. CIP supply/pompa OFF tym samym cyklem co zamknięcie pozostałych zaworów. **UWAGA:** przy ponownym podaniu produktu (start produkcji) produkt może trafić przez D do odpływu, dopóki D nie zostanie zamknięty (VALVE_OFF/autoCleaning). | → 5000 → 1010 (j.w.). Także [CIPX] w 130 → ERROR. | VALVE_OFF zamyka D (jednorazowo). Jeśli brak tylko powietrza (bez E-stop) – `xSafetyOff` fałszuje krańcówki, worker nie sprawdza powietrza → **UWAGA:** sekwencja i pompa CIP pracują dalej „na ślepo” przy fizycznie zamkniętych zaworach (o ile brak powietrza nie generuje globalAlarm). |
| 200–220 (A+F otwarte, D zamykane, utrzymanie poziomu przez D/A) | → 1010: A, F zamknięte, D – stan zależny od `maintainTankLevel` (może zostać otwarte). Medium CIP w zbiorniku pod zrzucanym ciśnieniem – bez spustu. | j.w. | j.w. |
| 230–305 (A, N, O/P/R/S otwarte; spust kolektora) | → 1010: zamknięte A, N, O–S, J1, J2; dysze zamykane. **UWAGA:** zamknięcie wszystkiego naraz przy pracującej do tego cyklu pompie CIP (brak sekwencji: pompa → odczekanie → zawory) – uderzenie ciśnienia; zbiornik i kolektor pełne medium CIP; jeśli dysze nie są w pozycji mycia (worker standalone tego nie wymusza), spust kolektora przez O–S może iść na tacę/zewnątrz – do weryfikacji mechanicznej. | j.w. | j.w.; J1/J2 nie są w VALVE_OFF (tu i tak zamknięte). |
| 310 / pętla rund | j.w. | j.w. | j.w. |
| Worker 300/301 (FB już zatrzymany, CIP OFF, D otwarte) | → END. | → END | → END |

Brak kontrolowanego zatrzymania: brak etapu „dokończ rundę / wypłucz / opróżnij”, brak zapamiętania kroku, brak rozróżnienia błąd/sukces (`ERROR` → `done:=TRUE` → worker traktuje jak koniec rundy i może wystartować kolejną rundę, jeśli CIP nadal `running` i jest czas!). **UWAGA:** po błędzie FB (alarm `xAlarm` = globalAlarm worker też łapie, ale [CIPX] `NOT CIP_running` w krokach 130–305 kończy FB jako ERROR bez alarmu globalnego) worker w CHECK_CIP_END może zrestartować FB.

### 2.7 Zależności od FL2 / drugiego fillera
- Brak jakichkolwiek blokad ETH. `xMB_ConnectionTankAutoClean` nie jest publikowany do drugiego fillera (nie wchodzi do `ETH_FL1ToFL2_ClnVentActive`).
- Pośrednio: FL2 korzysta z czujnika ciśnienia powietrza zaworów FL1 (`MainValveAirPressureSensor` przez NVL) do kontroli krańcówek.
- Wspólny CIP (symulowany): oba fillery niezależnie wystawiają `CIP_ready/supply/open_drain` – brak koordynacji master/slave.

### 2.8 Znalezione problemy (Connection)
1. **D (`vD_inletDrainValve`) nie jest zamykany w END_CLOSE_VALVES ani w END workera**; STAGE_END_CLOSE_VALVES wręcz go otwiera. Po standalone connection cleaning D zostaje otwarty.
2. `CHECK_TIME_REMAINING` (300): warunek `… = 0 OR … = 0` zawsze prawdziwy (prawdopodobnie miało być AND); `TimeRemainingFlushing` nigdy nie zapisywany.
3. `CHECK_CIP_END` (301), `WAIT_CIP_READY` (5), `WAIT_PRESSURE_OK` (30), `WAIT_CIP_RUNNING` (110), wszystkie kroki na krańcówkach – brak timeoutów.
4. Każda runda workera = pełne wyłączenie CIP/ciśnienia i ponowny start (FB END między rundami) + wewnętrzna pętla FB 310 → 100 – dwa poziomy pętli.
5. Parametry: nazwy odwrotne do użycia (`inletDrainCleaningDuration` dla D i A, `mainInletValveCleaningDuration`=`wMB_TankDrainTime` dla O–S); `setTankLvlMin` /10 vs /100 przy latch; prędkości pomp CIP nieustawiane (wpisywane 0); `timeAfterEmptying`, `xTankEmpty` (próg 10 na sztywno), `TON_EmptyingTank` martwe.
6. Decyzja start/zrzut ciśnienia na podstawie `wMB_EmptyingPointPressure…`, a zadane z `wMB_CleanSetPointPressure…`.
7. `WAIT_PRESSURE_OK`: stop → ERROR (gdzie indziej → END) – niespójne.
8. Worker: kroki PASS_10, PASS_20, PASS_310, PASS_330 martwe; CHECK_INIT – wszystkie gałęzie prowadzą do END; `nozzlePosCleaning.drive.stop()` w END bez sensu (worker nie rusza dyszami).
9. Brak blokad wzajemnych z emptying/venting/oil flush/tank/nozzles cleaning i z autoCleaning (autoCleaning nie sprawdza `xMB_ConnectionTankAutoClean`; dwa źródła komend do jednego FB). PackML Stop i MAN_INIT nie kasują `xMB_ConnectionTankAutoClean`.
10. `CIP_ready`/`CIP_open_drain` nie są kasowane przez FB (tylko przez worker END / autoCleaning) – przy wywołaniu z autoCleaning zostają do STOP/FINISH.
11. `ERROR` bez przyczyny, `done:=TRUE` – worker może po błędzie rozpocząć kolejną rundę.
12. FL1/FL2: FB i worker funkcjonalnie identyczne (różnice tylko białe znaki).

---

## 3. Urządzenie mycia dysz i zawór „sealing clean” – podsumowanie dla projektu
- Używane przez: worker_tank_emptying (start/back), worker_nozzles_cleaning, worker_blowing, worker_autoCleaning, worker_autoVenting (tylko start). **Nie** przez worker_connection_cleaning.
- `sealingCleanValve` otwierany w dwóch miejscach (FB dysz krok 150 i worker NOZZLE_CLEAN_WAIT), zamykany przez workery (300, 320, END) i FB dysz (200). Brak krańcówek → `inOK/outOK` natychmiast. VALVE_OFF go nie zamyka.
- **UWAGA:** FB dysz nie da się zatrzymać metodą `stop()`, nie reaguje na `enable` w trakcie ruchu, nie ma timeoutów kroków; przerwanie workera w trakcie zjazdu kończy się otwarciem sealing valve bez właściciela i dyszami na dole.
- Różnica FL1/FL2: `config.nozzlesPos_Clean` 2850 / 2700.

## 4. Różnice FL1 / FL2 zmieniające zachowanie (zakres S1)
| Obszar | FL1 | FL2 |
|---|---|---|
| Publikacja „myję/venting” do drugiego fillera | `ETH_FL1ToFL2_ClnVentActive := xMB_EmptyingTankAutoClean OR xMB_AutoVentingStart OR xMB_AutoCleaning OR xMB_OilFlush` | **brak przypisania** `ETH_FL2ToFL1_ClnVentActive` |
| Blokada startu emptying | `ETH_OtherFL_ClnVentActive := ETH_FL2ToFL1_ClnVentActive` (zawsze FALSE → blokada martwa) | `:= ETH_FL1ToFL2_ClnVentActive` (działa) |
| PackML start / oil flush / MAN_WORK_MFILL | używają `ETH_FL2ToFL1_ClnVentActive` (zmienna odbierana, ale FL2 jej nie ustawia) | używają **własnej wysyłanej** `ETH_FL2ToFL1_ClnVentActive` (zawsze FALSE) zamiast `ETH_OtherFL_ClnVentActive` → blokada martwa |
| `MainValveAirPressureSensor` (kontrola krańcówek zaworów) | własne wejście | z FL1 przez NVL |
| Zawór K | brak fizycznego wyjścia | `qwModule_12_QW0.5` |
| Pozycja mycia dysz | 2850 | 2700 |
| Zawór X (płukanie kolektora) | steruje `ETH_FL1ToFL2_OpenValveX := vX.state.out` | `vX` otwierany/zamykany zboczem `ETH_FL1ToFL2_OpenValveX` z FL1 (FL1 jest masterem zaworu X FL2); w S1 nieużywany |
| FB_TANK_EMPTYING, FB_CLEAN_CONNECTION, workery, VALVE_OFF, WORK_CTRL_ESTOP, FB_NOZZLE_POS_CLEAN | identyczne | identyczne (białe znaki) |

# FIL-50 / S2 – Obecne sekwencje: Tank cleaning (sprayballe) i Nozzles cleaning (FL1, wzorzec)

Źródło: `fl1_unilever_CL200 ... Application.application.xml.v3^\` (tylko odczyt). FL2 porównany `diff -r` – różnice tylko kosmetyczne (whitespace, komentarz w kroku 501). Jedyna różnica, która zmienia zachowanie: `machine.config.nozzlesPos_Clean` FL1 = 2850, FL2 = 2700 (pozycja osi dysz przy myciu, w `simulation_config`). FL2 w `POU_Tank_Main` dodatkowo woła `worker_ethip_params()`, co nie ma wpływu na mycie.

---

## 0. Kontekst wspólny dla obu sekwencji

### 0.1 Wywołania / task
- Task **MAST, 15 ms**: `POU_Main` → `POU_Tank_Main` → kolejno: `WORK_TANK_DRIVES` (wywołanie FB: `machine.tankCleaning.drive(...)`, `machine.nozzlesCleaning.drive(...)` z mapowaniem zaworów) → `worker_tank_valves*` (FB_ACTUATOR zaworów + wyjścia IO) → ... → `worker_tank_emptying`, `worker_connection_cleaning`, **`worker_nozzles_cleaning`**, **`worker_tank_cleaning`**, `worker_blowing`, `worker_autoCleaning`, `worker_tank_oilFlush`, `worker_autoVenting`, `worker_tank_pressure`.
- Ważne: FB-y wykonują się w `WORK_TANK_DRIVES`, czyli **przed** workerami w tym samym cyklu. `startClean()`/`stop()` wywołane przez worker działa od następnego cyklu.
- Oba FB są uruchamiane z **dwóch miejsc**:
  1. samodzielnie z HMI przez `worker_tank_cleaning` / `worker_nozzles_cleaning`,
  2. w sekwencji automatycznej `worker_autoCleaning` (kroki `TANK_PREPARE/START/WAIT/STOP` i `NOZZLES_PREPARE/START/WAIT/STOP`, wybór w `SELECT_STAGE` na podstawie `CIP_TankCleaning_stage` / `CIP_NozzlesCleaning_stage`).
  Oba wołają to samo `machine.tankCleaning.drive` / `machine.nozzlesCleaning.drive`. Blokada wzajemna jest tylko na starcie z HMI (`NOT xMB_AutoCleaning`).

### 0.2 Sygnały CIP – UWAGA: pochodzą wyłącznie z symulacji
- `machine.lineConfig.MES := SIMULATION` (`CONFIG_LINE/.../simulation_config`, FL1 i FL2). `POU_Medium` → `worker_MES_Sim` → akcja `ProcessComSimulation_Signals`. To jedyne miejsce, które zapisuje `CIP_Inputs.*`, `CIP_DrainValveOpen` i `CIP_*_stage`:
  - `CIP_DrainValveOpen := TRUE`, `CIP_Inputs.CIP_running := TRUE`, `CIP_Route_ok := TRUE`, `CIP_Return_pump_running := TRUE` – **na stałe**,
  - `CIP_Ready := TRUE`, bo `CIPDestination` jest wymuszone na 1,
  - `CIP_Stage` – **nigdzie nie przypisywany** (zawsze 0), `CIP_BlowReady` – **nigdzie nie przypisywany** (zawsze FALSE; sprawdzone w FL1 i FL2, w `Symbols.symbolconfig` jest tylko `FillerProcessCom`, nie ma `CIP_Inputs`),
  - etapy (`CIP_BypassCleaning_stage` / `CIP_TankCleaning_stage` / `CIP_NozzlesCleaning_stage` / `CIP_Drain_Stage`) przełącza wewnętrzny automat `stepStage` na timerach 1 min / 1 min / 2 min, ale tylko gdy `CIP_Outputs.CIP_ready = TRUE`. Gdy `CIP_ready = FALSE`, `stepStage := 0`, a flagi etapów zostają z ostatnią wartością (po pełnym cyklu wszystkie są FALSE).
  - `CIP_End := TRUE`, gdy `CIP_remaining_time_stage <= 1` albo `CurrentCIPStage = 6`.
- `StageEnd` podawany do FB (w `WORK_TANK_DRIVES`): `tankCleaning.drive.StageEnd := NOT CIP_TankCleaning_stage`, `nozzlesCleaning.drive.StageEnd := NOT CIP_NozzlesCleaning_stage`. **Poza etapem symulacji StageEnd = TRUE.**

### 0.3 Wspólne wejścia FB (z `WORK_TANK_DRIVES`)
- `volumeMeasureBuffertank := rVolumeMeasureBuffertank_L` (czujnik analogowy poziomu; zbiornik ok. 700 L).
- `rSetPressure := wMB_EmptyingPointPressureMeasureBuffertank / 100` (%MW3139, jednostka 0,01 bar → bar).
- `xAlarm := xMBErr_FAULT OR xTank_MBErr_FAULT`.
- `iNrNozzlesInMachine := machine.config.iNozzleNumbers` (32).
- Parametry: przy `xMBParam_CleaningParamLatch = FALSE` (`wMBPar_Tank.4`) brane wprost z HMI `wMB_*`, przy TRUE z `machine.param.cleaning_param.*` (zatrzaskiwane w `worker_cip_param`, wołanym z PackML `starting`, krok 1000 – tylko dla startu produkcyjnego, bo cleaning/venting idzie do kroku 2000).
- `vE_inletDrainValve` jest zmapowany na **ten sam** `machine.vD_inletDrainValve` (D = E).

### 0.4 Znaczenie zaworów (z nazw IO / OPC / FillerProcessCom)
| Litera | Zmienna | Wyjście IO | Znaczenie (z nazw) |
|---|---|---|---|
| A | `machine.vA_MainInletValve` | (worker_tank_valves_AL_OP_RST) | główny zawór wlotowy do zbiornika (produkt/CIP) |
| D (=E) | `machine.vD_inletDrainValve` | `D_InletDrainValve` | drenaż/bypass na wlocie przed zbiornikiem („control level by opening bypass D”), status do MES `InletDrainValve*` |
| F | `vF_TankDrainValve` | `F_TankDrainValve` | spust dna zbiornika; F=1 włącza też `DrainPneumaticPump` |
| H | `vH_sprayBollsValve` | `H_SprayballValve` | główna głowica myjąca (MES: `SprayballValve`) |
| I | `vI_sprayBollsValve` | `I_SprayballValve` | boczna głowica myjąca (MES: `SideSprayballValve`) |
| T | `vT_CIPValve` | `T_CIP_Valve` | zawór CIP (zasilanie). `enableValveT = FALSE`, więc czujniki krańcowe są symulowane (zawsze OK) |
| K | `vK_cleaningValve` | `K_cleaningValve` | zawór mycia (wg komentarzy: mycie zaworu odpowietrzającego, „venting valve cleaning”); bez czujników krańcowych |
| N | `vN_ManifoldValve` | `N_ManifoldValve` | zawór kolektora zbiornik → rozdzielacz dysz; zamykany przy utracie `fillerRDY` (`WORK_TANK_DRIVES`, `distep_SafetyHandle` 20) |
| O/P/R/S | `vO/P/R/S_ManifoldValve` | `O_Manifold_1_8_DrainValve`, `P_..._9_16`, `R_..._17_24`, `S_..._25_32` | spusty rozdzielacza dla grup dysz 1-8 / 9-16 / 17-24 / 25-32 |
| J1/J2 | `vJ1/J2_collectorDrainValve` | `J1/J2_CollectorDrainValve` | spust kolektora (wanny) pod dyszami w pozycji mycia; J1 włącza `DrainPneumaticPump` |
| – | `machine.sealingCleanValve` | `NozzleSealingCleanValve` | uszczelnienie dysz na kielichach myjących (docisk), bez czujników |
| dysze | `fillerMachine.nozzles[i].open/close` | – | zawory dozujące dysz 1..32 |

- `FB_ACTUATOR.fastStart/fastStop` ustawia `state.out` bezpośrednio, **z pominięciem** wejścia `active`. Dlatego FB myjące działają niezależnie od `machine.state.active` / `manualMode`.
- `xSafetyOff = NOT(fillerRDY AND airPressureOK AND mainAirValve_fl AND mainAirValve_tank)`. Przy `xSafetyOff` czujniki krańcowe D, F, N, O, P, R, S, J1, J2, A są **wymuszane na TRUE**, więc `outOK`/`inOK` są prawdziwe bez względu na rzeczywisty stan zaworu. Dla H, I, T tego wymuszenia nie ma.

### 0.5 Urządzenie pozycjonowania dysz do mycia (`machine.nozzlePosCleaning`, FB_NOZZLE_POS_CLEAN)
Wywoływane w `TASK/worker_nozzle_for_clean`: `enable := emergencyDelayed`, `extError := globalAlarm`.
- `init()` i `start()` (xStartCleanPos):
  - 50/60: oś dysz N1 → `NozzlesPos_Norm` (0),
  - 110/120: oś P1 (push) → `wMB_ServoPush_PosWait`,
  - 130/140: oś dysz w dół → `NozzlesPos_Clean` (FL1 2850 / FL2 2700) z prędkością 500,
  - 150: `sealingCleanValve.fastStart`, `xPositionerValvesOpen := TRUE`,
  - 160: `done`.
- `back()`:
  - 200/210: zamyka sealing valve i czeka 2 s,
  - 300/310: oś dysz → 0,
  - 320/330: P1 → pozycja normalna,
  - 340: `doneBack`.
- Błędy (oś, taca `tray`/`TrayInSens`, bariera `xNozzleBarrierOK`, `extError`) → 5000: `error`, `sealingCleanValve.deactive`.
- Pomocniczo: `machine.state.nozzleOnCleaningPos = |actPos − NozzlesPos_Clean| ≤ 20`.

### 0.6 Blokady wspólne
- `POU_Tank_Main`: gdy `NOT axisYhomed OR NOT axisPhomed`, kasuje `xMB_PressureTankAutoClean`, `xMB_NozzlesAutoClean`, `xMB_AutoCleaning` i inne. Worker wtedy przechodzi do END i woła `drive.stop()`.
- `MAN_WORK_MFILL` (wejście w MANUAL, linie 106–113) kasuje te same flagi i zamyka sealing valve.
- Kontrola wysunięcia dysz z gniazd (`TON_NozzleOut`, 500 ms → `xMBErr_NozzleXX_Extended`) jest aktywna tylko dla `xMB_AutoCleaning OR xMB_AutoVentingStart OR xMB_EmptyingTankAutoClean`. **Nie działa** dla samodzielnego Nozzles cleaning ani Tank cleaning z HMI.
- `machine.state.clearing := xMB_EmptyingTankAutoClean OR xMB_PressureTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoCleaning`.

---

## 1. TANK CLEANING (mycie zbiornika głowicami H/I + pulsowanie K)

### 1.1 Cel i wyzwalanie
- Cel: mycie wnętrza zbiornika ciśnieniowego medium CIP podawanym przez T na głowice H i I, z odprowadzeniem przez F (spust dna). Zawór K jest pulsowany (mycie zaworu odpowietrzającego). Poziom w zbiorniku jest ograniczany przez otwieranie D.
- HMI: `wMBRun_Cleaning.2` (%MW80 bit 2) → `xMBRun_PressureTankAutoClean`, stop: `wMBStop_Cleaning.2` (%MW81 bit 2). Status do HMI: `MB_StateRefresh_MFill` B02 = `xMB_PressureTankAutoClean OR machine.tankCleaning.state.running`, krok `FL_tank_cleaning_step` (`MB_REFRESH_Tank`).
- Warunek przyjęcia startu: `NOT xTank_Flag_RUN AND NOT xMB_AutoCleaning`. Start **nie** sprawdza: trybu PackML, `ETH_FL2ToFL1_ClnVentActive` (drugi filler), poziomu, ciśnienia ani pozycji dysz. Worker niczego też nie ustawia w pozycji mycia (sealing valve nie jest otwierany, jest tylko zamykany w 305).
- Z PackML (tryb Cleaning, `xMB_AutoCleaning`): `worker_autoCleaning`, gdy `SELECT_STAGE` i `RequestToCIP AND TimeRemainingInCIP>0 AND CIP_TankCleaning_stage` → `TANK_START` → `startClean()`.
- Task: MAST 15 ms.

### 1.2 Worker `worker_tank_cleaning` (E_TankCleaningWorkerStep)
| Krok | Co robi | Przejście | Timeout / alarm | Parametr |
|---|---|---|---|---|
| IDLE 0 | czeka | `xMB_PressureTankAutoClean` → `xStopTank:=TRUE` → 10 | – | – |
| PASS_10 10 / PASS_20 20 | przejściowe | → 30 | – | – |
| CHECK_START 30 | – | domyślnie → 100; `NOT xMB_PressureTankAutoClean` / `NOT emergencyDelayed` / `globalAlarm` → END | brak | – |
| CLEAN_START 100 | `tankCleaning.drive.startClean()` | `state.running` → 110; stop/emergency/globalAlarm → END | brak timeoutu na `running` | – |
| CLEAN_WAIT 110 | czeka | `state.done` → 120; stop/emergency/alarm → END | brak | – |
| CLEAN_STOP 120 | `drive.stop()` | → 300 | – | – |
| CHECK_TIME_REMAINING 300 | – | `TimeRemainingFlushing=0 OR TimeRemainingInCIP=0` → 301; **`NOT xMB_ConnectionTankAutoClean`** → END (błąd kopiuj-wklej); emergency/alarm → END | brak | – |
| CHECK_CIP_END 301 | – | `CIP_Inputs.CIP_End` → 305; `(TimeRem>0) AND CIP_running` → 100 (ponowne mycie); `NOT xMB_ConnectionTankAutoClean` → END; emergency/alarm → END | brak | – |
| SEALING_VALVE_CLOSE 305 | `sealingCleanValve.fastStop` | `inOK` → 310 (zawór bez czujnika, `inOK` od razu) | – | – |
| PASS_310 310 | – | → 320 | – | – |
| CHECK_INIT 320 | – | → 330, a przy alarmie/initRunning/`NOT initializationStatus` → END (to samo) | – | – |
| PASS_330 330 | – | → END | – | – |
| END 1000 | `CIP_ready:=FALSE`, `CIP_open_drain:=FALSE`, `xMB_TankPressure_OFF:=FALSE`, `xMB_PressureTankAutoClean:=FALSE`, sealing fastStop, regulator ciśnienia → PLC, setpoint = `iMin_AdjValve...`, `tankCleaning.drive.stop()` | → IDLE | – | – |

### 1.3 FB_TANK_CLEANING (`workTankCleaning`, E_TankCleaningStep)
Stałe:
- timery: `timVentingValveCleaning = 100 ms`, `TON_CheckTankEmpty` 1 s przy `volume <= 10` → `xTankEmpty`,
- gdy `xStartTankCleaning`, ustawia `CIP_pump_speed`/`CIP_return_pump_speed` z `param.CIPsupplyPumpSpeed/CIPreturnPumpSpeed`. Tych parametrów nikt nie zapisuje, więc = 0.

Wspólna regulacja poziomu (w krokach 200–300): `volume > setTankLvlMax` → D otwórz; `volume < setTankLvlMin` → D zamknij, `CIP_open_drain:=FALSE`.

| Krok | Co robi | Przejście | Timeout / alarm | Parametr HMI |
|---|---|---|---|---|
| IDLE 0 | przy `xStartTankCleaning`: `done:=F`, `running:=T`, `tankPressure.stop()+releasePressure()`, `iActSprayballCycle:=0` | → 5 | – | – |
| WAIT_CIP_READY 5 | `CIP_Stage<>1` (zawsze): `CIP_open_drain:=TRUE`, `blow_request:=FALSE` | `Route_ok AND Ready AND DrainValveOpen` (w symulacji od razu) → `ready_next_stage:=F` → 10; `NOT xStart` → END; `xAlarm` → ERROR | brak timeoutu | – |
| PASS_10 10 | – | → 20 | – | – |
| WAIT_PRESSURE_LOW 20 | czeka na zrzut ciśnienia | `tankPressure.state.rPressureValue < 10` → 30; stop → END; alarm → ERROR | **brak timeoutu** | – |
| RESET_TIMERS 30 | reset 5 timerów | → 110 | – | – |
| CIP_SUPPLY_ON 110 | `CIP_supply:=TRUE`, `CIP_return_pump_cmd:=TRUE` | → **300** (pomija 200–270); stop → END; alarm → ERROR | – | – |
| 200–270 (SPRAY_START … SPRAY_NEXT_CYCLE) | sekwencja naprzemienna H/I z K (F, K, T, I-stop 200 ms, H, K-stop 100 ms, H przez `sprayballDuration`, I, H-stop 1 s, I przez `sprayballDuration`, licznik cykli) | **MARTWE: żadne przejście tu nie prowadzi** | – | `wMB_TankClean_SprayballCleanTime` (%MW3169) – używany tylko tutaj |
| SPRAYBALLS_CLEAN 300 | N zamknij; F, H, I, T otwórz. Gdy `T.outOK AND F.outOK AND H.outOK AND I.outOK AND N.inOK`: `CIP_ready:=TRUE`, `CIP_open_drain:=FALSE`, D zamknij. **Pulsowanie K:** K otwarte 400 ms (`TON_VentingValveCleaning`), K zamknięte przez `sprayballBreakDuration` (`TON_VentingValveCleaningDelay`). Regulacja poziomu przez D | `StageEnd` → 470; `NOT xStart` → END; `xAlarm` → ERROR | **brak timeoutu na potwierdzenie zaworów**; czas mycia wyznacza wyłącznie `StageEnd` | `wMB_TankClean_SprayballCleanIdleTime` (%MW3170) = przerwa K [s]; `wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10` (%MW3148), `wMB_SetPointMIN_CLEAN_.../10` (%MW3157) [L] |
| OPEN_INLET_DRAIN 470 | D otwórz, `CIP_open_drain:=FALSE`, 1 s | → 480 | **brak reakcji na stop/alarm** (1 s) | – |
| CLOSE_SPRAY_VALVES 480 | H, I, K, T zamknij | → 500 | – | – |
| PASS_500 500 | – | → 501 | – | – |
| CLOSE_SPRAY_VALVES_2 501 | H, I, K, T zamknij (powtórka) | → 505 | – | – |
| SET_PRESSURE 505 | `rSetPressure>0` → `tankPressure.drive.start()` (wydmuch resztek przez F, które nadal jest otwarte) | → **520** (pomija 510) | – | `wMB_EmptyingPointPressureMeasureBuffertank` (%MW3139, 0,01 bar) |
| WAIT_TANK_EMPTY 510 | czeka `xTankEmpty` | **MARTWY** (komentarz w kodzie: „skip emptying tank because next step is nozzle cleaning”) | – | – |
| WAIT_AFTER_EMPTYING 520 | `TON_EmptyingTank` = `timeAfterEmptying` | Q → 530; stop → END; alarm → ERROR | czas parametru | `wMB_TankClean_EmptyingTankTime` (%MW3128) [s] |
| STOP_PRESSURE 530 | `tankPressure.stop()+releasePressure()`, F zamknij, J1 zamknij, wszystkie dysze `close` | → END | – | – |
| OPEN_INLET_VALVE 540 / CLOSE_INLET_DRAIN 550 | A otwórz 1 s / D zamknij | **MARTWE** | – | – |
| END 1000 | `done:=T`, `running:=F`, `xStart:=F` | → 1010 | – | – |
| END_CLOSE_VALVES 1010 | zamknij A, H, I, F, T, J1, J2, K, N; ciśnienie stop + release; `CIP_supply:=F`, `CIP_return_pump_cmd:=F` | → 1020 | – | – |
| END_CLOSE_NOZZLES 1020 | dysze 1..iNr `close` | → 1030 | – | – |
| END_DONE 1030 | `running:=F`, `iActSprayballCycle:=0` | → IDLE | – | – |
| ERROR 5000 | `done:=T` (!), `running:=F`, `xStart:=F` | → 1010 | – | – |

### 1.4 Zakończenie normalne – stan końcowy
- Zamknięte: A, H, I, F, T, J1, J2, K, N, dysze. Ciśnienie: stop i odpowietrzenie. `CIP_supply`/`return_pump_cmd` = FALSE.
- **UWAGA: D (bypass/drenaż wlotu) zostaje OTWARTY** – otwarty w 470, a nigdzie w END/ERROR nie jest zamykany (zamyka go dopiero inna sekwencja albo wyjście z MANUAL).
- `CIP_ready` zostaje TRUE (FB go nie kasuje). Kasuje go dopiero worker END albo `worker_autoCleaning`.
- Sealing valve: worker 305 i END → zamknięty.

### 1.5 Stop / błąd / zanik safety
- **Stop operatora** (`wMBStop_Cleaning.2`) → worker END → `drive.stop()`. W krokach 5, 20, 110, 300, 520 FB reaguje → END → zamyka zawory (z wyjątkiem D). W 470/480/500/501/505 nie reaguje, ale kroki są krótkie (≤1 s) i przechodzą do 520, gdzie stop zadziała.
- **xAlarm** → ERROR → END_CLOSE_VALVES. ERROR ustawia `done:=TRUE`, więc worker w CLEAN_WAIT traktuje to jak **sukces**: → 120 → 300 → 301 i może ponownie wystartować mycie (`CLEAN_START`), jeśli CIP_running i jest czas pozostały. **Brak rozróżnienia OK/NOK.**
- **Zanik safety / e-stop** (`NOT emergencyDelayed`): worker → END → `stop()`, FB → END → fastStop wszystkich zaworów. W międzyczasie powietrze sterujące jest odcięte, a czujniki przy `xSafetyOff` są wymuszone na TRUE.
  - UWAGA: przy powrocie safety zawory z `state.out=TRUE` (jeśli FB nie zdążył zamknąć, np. FB w 470) otworzą się ponownie.
  - UWAGA: przy `xSafetyOff` warunek `F.outOK/N.inOK` w 300 jest spełniony fałszywie, więc `CIP_ready:=TRUE` może zostać wysłane do CIP przy realnie zamkniętych zaworach (H/I mają jednak prawdziwe czujniki).
- **Ryzyko rozlania:**
  - UWAGA: w 300 medium CIP wpływa przez T na H/I, a spływa przez F. Przy stopie T jest zamykany, ale `CIP_supply` jest kasowany dopiero w END_CLOSE_VALVES (ten sam cykl), a pompa CIP po stronie stacji nie dostaje sekwencji „stop podawania → opróżnij → zamknij”. Zbiornik zostaje z resztą medium, a F zamknięty (brak opróżnienia przy stopie).
  - UWAGA: przy stopie nie ma wydmuchu/opróżnienia. Następny start czeka tylko na ciśnienie < 10, nie na pusty zbiornik.
  - UWAGA: regulacja poziomu przez D działa tylko w krokach 200–300. Przy przepełnieniu w innym kroku nie ma reakcji, a HH sensor (`xMBErr_Tank_HHLevelSesnor`) działa tylko przez alarm.
  - UWAGA: start samodzielny nie wymaga dysz w pozycji mycia. N jest zamykany w 300, ale dysze nie są aktywnie zamykane przed startem (zamyka je dopiero 530/1020).

### 1.6 Zależność od drugiego fillera
- Brak w workerze i FB. Jedyna blokada dotyczy startu `xMB_AutoCleaning` w PackML (`start.act`: `NOT ETH_FL2ToFL1_ClnVentActive`). FL1 wystawia `ETH_FL1ToFL2_ClnVentActive := xMB_EmptyingTankAutoClean OR xMB_AutoVentingStart OR xMB_AutoCleaning OR xMB_OilFlush`, **bez** `xMB_PressureTankAutoClean` i `xMB_NozzlesAutoClean`. Samodzielne mycie zbiornika/dysz nie blokuje więc drugiego fillera i samo nie jest przez niego blokowane.

### 1.7 Problemy znalezione
1. **Kroki martwe:** 200, 205, 210, 220, 225, 230, 240, 245, 250, 270 (cała sekwencja naprzemienna H/I), 510, 540, 550. Przez to parametry `sprayballDuration` (`wMB_TankClean_SprayballCleanTime`) i `nrSprayballCycles` (`wMB_TankClean_SprayballCleanRepeat`) **nie mają wpływu**. `airReleaseValveDuration` nie jest nigdzie zasilany, a `iActSprayballCycle` nie jest używany.
2. Czas mycia zależy **wyłącznie** od `StageEnd = NOT CIP_TankCleaning_stage` (symulacja). Przy starcie z HMI, gdy symulacja jest w `stepStage=0` (flagi FALSE), w pierwszym cyklu kroku 300 `StageEnd=TRUE` → 470. **Mycie praktycznie nie trwa:** sekwencja to otwarcie zaworów na 1 cykl, D na 1 s, ciśnienie przez `timeAfterEmptying`, koniec. Worker w 301 dostaje `CIP_End` (TimeRemainingInCIP=0 → remaining<=1) i kończy.
3. Brak timeoutów: 5 (CIP ready), 20 (ciśnienie < 10), 300 (potwierdzenia zaworów), worker 100/110.
4. Worker 300/301 sprawdza `xMB_ConnectionTankAutoClean` zamiast `xMB_PressureTankAutoClean` (kopiuj-wklej). Stop operatora w tych krokach nie działa wprost, a gdy connection cleaning nie jest aktywne i `TimeRemaining>0`, worker kończy po pierwszym przebiegu.
5. ERROR zwraca `done=TRUE`, więc wywołujący nie odróżni błędu od sukcesu.
6. D nie jest zamykany w END/ERROR. Lista zamykania w 1010 zawiera duplikaty H/I, a pomija D.
7. `CIP_pump_speed`/`CIP_return_pump_speed` = 0 (parametry nigdy nie zasilane).
8. Próg `rPressureValue < 10` jest bez opisu jednostki (`rPressureValue = rPressureMeasureBuffertank_Bar/100`) – do weryfikacji.
9. `setTankLvlMin` w trybie latch bierze `nozzlesCleaning_setTankLvlMin` (OK funkcjonalnie, ale niespójne). W HMI-mode bierze `wMB_SetPointMIN_CLEAN`.
10. FL1/FL2: brak różnic funkcjonalnych.

---

## 2. NOZZLES CLEANING (mycie rozdzielacza i dysz)

### 2.1 Cel i wyzwalanie
- Cel: dysze opuszczone na kielichy myjące (sealing valve). Medium CIP podawane jest do zbiornika przez A, dalej przez N na rozdzielacz, a z rozdzielacza przez otwierane dysze (pojedynczo / po 8 / wszystkie) do kolektora i spustem J1/J2. Poziom w zbiorniku utrzymywany jest między MIN a MAX (`maintainTankLevel`). Na końcu następuje opróżnienie przez wszystkie dysze.
- HMI: `wMBRun_Cleaning.3` → `xMBRun_NozzlesAutoClean`, stop `wMBStop_Cleaning.3`. Status: B03 = `xMB_NozzlesAutoClean OR nozzlesCleaning.state.running`, krok `FL_nozzles_cleaning_step`.
- Warunek przyjęcia startu: `NOT xTank_Flag_RUN AND NOT xMB_AutoCleaning`. Nie sprawdza: PackML, drugiego fillera, poziomu, ciśnienia (pozycję dysz ustawia sam worker).
- Z `worker_autoCleaning`: `SELECT_STAGE` + `CIP_NozzlesCleaning_stage` → `NOZZLES_START`. Pozycjonowanie dysz robi wtedy `worker_autoCleaning` (NOZZLE_CLEAN_INIT/START/WAIT, CHECK_CLEANING_POS). Globalnie, gdy dysze opuszczą pozycję mycia (`NOT nozzleOnCleaningPos`), → STOP.
- Bit `xMB_NozzlesAutoClean` jest w `active` zaworów D, F, K, N, O, P, R, S, J1, J2, A, H, I, T (FB_ACTUATOR – ma znaczenie tylko dla start/stop, nie fastStart).

### 2.2 Worker `worker_nozzles_cleaning` (E_NozzlesWorkerStep)
| Krok | Co robi | Przejście | Timeout / alarm | Parametr |
|---|---|---|---|---|
| IDLE 0 | przy `xMB_NozzlesAutoClean`: `xStopTank:=TRUE`, `xMB_TankPressure_OFF:=FALSE` | → 10 | – | – |
| NOZZLE_CLEAN_INIT 10 | `nozzlePosCleaning.drive.init()` | → 20 | – | – |
| NOZZLE_CLEAN_START 20 | `nozzlePosCleaning.drive.start()` (ruch osi do pozycji mycia, sealing ON) | → 30 | – | `nozzlesPos_Clean` (config) |
| NOZZLE_CLEAN_WAIT 30 | – | `nozzlePosCleaning.state.done` → `sealingCleanValve.fastStart` → 100; `state.error` / stop / `NOT emergencyDelayed` / `globalAlarm` → END | brak własnego timeoutu (FB osi ma błędy osi) | – |
| CLEAN_START 100 | `nozzlesCleaning.drive.startClean()` | `running` → 110; stop/emerg/alarm → END | brak | – |
| CLEAN_WAIT 110 | – | `done` → 120; stop/emerg/alarm → END | brak | – |
| CLEAN_STOP 120 | `drive.stop()` | → 300 | – | – |
| CHECK_TIME_REMAINING 300 | jak w Tank (z błędem `xMB_ConnectionTankAutoClean`) | → 301 / END | – | – |
| CHECK_CIP_END 301 | jak w Tank | `CIP_End` → 305; czas>0 & running → 100; ... | – | – |
| SEALING_VALVE_CLOSE 305 | sealing fastStop | `inOK` → 310 | – | – |
| NOZZLE_CLEAN_BACK 310 | `nozzlePosCleaning.drive.back()` | → 320 | – | – |
| NOZZLE_CLEAN_BACK_WAIT 320 | – | `doneBack` → 330; `globalAlarm`/`initializationRunning`/`NOT initializationStatus` → `nozzlePosCleaning.stop()` → END | brak | – |
| PASS_330 330 | – | → END | – | – |
| END 1000 | jak w Tank: `CIP_ready/open_drain:=F`, `xMB_NozzlesAutoClean:=F`, sealing fastStop, regulator → PLC, `nozzlesCleaning.drive.stop()` | → IDLE | – | – |

- **UWAGA:** każde wyjście do END z kroków 30–301 (stop, e-stop, alarm) **nie cofa dysz z pozycji mycia** (`back()` jest wołany tylko w 310). Sealing valve jest zamykany w END, dysze zostają opuszczone na kielichach, bez uszczelnienia.

### 2.3 FB_CLEAN_NOZZLES (`workNozzlesCleaning`, E_NozzlesCleaningStep)
Stałe:
- `timWaitAfterEmptying = T#5s` (stałe; parametr `timeAfterEmptying` jest ignorowany),
- `xTankEmpty`: `volume <= 5` przez 1 s,
- `timNozzlesDelayClose`: 0,5 s (HMI-mode) lub 1 s (latch, `worker_cip_param`),
- pump speeds jak wyżej = 0.

`maintainTankLevel()` przy `lineConfig.maintainTankLevel_bypass_Cleaning = TRUE` (ustawione w config): `volume > setTankLvlMax` → D otwórz; `volume < setTankLvlMin+2` → D zamknij. Przy FALSE ten sam warunek steruje zaworem A (stop/start).

| Krok | Co robi | Przejście | Timeout / alarm | Parametr HMI |
|---|---|---|---|---|
| IDLE 0 | start: `done:=F`, `running:=T`, ciśnienie stop+release, `iActNozzleCleanCycle:=0`, `iActOpenNozzle:=1` | → 5 | – | – |
| WAIT_CIP_READY 5 | `CIP_open_drain:=TRUE` (Stage≠1) | jak w Tank → 10; stop → END; alarm → ERROR | brak | – |
| WAIT_PRESSURE_LOW 10 | – | `rPressureValue<10` → 20; stop/alarm → ERROR | **brak** | – |
| RESET_TIMERS 20 | reset 3 timerów | → 30 | – | – |
| SET_PRESSURE 30 | `rSetPressure>0` → `tankPressure.start()`, inaczej `releasePressure()` | → 40 | – | `wMB_EmptyingPointPressureMeasureBuffertank` (%MW3139) – **ciśnienie w zbiorniku przez całe mycie dysz** |
| CHECK_START 40 | – | → 100; stop/alarm → ERROR | – | – |
| PASS_100 100 | – | → 110 | – | – |
| OPEN_INLET_VALVE 110 | A otwórz; N otwórz, gdy `volume >= setTankLvlMin`; po `A.outOK` D zamknij. Gdy `A.outOK AND N.outOK`: `CIP_supply:=T`, `CIP_ready:=T`, a przy `CIP_running`: `CIP_return_pump_cmd:=T` → **230** (pomija 120–220) | `NOT xStart` → ERROR; `StageEnd` → `iActNozzleCleanCycle:=1` → **435**; `xAlarm` → ERROR; `NOT CIP_running` → ERROR | brak timeoutu na A/N | `wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank` |
| CIP_SUPPLY_OFF 120, OPEN_MANIFOLD_VALVES 200, MANIFOLD_TIMER_RESET 210, CLEAN_MANIFOLD 220 | mycie rozdzielacza: N, O, P, R, S otwarte przez `timManifoldCleaning` | **MARTWE** | – | `wMB_ManifoldCleaningTime` (%MW475) – **bez wpływu** |
| CLOSE_MANIFOLD_VALVES 230 | O, P, R, S zamknij; J1, J2 otwórz; maintainTankLevel | `O..S.inOK AND J1,J2.outOK` → 300; stop/alarm/`NOT CIP_running` → ERROR | brak | – |
| SELECT_NOZZLE_MODE 300 | reset timerów; maintainTankLevel | gdy `volume >= setTankLvlMin OR CIP_Stage=1`: `CleaningNozzlesGroup=1` → 410 (po 8), `=2` → 350 (wszystkie), inaczej → 310 (po 1). Inaczej: `StageEnd` → 435; `NOT CIP_running` / alarm → ERROR | **brak sprawdzenia `NOT xStart`**, brak timeoutu na poziom | `wMB_NozzleCleanGroup` (%MW485) |
| BY_ONE_OPEN 310 | dysza `iActOpenNozzle` open przez `timNozzlesOpen`; maintainTankLevel | Q → `iActOpenNozzle+1` → 320; stop/alarm/`NOT CIP_running` → ERROR | – | `wMB_NozzleCleanTime` (%MW486) [s] |
| BY_ONE_NEXT 320 | poprzednia dysza close, czeka `timNozzlesDelayClose` | `StageEnd` → 435; `iActOpenNozzle > iNr` → reset=1 → 430; inaczej → 300; stop/alarm → ERROR | – | – |
| ALL_OPEN 350 | dysze **1..32** open (stałe 32, nie `iNr`); `TON_NozzleCloseDelay` liczy, ale nie jest używany | `StageEnd` → close 1..32 → 435; `NOT CIP_running` / stop / alarm → ERROR. **Brak innego wyjścia**: dysze otwarte cały czas do końca etapu | – | – |
| BY_8_OPEN 410 | grupa `iActOpenNozzle` 1–4 według `aiNozzleGroup` (FIL-70; 1: 1, 5, 9, 13, 19, 23, 27, 31; 2: 2, 6, 10, 14, 20, 24, 28, 32; 3: 3, 7, 11, 15, 17, 21, 25, 29; 4: 4, 8, 12, 16, 18, 22, 26, 30) open, reszta close, przez `timNozzlesOpen` | Q → `iActOpenNozzle+1` → 415; stop/alarm → ERROR (brak sprawdzenia CIP_running) | – | `wMB_NozzleCleanTime` |
| BY_8_CLOSE_ALL 415 | wszystkie 1..32 close | → 420 | – | – |
| BY_8_CLOSE_DELAY 420 | `timNozzlesDelayClose` | `StageEnd` → 435; `iActOpenNozzle>4` → =1 → 430; `NOT CIP_running` → ERROR; inaczej → 300; stop/alarm → ERROR | – | – |
| NEXT_CLEAN_CYCLE 430 | `iActNozzleCleanCycle+1` | `StageEnd` → 435; inaczej → 300 (pętla bez końca do StageEnd) | – | `wMB_CntNozzleCycleClean` (%MW353) – **nie używany w FB** |
| STAGE_END_OPEN_INLET_DRAIN 435 | `CIP_open_drain:=F`, `CIP_blow_request:=TRUE`, D otwórz, `TON_NozzleOpen` 1 s | `CIP_BlowReady AND Q` → 440 | **brak timeoutu, brak reakcji na stop/alarm** | – |
| CLOSE_INLET_VALVE 440 | A zamknij, `CIP_supply:=F` | → 450 | – | – |
| EMPTY_OPEN_NOZZLES 450 | wszystkie dysze 1..iNr open (opróżnianie zbiornika przez dysze; N nadal otwarte, zbiornik pod ciśnieniem z kroku 30) | → 460 | – | – |
| WAIT_TANK_EMPTY 460 | – | `xTankEmpty` (≤5 przez 1 s) → 470; stop/alarm → ERROR | brak timeoutu | – |
| WAIT_AFTER_EMPTYING 470 | 5 s (stałe) | → END | brak reakcji na stop (krótki) | – |
| END 1000 | `done:=T`, `running:=F`, `xStart:=F` | → 1010 | – | – |
| END_CLOSE_VALVES 1010 | zamknij A, F, H, J1, J2, K, N, O, P, R, S; ciśnienie stop+release; `CIP_supply`, `return_pump_cmd` := F | → 1020 | – | – |
| END_CLOSE_NOZZLES 1020 | dysze 1..iNr close | → 1030 | – | – |
| END_DONE 1030 | – | → IDLE | – | – |
| ERROR 5000 | ta sama lista zaworów co 1010 + ciśnienie; `done:=T`, `running:=F` | → 1010 | – | – |

### 2.4 Zakończenie normalne – stan końcowy
- Zamknięte: A, F, H, J1, J2, K, N, O, P, R, S, dysze. Ciśnienie: stop i odpowietrzenie. `CIP_supply`/`return_pump` = FALSE.
- **UWAGA: D zostaje OTWARTY** (otwierany w 435 i ewentualnie w maintainTankLevel, nigdy nie zamykany w END/ERROR). T i I nie są obsługiwane (nie są w interfejsie).
- `CIP_blow_request` zostaje TRUE, `CIP_ready` zostaje TRUE (kasuje worker END).
- Worker: sealing OFF, dysze wracają do pozycji normalnej (310/320).

### 2.5 Stop / błąd / zanik safety
- **Krytyczne – UWAGA: zawieszenie w 435.** `CIP_BlowReady` nie jest nigdzie zapisywany (FL1 i FL2), a krok 435 nie ma timeoutu ani wyjścia stop/alarm. Każde dojście do `StageEnd` kończy się zawieszeniem FB w 435:
  - po zakończeniu etapu w autoCleaning,
  - przy starcie z HMI natychmiast w 110, bo poza etapem symulacji `StageEnd=TRUE`.
  - Stan zawieszenia:
    - A otwarte (otwarte w 110 w tym samym cyklu),
    - N otwarte, jeśli poziom ≥ MIN,
    - D otwarte,
    - zbiornik pod ciśnieniem (krok 30, jeśli `rSetPressure>0`),
    - `CIP_blow_request` = TRUE,
    - `state.running` = TRUE, `done` = FALSE.
  - Worker przy stopie przechodzi do END, ale FB zostaje w 435 (`stop()` zeruje tylko `xStart`). Kolejny start z HMI: worker w 100 widzi `running=TRUE` → 110 czeka `done` w nieskończoność. Wyjście tylko przez restart PLC / zmianę online / wymuszenie `CIP_Inputs.CIP_BlowReady`. Wymaga weryfikacji na obiekcie, czy sygnał nie był forsowany ręcznie.
- **Stop w 300 (SELECT_NOZZLE_MODE) przy poziomie < MIN:** krok nie sprawdza `xStart`. FB czeka na poziom, A i N są otwarte, maintainTankLevel działa dalej. Jeśli A jest otwarte, a podawanie CIP ustało, FB wisi do `StageEnd` (→ 435, j.w.).
- **xAlarm / `NOT CIP_running`** → ERROR → zamyka zawory (oprócz D) i dysze. `done=TRUE`, więc worker traktuje to jak sukces (jak w Tank).
- **Zanik safety:**
  - Worker → END (stop), FB przechodzi do ERROR tylko w krokach ze sprawdzeniem `xStart` (10, 40, 110, 230, 310, 320, 350, 410, 420, 460). W 300, 435, 470 nie.
  - `WORK_TANK_DRIVES` zamyka N przy utracie `fillerRDY`.
  - Oś dysz: FB_NOZZLE_POS_CLEAN `enable := emergencyDelayed` (ruch nie wystartuje), ale worker nie cofa dysz.
  - UWAGA: przy `xSafetyOff` czujniki O..S, J1/J2, A, N są wymuszone na TRUE, więc przejścia 110/230 mogą przejść fałszywie.
- **Ryzyko rozlania:**
  - UWAGA: przy stopie/ERROR dysze dostają `close` i zawory się zamykają, ale nie ma opróżnienia zbiornika ani rozdzielacza. Zbiornik zostaje pełny medium CIP (poziom MIN..MAX), rozdzielacz zalany. Dysze zostają opuszczone na kielichach, ale sealing valve jest zdjęty w worker END. Przy następnym ruchu dysz (lub init) możliwy wyciek z dysz/kolektora.
  - UWAGA: w ALL_OPEN 350 wszystkie 32 dysze są otwarte przez cały etap. Przy utracie uszczelnienia (sealing) lub dyszy poza kielichem (brak kontroli `TON_NozzleOut` dla samodzielnego mycia) → rozlanie. Kontrola pozycji (`nozzleOnCleaningPos`) jest tylko w autoCleaning.
  - UWAGA: EMPTY_OPEN_NOZZLES 450 opróżnia zbiornik przez dysze pod ciśnieniem (z kroku 30). Bez timeoutu w 460: przy zablokowanym odpływie z kolektora (J1/J2 zamknięte – nie są tu potwierdzane) → przelanie kolektora.
  - UWAGA: J1/J2 są otwierane dopiero w 230. W 110 przy otwartym A i N (dysze zamknięte) nie ma odpływu, więc poziom trzyma tylko D/maintainTankLevel (który w 110 nie działa).

### 2.6 Zależność od drugiego fillera
- Brak. Jak w 1.6: `ETH_FL1ToFL2_ClnVentActive` nie zawiera `xMB_NozzlesAutoClean`, a start z HMI nie sprawdza `ETH_FL2ToFL1_ClnVentActive`. W autoCleaning blokada jest tylko na starcie PackML.

### 2.7 Problemy znalezione
1. **Kroki martwe:** 120, 200, 210, 220, czyli całe mycie rozdzielacza (N+O+P+R+S). Przez to `wMB_ManifoldCleaningTime` jest bez wpływu.
2. **Krok bez wyjścia:** 435 (czeka `CIP_BlowReady`, który nie jest zasilany), bez timeoutu i bez stop/alarm.
3. Brak sprawdzenia `xStart` w 300, 435, 470. Brak timeoutów w 5, 10, 110, 230, 300 (poziom), 460.
4. `iCntNozzleCycleClean` (`wMB_CntNozzleCycleClean`) jest zasilany, ale nie używany. Cykle kręcą się do `StageEnd`, a `iActNozzleCleanCycle` służy tylko do liczenia.
5. `timeAfterEmptying` jest ignorowany (stałe 5 s).
6. ALL_OPEN / BY_8 używają stałych 1..32 zamiast `iNrNozzlesInMachine`. BY_8 nie sprawdza `CIP_running` w 410.
7. W 110 jest kolejność warunków: `StageEnd` przed `xAlarm`. Przy jednoczesnym StageEnd i alarmie FB idzie w 435 (zawieszenie) zamiast ERROR. W pozostałych krokach ostatnie przypisanie stop/alarm nadpisuje wcześniejsze przejście, co jest celowe, ale nieczytelne.
8. ERROR → `done=TRUE` (brak OK/NOK). D nie jest zamykany na końcu. `CIP_blow_request` nie jest kasowany.
9. Worker 300/301 sprawdza `xMB_ConnectionTankAutoClean` (kopiuj-wklej, jak w Tank).
10. Worker przy przerwaniu nie cofa dysz (`back()` tylko w ścieżce normalnej).
11. Samodzielny start nie aktywuje kontroli wysunięcia dysz (`xNozzleCheckActive`).
12. `xMBPar_NozzleCleaningBy8 := wMBPar_Options3.6` jest czytany, ale nieużywany. Tryb wybiera `wMB_NozzleCleanGroup`.
13. FL1/FL2: brak różnic w logice. Różni się tylko `nozzlesPos_Clean` (2850 vs 2700).

---

## 3. Wnioski dla przeprojektowania (krótko)
- Oba FB mają wspólny szkielet (IDLE → CIP ready → ciśnienie<10 → praca do `StageEnd` → opróżnij/wydmuch → END/ERROR → zamknij). Do nowej maszyny stanów warto wydzielić:
  - wspólne kroki „prepare / wait CIP / wait pressure / drain / safe-close”,
  - jedną tabelę „bezpiecznego stanu zaworów” – obecnie D, `CIP_ready`, `CIP_blow_request` są pomijane,
  - rozróżnienie DONE/ABORTED/ERROR,
  - timeout w każdym kroku oczekiwania,
  - obsługę `stop` w każdym kroku, z kontrolowanym zatrzymaniem: zamknij zasilanie (A/T, `CIP_supply`) → opróżnij zbiornik/rozdzielacz (F/J1/J2/dysze do kolektora przy założonym sealing) → zamknij → dopiero wtedy cofnij dysze.
- Sekwencja naprzemienna H/I/K (200–270) i mycie rozdzielacza (200–220) to gotowa, ale odłączona logika. Trzeba zdecydować, czy ją przywrócić (parametry HMI już istnieją).
- Sygnały CIP są obecnie w 100% symulowane wewnątrz PLC (`CIP_BlowReady`, `CIP_Stage` niezasilone). Przed master/slave FL1–FL2 trzeba ustalić, kto jest źródłem etapów (stacja CIP / MES / master filler).

# S3 – Nozzle Blowing (FB_BLOW_NOZZLES / worker_blowing) i Autocleaning (worker_autoCleaning) – stan obecny FL1

Źródło: projekt FL1 `fl1_unilever_CL200 ... Application.application.xml.v3^` (tylko odczyt). FL2: pliki `FB_BLOW_NOZZLES`, `TANK_AUTO_CLEAN/*`, `FB_AUTO_VENTING`, `WORK_TANK_DRIVES`, `FB_NOZZLE_POS_CLEAN` są identyczne logicznie (różnice tylko w białych znakach / komentarzu „Called from”). Jedyna różnica zachowania: interlock ETH (pkt 3.2) oraz FL2 dodatkowo woła `worker_ethip_params()` w `POU_Tank_Main`.

Oznaczenia: „safety” = `machine.state.emergencyDelayed` (= `xMB_PWR` = `machine.io.in.PowerOn` OR `config.safetySim`), „alarm” = `machine.state.globalAlarm`. FB_BLOW_NOZZLES dostaje `xAlarm := xMBErr_FAULT OR xTank_MBErr_FAULT`.

---

## 0. Wspólne elementy

### 0.1 Gdzie wołane, w jakim tasku

| Element | Wywołanie | Task |
|---|---|---|
| `POU_Tank_Main` | `POU_Main` (linia ~87) | **MAST**, 15 ms, prio 15 |
| `WORK_TANK_DRIVES` (instancje FB: `machine.tankEmptying/connectionCleaning/tankCleaning/nozzlesCleaning/nozzlesBlowing.drive(...)`, przepisywanie parametrów) | `POU_Tank_Main`, **przed** workerami | MAST |
| `worker_tank_valves`, `worker_tank_valves_AL_OP_RST` (A), `worker_tank_valves_sprayballs` (H, I, T) – instancje `FB_ACTUATOR` + mapowanie na `machine.io.out.*` | `POU_Tank_Main`, przed workerami | MAST |
| `worker_tank_emptying` → `worker_connection_cleaning` → `worker_nozzles_cleaning` → `worker_tank_cleaning` → `worker_blowing` → `worker_autoCleaning` → `worker_tank_oilFlush` → `worker_autoVenting` → `worker_tank_pressure` | `POU_Tank_Main`, w tej kolejności | MAST |
| `worker_nozzle_for_clean` (FB `machine.nozzlePosCleaning.drive` – ruch dysz do pozycji mycia, zawór `sealingCleanValve`, `machine.state.nozzleOnCleaningPos`) | `POU_Faster` | **Faster**, 4 ms, prio 1 (inny task niż sekwencje!) |
| `worker_MES_Sim` → `ProcessComSimulation_Signals` (symulator stacji CIP) | `POU_Medium`, tylko gdy `machine.lineConfig.MES = SIMULATION` | Task_Modbus, 100 ms, prio 27 |
| `WORK_ETH_CHG` (wysyłka `ETH_FL1ToFL2_ClnVentActive`) | task ETH_CHG | ETH_CHG, 30 ms, prio 26 |
| `worker_cip_param` (kopiuje HMI → `machine.param.cleaning_param`) | `worker_Filler_PML_station_ctrl.starting` krok 1000, tylko gdy `xMBParam_CleaningParamLatch` (= `wMBPar_Tank.4`) | MAST (PackML) |

Konsekwencje kolejności: FB-y czyszczące wykonują się w `WORK_TANK_DRIVES` przed workerami, więc `startBlowing()/stop()` z workera działa w FB w następnym cyklu. Bezpośrednie `fastStart/fastStop` z `worker_autoCleaning` nadpisują w tym samym cyklu to, co zrobił FB (worker jest wołany później), ale fizyczne wyjście `io.out` zmienia się dopiero w następnym cyklu (mapowanie w `worker_tank_valves` jest wcześniej).

**Uwaga parametry:** w trybie Cleaning PackML `starting` idzie od razu do kroku 2000 (cleaning/venting) – `worker_cip_param` (krok 1000) **nie jest wołany** przy starcie mycia. Przy `xMBParam_CleaningParamLatch = TRUE` FB-y biorą „zatrzaśnięte” `machine.param.cleaning_param` z ostatniego startu produkcji; przy `FALSE` – bezpośrednio słowa HMI `wMB_*` (na bieżąco, także w trakcie sekwencji).

### 0.2 Legenda zaworów (litera HMI → `machine.io.out` → funkcja)

Na podstawie `MACHINE/IO_OUT.struct` (komentarze = numer wyjścia), nazw instancji i komentarzy w enumach.

| Litera | Instancja `FB_ACTUATOR` | `machine.io.out.*` | Funkcja (wg nazw / użycia) |
|---|---|---|---|
| A | `machine.vA_MainInletValve` | `A_MainInletValve` (1705) | Główny zawór wlotowy produktu/CIP do zbiornika buforowego |
| D | `machine.vD_inletDrainValve` | `D_InletDrainValve` (1714) | Spust (drain) przyłącza wlotowego / bypass przed A. W FB-ach podpinany również pod parametry `vD_tankDirectInput`/`vE_inletDrainValve`. **Uwaga:** `io.out.D_TankDirectInput` (1706) i instancja `machine.vD_tankDirectInput` nie są nigdzie sterowane (martwe; `RefillPneumaticPump := D_TankDirectInput`). `worker_autoCleaning.ERROR` wywołuje `machine.vD_tankDirectInput.faststop()` – bez skutku. |
| F | `machine.vF_TankDrainValve` | `F_TankDrainValve` (1707) | Spust dna zbiornika (do drenu / powrotu CIP). Włącza też `DrainPneumaticPump`. |
| H | `machine.vH_sprayBollsValve` | `H_SprayballValve` (1708) | Kula myjąca zbiornika (główna) |
| I | `machine.vI_sprayBollsValve` | `I_SprayballValve` | Kula myjąca boczna (side sprayball) |
| J1, J2 | `machine.vJ1_/vJ2_collectorDrainValve` | `J1_CollectorDrainValve` (1709), `J2_CollectorDrainValve` | Spust kolektora pod dyszami (miski/kolektor w pozycji mycia) |
| K | `machine.vK_cleaningValve` | `K_cleaningValve` (1710) | Zawór mycia odpowietrzenia zbiornika (pulsowany w tank cleaning – `TON_VentingValveCleaning` 400 ms) |
| N | `machine.vN_ManifoldValve` | `N_ManifoldValve` | Zawór główny kolektora (manifold) dysz – zbiornik ↔ rozdzielacz dysz (interpretacja wg użycia: zamykany przy drenażu wlotu, otwierany razem z O/P/R/S) |
| O | `machine.vO_ManifoldValve` | `O_Manifold_1_8_DrainValve` | Spust sekcji kolektora dysz 1–8 |
| P | `machine.vP_ManifoldValve` | `P_Manifold_9_16_DrainValve` | Spust sekcji kolektora dysz 9–16 |
| R | `machine.vR_ManifoldValve` | `R_Manifold_17_24_DrainValve` | Spust sekcji kolektora dysz 17–24 |
| S | `machine.vS_ManifoldValve` | `S_Manifold_25_32_DrainValve` | Spust sekcji kolektora dysz 25–32 |
| T | `machine.vT_CIPValve` | `T_CIP_Valve` | Zawór CIP (doprowadzenie CIP do kul) |
| X, Y, Z | `machine.vX/vY/vZ_RinsingCollectorValve` | `X_RinsingValve`, `Y_RinsingValve`, `Z_RinsingValve` | Płukanie wodą kolektora/misek (używane tylko w venting i ręcznie; autoCleaning ich nie używa) |
| – | `machine.sealingCleanValve` | `NozzleSealingCleanValve` (736) | Uszczelnienie dysz do mycia – otwierane przez `FB_NOZZLE_POS_CLEAN` (krok 150) po dojeździe do pozycji mycia, zamykane przy powrocie (krok 200, +2 s) |
| – | `fillerMachine.nozzles[1..32].open/close` | `Nozzle[1..32]` | Zawory dozujące dysz |
| – | `machine.tankPressure.drive` (`start/stop/releasePressure`) | `AirpressureFeedingBuffertank`, `AdjValvePressureControlBuffertank` | Ciśnienie powietrza w zbiorniku (przedmuch) |

Wspólne: `FB_ACTUATOR.fastStart/fastStop` ustawia `state.out` niezależnie od wejścia `active`. Czujniki krańcowe zaworów: `inEndSensor/outEndSensor := czujnik OR xSafetyOff` (`xSafetyOff = NOT(fillerRDY AND airPressureOK AND mainAirValve_fl AND mainAirValve_tank)`) – **przy zaniku safety/powietrza oba czujniki = TRUE**, więc `outOK`/`inOK` są „fałszywie” spełnione i sekwencje czekające na feedback zaworu przechodzą dalej.

Ruch dysz do pozycji mycia: `FB_NOZZLE_POS_CLEAN` (`init/start/back/stop`): start = N1 do pozycji normalnej → P1 do pozycji mycia → N1 w dół do `config.nozzlesPos_Clean` → otwarcie `sealingCleanValve` → `state.done`. Back = zamknięcie `sealingCleanValve` + 2 s → N1 do góry → P1 do normalnej → `state.doneBack`. `machine.state.nozzleOnCleaningPos` = pozycja osi dysz w oknie ±20 od `NozzlesPos_Clean`.

### 0.3 Wspólny wzorzec stopu (stan obecny)

1. Każdy krok „wait” sprawdza w kolejności ELSIF: `done` → dalej; `NOT xMB_<flaga>` → STOP; `NOT emergencyDelayed` → ERROR; `globalAlarm` → ERROR (nie we wszystkich krokach – lista niżej).
2. Krok STOP/ERROR jest jednym cyklem „zamknij wszystko” (`fastStop` wszystkich zaworów, nozzles `close:=TRUE`, `drive.stop()` wszystkich FB-ów czyszczących, wyzerowanie flag `xMB_*`), potem STOP ma krótką sekwencję (5 s drenaż, zamknięcie, powrót dysz), ERROR – nie.
3. `drive.stop()` FB-a = tylko `xStart:=FALSE`; FB sam przechodzi do swojej sekwencji końcowej (blowing: ERROR → END_SET_BURKERT → … ~5 s). Ta sekwencja **działa równolegle** z krokami STOP mastera i oba piszą do tych samych zaworów (worker wygrywa w danym cyklu, bo jest wołany później; FB w kolejnym cyklu może nadpisać).
4. Brak timeoutów kroków (jedynie timeouty feedbacku zaworów w `FB_ACTUATOR`, gdy `param.ctrl = TRUE`). Brak rozróżnienia „zakończono OK” vs „przerwano” (FB_BLOW_NOZZLES ustawia `done` także w ERROR).
5. Brak „kontrolowanego stopu” w sensie PackML (dokończ krok / opróżnij / zatrzymaj) – stop = natychmiastowe zamknięcie i wyrzucenie z sekwencji, bez opróżnienia zbiornika.

---

## 1. Nozzle Blowing – `FB_BLOW_NOZZLES` + `worker_blowing`

Pliki: `FILLER_CLEANING/FB_BLOW_NOZZLES/*` (`FB_BLOW_NOZZLES.fb.st`, metody `startBlowing`, `stop`, `workNozzlesBlowing`, enum `E_NozzlesBlowingStep`, struct `BLOW_NOZZLES`, `_PARAM`, `_STATE`), `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_blowing.prg.st` (enum `E_BlowingWorkerStep`).

### 1.1 Cel i wyzwalanie

Cel: przedmuch powietrzem (ciśnienie w zbiorniku) – (1) cykliczne otwieranie spustu F (przedmuch dna/odpływu), (2) przedmuch kolektora N + kolejno O/P/R/S, (3) kolejne otwieranie każdej dyszy (przedmuch dysz do kolektora J1/J2), (4) opróżnienie zbiornika przez wszystkie dysze, (5) zrzut ciśnienia.

FB ma trzech „klientów” (wszyscy przez `machine.nozzlesBlowing.drive`):
- `worker_blowing` – samodzielny przedmuch z HMI (`wMBRun_Cleaning.4` / `wMBStop_Cleaning.4`, flaga `xMB_BlowingAutoClean`);
- `worker_autoCleaning` – kroki 510–530 (końcowa faza CIP/flush);
- `worker_tank_oilFlush` – (poza zakresem; z parametrami stałymi gdy `xMB_OilFlush`: 1 cykl, dysza 10 s, manifold 5 s, F 60 s otw./10 s zamk.).

Interfejs FB: `startBlowing()` → `xStartNozzlesBlowing:=TRUE`; `stop()` → `xStartNozzlesBlowing:=FALSE`. Wyjście `state.running/done/drain(=F.out)/distep`. Wejścia: `volumeMeasureBuffertank := rVolumeMeasureBuffertank_L`, `rSetPressure := wMB_BlowingPointPressureMeasureBuffertank/100` [bar], `iNrNozzlesInMachine := machine.config.iNozzleNumbers`, `CIP_input := CIP_Inputs`, `CIP_output := CIP_Outputs`.

W FB poza CASE (co cykl):
- `xTankEmpty` = `volume <= 5` [L] przez 1 s (`TON_CheckTankEmpty`).
- gdy `xStartNozzlesBlowing`: `CIP_pump_speed := param.CIPsupplyPumpSpeed`, `CIP_return_pump_speed := param.CIPreturnPumpSpeed` (**te parametry nigdy nie są przypisywane** w `WORK_TANK_DRIVES` → 0).

### 1.2 Parametry HMI (przez `WORK_TANK_DRIVES`, gdy `NOT xMBParam_CleaningParamLatch`)

| Param FB | Słowo HMI | Jednostka |
|---|---|---|
| `timeAfterEmptying` | `wMB_TankClean_EmptyingTankTime` (wspólne z innymi FB) | s |
| `iCntNozzleCycleBlow` | `wMB_BlowingReapeatCycle` | – |
| `timeNozzlesOpen` | `wMB_BlowingTimeOpenNozzle` | s |
| `timeManifoldBlow` | `wMB_CleaingManifoldBlow` | s |
| `timeTankBlowOpen` / `timeTankBlowClose` | `wMB_CleaingTankBlowOpen` / `wMB_CleaingTankBlowClose` | s |
| `iCntTankCycleBlow` | `wMB_CleaingTankBlowCycles` | – |
| `rSetPressure` | `wMB_BlowingPointPressureMeasureBuffertank` /100 | bar |

### 1.3 Warunki startu

- `worker_blowing`: zbocze `wMBRun_Cleaning.4` i `NOT xTank_Flag_RUN AND NOT xMB_AutoCleaning`. **Brak** blokad: venting, emptying, oilFlush, tryb PackML, druga maszyna (ETH), bazowanie osi (POU_Tank_Main czyści inne flagi przy braku bazowania osi Y/P, ale nie `xMB_BlowingAutoClean`).
- `FB_BLOW_NOZZLES` krok IDLE: tylko `xStartNozzlesBlowing`. Następnie wymaga od stacji CIP: `CIP_Route_ok AND CIP_BlowReady`.

### 1.4 Tabela kroków `worker_blowing` (`E_BlowingWorkerStep`)

| Krok | Co robi | Przejście | Timeout/alarm | Param |
|---|---|---|---|---|
| IDLE 0 | czeka | `xMB_BlowingAutoClean` → `xStopTank:=TRUE`, `xMB_TankPressure_OFF:=FALSE` → 10 | – | – |
| NOZZLE_CLEAN_INIT 10 | `nozzlePosCleaning.drive.init()` | → 20 | – | – |
| NOZZLE_CLEAN_START 20 | `nozzlePosCleaning.drive.start()` | → 30 | – | – |
| NOZZLE_CLEAN_WAIT 30 | czeka na pozycję mycia | `state.done` → 100; `state.error` / `NOT xMB_BlowingAutoClean` / `NOT emergencyDelayed` / `globalAlarm` → END 1000 | brak timeoutu | – |
| CLEAN_START 100 | `nozzlesBlowing.drive.startBlowing()` | `state.running` → 110; stop/safety/alarm → END | – | – |
| CLEAN_WAIT 110 | czeka | `nozzlesBlowing.state.done` → 120; stop/safety/alarm → END | brak | – |
| CLEAN_STOP 120 | `nozzlesBlowing.drive.stop()` | → 300 | – | – |
| SEALING_VALVE_CLOSE 300 | `sealingCleanValve.fastStop()` | `inOK` → 310 | brak (czujnik `inEndSensor := TRUE` – przechodzi od razu) | – |
| NOZZLE_CLEAN_BACK 310 | `nozzlePosCleaning.drive.back()` | → 320 | – | – |
| NOZZLE_CLEAN_BACK_WAIT 320 | czeka na powrót | `doneBack` → 330; `globalAlarm` / `initializationRunning` / `NOT initializationStatus` → `nozzlePosCleaning.stop()` → END | brak | – |
| PASS_330 | przejście | → END | – | – |
| END 1000 | `xMB_TankPressure_OFF:=FALSE`, `xMB_BlowingAutoClean:=FALSE`, `sealingCleanValve.fastStop()`, regulator ciśnienia na PLC z setpointem `iMin_AdjValvePressureControlBuffertank`, `nozzlePosCleaning.drive.stop()`, `nozzlesBlowing.drive.stop()` | → IDLE | – | – |

### 1.5 Tabela kroków `FB_BLOW_NOZZLES.workNozzlesBlowing` (`E_NozzlesBlowingStep`)

„stop” = `NOT xStartNozzlesBlowing`, „pauza” = `NOT CIP_input.CIP_BlowReady` → zapis `distep_prev_step` i skok do 2000.

| Krok | Co robi | Przejście (warunek → krok) | Timeout / alarm | Parametr |
|---|---|---|---|---|
| IDLE 0 | czeka | start → `done:=FALSE`, `running:=TRUE`, `tankPressure.drive.stop()`, `iActBlowCycle:=0`, `iActOpenNozzle:=1` → 5 | – | – |
| WAIT_CIP_BLOW_READY 5 | `CIP_open_drain:=FALSE`, `CIP_blow_request:=TRUE` | `CIP_Route_ok AND CIP_BlowReady` → 10; stop → 1000; `xAlarm` → 5000 | **brak timeoutu** | – |
| RESET_TIMERS 10 | reset `TON_EmptyingTank`, `TON_NozzleOpen` | → 20 | – | – |
| SET_PRESSURE 20 | `rSetPressure>0` ? `tankPressure.start()` : `releasePressure()` | → 30 | – | `wMB_BlowingPointPressure…` |
| WAIT_PRESSURE_OK 30 | czeka | `xPressureValueOk` → 100; pauza → 2000; stop → 5000; alarm → 5000 | brak | – |
| TANK_BLOW_OPEN_DRAIN 100 | `F.fastStart()` | `F.outOK` → 110; pauza; stop/alarm → **1000** (bez ERROR) | brak | – |
| TANK_BLOW_TIMER_RESET 110 | reset `TON_TankBlow` | → 120 | – | – |
| TANK_BLOW_OPEN 120 | F otwarty przez `timTankBlowOpen` | Q → 130; pauza; stop/alarm → 1000 | – | `timeTankBlowOpen` |
| TANK_BLOW_CLOSE_DRAIN 130 | `F.fastStop()` | `F.inOK` → 140; pauza; stop/alarm → 1000 | – | – |
| TANK_BLOW_CLOSED 140 | F zamknięty `timTankBlowClose` (odbudowa ciśnienia) | Q → 150; pauza; stop/alarm → 1000 | – | `timeTankBlowClose` |
| TANK_BLOW_NEXT_CYCLE 150 | `iActBlowCycle+1` | `>= iCntTankCycleBlow` → `iActBlowCycle:=1` → 160; inaczej → 100 | – | `iCntTankCycleBlow` (liczba cykli = max(1, n)) |
| MANIFOLD_WAIT_PRESSURE 160 | czeka na ciśnienie | ok → 200; pauza; stop/alarm → 5000 | brak | – |
| MANIFOLD_OPEN 200 | `N.fastStart()` + O (cykl 1) / P (2) / R (3) / S (4) | `N.outOK AND (O OR P OR R OR S).outOK` → 210; stop/alarm → 5000; pauza | – | – |
| MANIFOLD_TIMER_RESET 210 | reset `TON_ManifoldBlow` | → 220 | – | – |
| MANIFOLD_BLOW 220 | przedmuch `timManifoldBlow` | Q → 230; stop/alarm → 5000; pauza | – | `timeManifoldBlow` |
| MANIFOLD_CLOSE 230 | `fastStop` O, P, R, S (N zostaje otwarty) | wszystkie `inOK` → 240; stop/alarm → 5000; pauza | – | – |
| MANIFOLD_NEXT 240 | `iActBlowCycle+1` | `>4` → `:=1` → 250; inaczej → 200; stop/alarm/pauza | – | – |
| NOZZLES_WAIT_PRESSURE 250 | czeka na ciśnienie | ok → 300; stop/alarm → 5000; pauza | brak | – |
| NOZZLES_OPEN_COLLECTOR 300 | `J1, J2.fastStart()`, reset `TON_NozzleOpen` | J1, J2 `outOK` → 310; stop/alarm/pauza | – | – |
| NOZZLE_OPEN 310 | `nozzles[iActOpenNozzle].open:=TRUE` przez `timNozzlesOpen` | Q → `iActOpenNozzle+1` → 320; stop/alarm → 5000; pauza | – | `timeNozzlesOpen` |
| NOZZLE_NEXT 320 | `nozzles[i-1].close:=TRUE` (**`open` nie jest zerowane**) | `iActOpenNozzle > iNr` → `:=1` → 330; inaczej → 300; stop/alarm → 5000 (brak pauzy) | – | – |
| NOZZLE_NEXT_CYCLE 330 | `iActBlowCycle+1` | `>= iCntNozzleCycleBlow` → 340; inaczej → 300 | – | `iCntNozzleCycleBlow` (start od 1 → liczba cykli = max(1, n-1) – **off-by-one**) |
| CLOSE_INLET_VALVE 340 | `A.fastStop()` | → 350 | – | – |
| EMPTY_OPEN_NOZZLES 350 | wszystkie dysze `open` | → 360 | – | – |
| WAIT_TANK_EMPTY 360 | opróżnianie zbiornika przez dysze pod ciśnieniem | `xTankEmpty` (≤5 L przez 1 s) → 370; stop/alarm → 5000; pauza | **brak timeoutu** | – |
| WAIT_AFTER_EMPTYING 370 | dalszy przedmuch `timWaitAfterEmptying` | Q → 400; pauza (brak reakcji na stop/alarm) | – | `timeAfterEmptying` |
| RELEASE_PRESSURE 400 | `releasePressure()`, wszystkie dysze `close` | → 410; stop/alarm/pauza | – | – |
| RELEASE_WAIT 410 | zrzut ciśnienia 5 s | Q → 420; stop/alarm/pauza | 5 s stałe | – |
| PASS_420 | – | → 430 | – | – |
| FINAL_WAIT 430 | odczekanie 15 s | Q → 1000; stop/alarm → 5000; pauza | 15 s stałe | – |
| END_SET_BURKERT 1000 | `wMB_BurkertAllActPos := wMB_BurkertAllSetPoint`, `vBurkPos[i].setPosition()` | → 1100 | – | – |
| PASS_1100 | – | → 1200 | – | – |
| END_CLOSE_NOZZLES 1200 | dysze `close`; `fastStop` A, D, F, H, K, N, O, P, R, S; `tankPressure.stop()` + `releasePressure()` (J1/J2 zostają otwarte) | → 1210 | – | – |
| END_TIMER_RESET 1210 / END_WAIT 1220 | 5 s ociekania do kolektora | → 1230 | 5 s | – |
| END_CLOSE_VALVES 1230 | `J1, J2.fastStop()`, dysze `close` | → 1240 | – | – |
| END_DONE 1240 | `done:=TRUE`, `running:=FALSE`, `xStart:=FALSE`, `CIP_supply`, `CIP_return_pump_cmd`, `CIP_blow_request := FALSE` | → IDLE | – | – |
| PAUSE_RELEASE_PRESSURE 2000 | `releasePressure()` (zawory/dysze w stanie z chwili pauzy!) | → 2010 | – | – |
| PAUSE_WAIT_BLOW_READY 2010 | czeka na `CIP_BlowReady` | ok → 2020; stop/alarm → 5000 | brak | – |
| PAUSE_SET_PRESSURE 2020 | jak 20 | → 2030 | – | – |
| PAUSE_WAIT_PRESSURE 2030 | brak ciśnienia → `N.fastStop()`; jest → `N.fastStart()` i powrót do `distep_prev_step` | utrata BlowReady → 2000; stop/alarm → 5000 | brak | – |
| ERROR 5000 | `done:=TRUE` (!), `running:=FALSE`, `xStart:=FALSE` | → 1000 | – | – |

### 1.6 Zakończenie normalne

FB: 430 → 1000 → 1200 → (5 s) → 1230 → 1240 `done`. Worker: 110 → 120 → 300 (zamknij uszczelnienie) → 310/320 (dysze wracają) → END. Zbiornik pusty (≤5 L), ciśnienie zrzucone, wszystkie zawory zamknięte, pozycjonery Burkert ustawione na setpoint.

Czas orientacyjny: `iCntTankCycleBlow×(tOpen+tClose)` + `4×timeManifoldBlow` + `max(1,n-1)×32×timeNozzlesOpen` + opróżnianie + `timeAfterEmptying` + 5 + 15 + 5 s.

### 1.7 Zachowanie przy stopie / błędzie / zaniku safety

- Stop z HMI (`wMBStop_Cleaning.4`) / alarm / safety w krokach 30, 100, 110 workera → END workera: `nozzlesBlowing.stop()` i **`nozzlePosCleaning.drive.stop()` – bez powrotu dysz** (dysze zostają w pozycji mycia, `sealingCleanValve` zamknięty). FB przechodzi do 5000/1000 → sekwencja końcowa (zamknięcie dysz, zrzut ciśnienia, J1/J2 po 5 s).
- **UWAGA (rozlanie / ciecz w zbiorniku):** stop w krokach 100–360 kończy przedmuch bez opróżnienia – w zbiorniku/kolektorze zostaje ciecz (resztka CIP), zbiornik rozprężony. Przy kolejnym przejściu do produkcji/powrocie dysz ciecz może wyciec przez dysze, jeśli nie zostanie spuszczona.
- **UWAGA:** stop w 350–360 (wszystkie dysze otwarte, zbiornik pod ciśnieniem) → w tym samym cyklu FB idzie do 5000→1000→1200: dysze zamknięte i ciśnienie zrzucone dopiero ~3 cykle później (OK), ale zbiornik zostaje niepusty.
- **UWAGA:** stop w 370 (`WAIT_AFTER_EMPTYING`) – brak reakcji FB na stop/alarm, FB dokończy 370→400…→1240 (~20 s + `timeAfterEmptying`) mimo że worker jest już w IDLE.
- Zanik safety: FB nie ma wejścia safety. Worker wychodzi do END (stop FB). Dodatkowo `xSafetyOff` fałszuje feedback zaworów (`outOK`/`inOK` TRUE) – FB w krokach 100/130/200/230/300 „przejdzie” bez rzeczywistego ruchu zaworu, jeśli w tym cyklu nie jest już stopowany.
- Pauza `CIP_BlowReady=FALSE`: tylko zrzut ciśnienia; dysze/zawory pozostają w stanie z chwili pauzy (np. otwarta dysza w 310, otwarte F w 120). Bez ciśnienia ciecz wycieka grawitacyjnie przez otwarte elementy do kolektora/drenu – akceptowalne w pozycji mycia, ale **UWAGA** jeśli pozycja mycia zostanie utracona (worker_blowing nie nadzoruje `nozzleOnCleaningPos`).

### 1.8 Zależności od FL2

Brak jakiejkolwiek. `xMB_BlowingAutoClean` nie wchodzi do `ETH_FL1ToFL2_ClnVentActive`, nie jest sprawdzane `ETH_OtherFL_ClnVentActive`.

### 1.9 Problemy (blowing)

1. **`CIP_Inputs.CIP_BlowReady` nie jest nigdzie zapisywany** (ani w kodzie produkcyjnym, ani w symulatorze `ProcessComSimulation_Signals`, ani w Symbol Configuration). FB zawsze utknie w kroku 5 `WAIT_CIP_BLOW_READY` (bez timeoutu), chyba że ktoś forsuje zmienną online. To samo dla `CIP_Route_ok` poza symulacją.
2. ERROR ustawia `state.done := TRUE` → klient traktuje przerwanie/alarm jak poprawne zakończenie (autoCleaning przejdzie dalej do STOP, worker_blowing do normalnego powrotu dysz).
3. Niespójna reakcja na stop: część kroków → ERROR (done od razu), kroki 100–140 → END_SET_BURKERT (done dopiero na końcu); kroki 10, 20, 150, 330, 340, 350, 370, 420 bez kontroli stop/alarm.
4. Off-by-one w `iCntNozzleCycleBlow` (n=1 i n=2 dają 1 cykl).
5. `NOZZLE_NEXT` ustawia `close:=TRUE` bez `open:=FALSE` – stan dyszy zależy od priorytetu w obsłudze `ETH_NOZZLE`.
6. Powrót z pauzy (2030) zawsze otwiera N, także gdy pauza była w fazie F (100–140) – N zostaje otwarty do końca.
7. `CLOSE_INLET_VALVE` zamyka A, którego FB nie otwiera (zależność od stanu pozostawionego przez wcześniejszy etap, np. DRAIN_OPEN_ALL).
8. `CIPsupplyPumpSpeed/CIPreturnPumpSpeed` zawsze 0 (nieprzypisane).
9. Brak timeoutów (5, 30, 160, 250, 360, 2010, 2030).
10. `worker_blowing` – brak nadzoru `nozzleOnCleaningPos` w trakcie, brak blokad wzajemnych (venting/emptying/oilflush/FL2), stop nie wycofuje dysz.
11. `END_SET_BURKERT`: przypisanie `wMB_BurkertAllActPos := wMB_BurkertAllSetPoint` wewnątrz pętli FOR (nadmiarowe, kosmetyka).

---

## 2. Autocleaning – `worker_autoCleaning` (`E_AutoCleaningStep`)

Plik: `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` (~770 linii). Sekwencja nadrzędna: dysze do pozycji mycia → pętla wyboru etapu wg sygnałów stacji CIP/flush (connection / tank / nozzles / drain) → przedmuch (blowing) → STOP (drenaż 5 s, powrót dysz).

### 2.1 Cel i wyzwalanie

- Flaga `xMB_AutoCleaning`. Ustawiana:
  - bit HMI `wMBRun_Cleaning.5` → **bez żadnych blokad** (nie sprawdza venting/emptying/oilflush/FL2/trybu PackML);
  - `worker_Filler_packTagStCtrl.start` (HMI Start, `xStartHMI`) gdy PackML `idle` i tryb `cleaning` oraz `NOT xMB_EmptyingTankAutoClean AND NOT xMB_AutoVentingStart AND NOT xMB_OilFlush AND NOT ETH_FL2ToFL1_ClnVentActive` → potem `changeStateFullPackML(Start)` (Starting krok 2000 → Execute).
- Kasowana: `wMBStop_Cleaning.5` (dodatkowo **wymusza `distep := STOP`** w każdym stanie, także z IDLE); packTag `stop.act` (HMI Stop / przycisk / traplock / stop z PackTag); `controlStateFullVer` (PackML Aborted, zmiana trybu `fl1_workMode` → Abort); `POU_Tank_Main` gdy oś Y lub P nie zbazowana; `MAN_INIT`, `MAN_WORK_MFILL`; oraz w STOP/ERROR/FINISH_RESET samego workera.
- PackML: w Execute w trybie cleaning/venting, jeśli `NOT xMB_AutoCleaning AND NOT xMB_AutoVentingStart` → Stop PackML.
- Poza CASE (co cykl):
  - `machine.state.clearing := xMB_EmptyingTankAutoClean OR xMB_PressureTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoCleaning` (idzie do ETH do sąsiednich maszyn);
  - `machine.state.autocleaning_step` → HMI (`FL_cleaningstep`);
  - `xMB_DrainAutoClean := (step = 600)`;
  - **nadzór pozycji:** `xMB_AutoCleaning AND 50 < step < 2000 AND NOT nozzleOnCleaningPos` → `distep := STOP`;
  - `xMB_PressureNotOk` (dla HMI): `tankPressure.xStart AND NOT xPressureValueOk AND (AutoCleaning OR Venting OR EmptyingRun)`;
  - `CIP_Outputs.CIP_ready_next_stage := TRUE` w krokach 0, 60, 504, 505, 600, 605 (zerowane tylko przez FB-y etapów przy ich starcie; nigdy w STOP/ERROR).
- `POU_Tank_Main`: kontrola obecności dysz w gniazdach (`TON_NozzleOut[i]`, 500 ms, `xMBErr_NozzleXX_Extended`) aktywna przy `xMB_AutoCleaning OR xMB_AutoVentingStart OR xMB_EmptyingTankAutoClean`.

### 2.2 Komunikacja ze stacją CIP

| Kierunek | Sygnał | Użycie w autoCleaning |
|---|---|---|
| we | `FillerProcessCom.Command.RequestToCIP` + `TimeRemainingInCIP > 0` | SELECT_STAGE: tryb CIP |
| we | `FillerProcessCom.Command.RequestToFlush` + `TimeRemainingFlushing > 0` | SELECT_STAGE: tryb flush (identyczny wybór) |
| we | `CIP_BypassCleaning_stage`, `CIP_TankCleaning_stage`, `CIP_NozzlesCleaning_stage`, `CIP_Drain_Stage` (GVL `GV_CIP_Signals`) | wybór etapu (priorytet w tej kolejności); `StageEnd := NOT <flaga>` dla FB-ów etapów |
| we | `CIP_Inputs.CIP_End` | SELECT_STAGE → BLOWING (tylko gdy brak aktywnego żądania CIP/flush z czasem > 0) |
| we | `CurrentCIPStage` (`FillerProcess_CIP_STAGE`: 1 AIR_BLOW … 6 DRAIN, 7 END_PROCESS), `CurrentFlushStage`, `CIPProcessState`/`FlushingProcessState` (4, 9, 10 = running) | tylko w krokach martwych 500–505 |
| wy | `CIP_Outputs.CIP_ready` | TRUE w 50 i 600; FALSE w 0, 3000, 5000 |
| wy | `CIP_open_drain`, `CIP_blow_request`, `CIP_purge_request` | zerowane w 3000/5000 (TRUE ustawiają FB-y etapów / blowing / venting) |
| wy | `CIP_ready_next_stage` | j.w. |

**Kluczowe:** jedynym źródłem `CIP_Inputs.*`, flag `CIP_*_stage`, `CIP_DrainValveOpen` oraz mapowania `CIP_Outputs → FillerProcessCom.Status` (`FillerReadyForCIP`, `RequestToOpenDrainValve`, `RequestToPurgeToTote`, `RunPermissive`…) jest **symulator** `worker_MES_Sim.ProcessComSimulation_Signals` (Task_Modbus 100 ms), aktywny gdy `lineConfig.MES = SIMULATION` – a to jest **jedyna** konfiguracja (`worker_line_config.simulation_config`). `FillerProcessCom` jest wystawiony w Symbol Configuration (OPC UA), ale `CIP_Inputs`/`CIP_*_stage` nie. `GVL_OpcUACleaning` (`opcUA_CIP_Inputs` itd.) jest zadeklarowany i nieużywany. W rzeczywistej linii bez symulatora handshake nie istnieje.

Symulator (dla orientacji): po `CIP_ready` → stage 2: bypass 1 min → tank 1 min → nozzles 2 min → `TimeRemainingInCIP=0` 2 s → stage 6 DRAIN 1 min (`CIP_Drain_Stage`) → stage 7 (wszystkie flagi FALSE), czeka `nozzlesBlowing.done` → `CIPProcessState=1`, 15 s → od nowa. `CIP_End := remaining_time_stage<=1 OR CurrentCIPStage=6`. `CIP_Route_ok`, `CIP_running`, `CIP_Purge_ready` stale TRUE. `RequestToCIP` **nie** jest ustawiany przez symulator (musi przyjść z zewnątrz/OPC UA).

### 2.3 Warunki startu

`xMB_AutoCleaning = TRUE` (pkt 2.1). W IDLE brak dodatkowych warunków (pozycja/ciśnienie/poziom nie są sprawdzane), dopiero NOZZLE_CLEAN_WAIT wymaga safety/braku alarmu, a CHECK_CLEANING_POS pozycji mycia.

### 2.4 Tabela kroków

„stop” = `NOT xMB_AutoCleaning`, „safety” = `NOT emergencyDelayed`, „alarm” = `globalAlarm`. Nadzór globalny pozycji mycia dotyczy kroków 60–1999 (pkt 2.1).

| Krok | Co robi | Przejście (warunek → krok) | Timeout / alarm | Parametr HMI |
|---|---|---|---|---|
| IDLE 0 | `CIP_ready:=FALSE`, `CIP_open_drain:=FALSE`. Po starcie: kasuje flagi zbiornika (`xTank_Flag_RUN`, `xTANK_Send_MFILL_TankMinLevel`, `xMB_TankVolumeMin_EndCycleMode`, `xTank_MBStr_STOP`, `…MaxTime`, `xTank_Flag_MANUAL`), regulator ciśnienia na PLC, `A.fastStop()`, `xStopTank:=TRUE`, `tankPressure.stop()+releasePressure()`, `xCleaningProcedureDone:=FALSE` | `xMB_AutoCleaning` → 10 | – | – |
| NOZZLE_CLEAN_INIT 10 | `nozzlePosCleaning.drive.init()` | → 20 | – | – |
| NOZZLE_CLEAN_START 20 | `nozzlePosCleaning.drive.start()` | → 30 | – | – |
| NOZZLE_CLEAN_WAIT 30 | czeka na dojazd + otwarcie `sealingCleanValve` | `done` → 50; `error` → 5000; stop → 3000; safety → 5000; alarm → 5000 | brak timeoutu | `config.nozzlesPos_Clean` |
| CHECK_CLEANING_POS 50 | sprawdzenie pozycji | `nozzleOnCleaningPos` → `CIP_ready:=TRUE` → 60; inaczej → 3000 | – | – |
| SELECT_STAGE 60 | wybór etapu | CIP (`RequestToCIP AND TimeRemainingInCIP>0`) lub flush (`RequestToFlush AND TimeRemainingFlushing>0`): `Bypass_stage` → 200, `Tank_stage` → 300, `Nozzles_stage` → 400, `Drain_Stage` → 600 (żadna flaga → czeka); ELSIF `CIP_End` → 510. Następnie: stop → 3000; safety → 5000; alarm → 5000 | brak (czeka bez końca) | – |
| EMPTYING_PREPARE 100 / START 110 / WAIT 120 / STOP 130 | `tankEmptying.startEmptying()` … `stop()` → 200 | **martwe** – żadne przypisanie nie prowadzi do 100 (zweryfikowane grep, FL1 i FL2) | – | – |
| CONNECTION_PREPARE 200 | – | → 210 | – | – |
| CONNECTION_START 210 | `connectionCleaning.drive.startClean()` | `running` → 220; stop → 3000; safety/alarm → 5000 | – | `wMB_TankClean_*`, `wMB_SetPointMAX/MIN_CLEAN_…`, `wMB_TankDrainTime` |
| CONNECTION_WAIT 220 | czeka (FB kończy sam przy `StageEnd = NOT CIP_BypassCleaning_stage`) | `done` → 230; stop → 3000; safety → 5000 (**brak sprawdzenia alarmu**) | brak | – |
| CONNECTION_STOP 230 | `connectionCleaning.drive.stop()` | → 60 | – | – |
| TANK_PREPARE 300 / TANK_START 310 / TANK_WAIT 320 / TANK_STOP 330 | analogicznie z `tankCleaning` (`StageEnd = NOT CIP_TankCleaning_stage`) | 310: `running` → 320; 320: `done` → 330; stop → 3000; safety/alarm → 5000; 330 → 60 | brak | `wMB_TankClean_Sprayball*`, … |
| NOZZLES_PREPARE 400 / START 410 / WAIT 420 / STOP 430 | analogicznie z `nozzlesCleaning` (`StageEnd = NOT CIP_NozzlesCleaning_stage`) | j.w.; 430 → 60 | brak | `wMB_NozzleCleanTime`, `wMB_CntNozzleCycleClean`, `wMB_ManifoldCleaningTime`, `wMB_NozzleCleanGroup` |
| WAIT_TIME_END 500 | czekanie na koniec czasu CIP/flush | → 503 | **martwe** (brak przejścia do 500) | – |
| COMM_DELAY 503 | 1,2 s opóźnienia komunikacji | → 504 | martwe (tylko z 500) | – |
| CHECK_TIME_REMAINING 504 | czas >1 → 505; `CurrentFlushStage=5 OR CurrentCIPStage=END_PROCESS` → 510 | martwe (tylko z 503) | – | – |
| CHECK_PROCESS_STATE 505 | stan CIP/flush ≠ 4/9/10 → STOP; END_PROCESS/flush 5 → 510; DRAIN/flush 2,4 → `CIP_open_drain:=TRUE` → 600; inne → 60 | martwe (tylko z 504) – **jedyne miejsce, gdzie autoCleaning ustawia `CIP_open_drain:=TRUE`** | – | – |
| BLOWING_START 510 | `nozzlesBlowing.drive.startBlowing()` | `running` → 520; stop → 3000; safety/alarm → 5000 | – | parametry blowing (1.2) |
| BLOWING_WAIT 520 | czeka | `nozzlesBlowing.done` → 530; stop → 3000; safety/alarm → 5000 | brak (blokada na `CIP_BlowReady`, pkt 1.9.1) | – |
| BLOWING_STOP 530 | `nozzlesBlowing.drive.stop()` | → **3000 (normalny koniec przez STOP)**; nadpisywane: stop → 3000, safety/alarm → 5000 | – | – |
| DRAIN_OPEN_ALL 600 | `CIP_ready:=TRUE`; `fastStart` F, D, N, O, P, R, S, J1, J2, **A**, T, H, I; wszystkie dysze `open` | `NOT CIP_Drain_Stage` → 605; stop → 3000; safety/alarm → 5000 | brak | – |
| DRAIN_CLOSE_ALL 605 | `fastStop` F, N, O, P, R, S, J1, J2, A, T, H, I (**D zostaje otwarty**); dysze `close` | `NOT CIP_Drain_Stage` → 60; stop → 3000; safety/alarm → 5000 | – | – |
| FINISH_RESET 2000 | pełne „sprzątanie” + `xCleaningProcedureDone:=TRUE`, `xMB_In_DS_CipActive:=FALSE` | **martwe** (brak przejścia; komentarz w kodzie „ToDo clean up everything under”) | – | – |
| STOP 3000 | `tankPressure.stop()+releasePressure()`; `CIP_purge_request/ready/open_drain/blow_request := FALSE`; wszystkie flagi `xMB_*AutoClean`, `xMB_AutoCleaning`, `xMB_RefillingTank := FALSE`; `fastStop` A, D, F, H, I, J1, J2, N, K, T, O, P, R, S; `lastDraining:=FALSE`; `drive.stop()` emptying/connection/tank/nozzles/blowing; dysze `close` | → 3010 | – | – |
| STOP_TIMER_RESET 3010 | reset `TON_WaitForPressureOff` | → 3020 | – | – |
| STOP_WAIT_PRESSURE 3020 | `fastStart` F, J1, J2, N, O, P, R, S (drenaż zbiornika i kolektora) | po 5 s → 3030 | **5 s stałe**, bez sprawdzenia poziomu | – |
| STOP_SEALING_VALVE 3030 | `sealingCleanValve.fastStop()` | → 3040 | – | – |
| STOP_CLOSE_NOZZLES 3040 | dysze `close`, reset `TON_NozzleCloseDelay` | → 3050 | – | – |
| STOP_WAIT_NOZZLES 3050 | dysze `close` | 2 s (`TON_NozzleOpenDelay`) → 3060; safety → 5000 | 2 s | – |
| NOZZLE_CLEAN_BACK_INIT 3060 | dysze `close`; `fastStop` F, J1, J2, N, O, P, R, S; `nozzlePosCleaning.init()` | → 3070 | – | – |
| NOZZLE_CLEAN_BACK 3070 | `nozzlePosCleaning.drive.back()` | → 3080 | – | – |
| NOZZLE_CLEAN_BACK_WAIT 3080 | czeka na powrót dysz | `doneBack` → 3090; alarm / `initializationRunning` / `NOT initializationStatus` → `nozzlePosCleaning.stop()` → 5000 | brak | – |
| STOP_DONE 3090 | – | → 0 | – | – |
| ERROR 5000 | dysze 1..32 `close`; flagi `xMB_*` := FALSE; `fastStop` A, D (`vD_tankDirectInput` – martwy + `vD_inletDrainValve`), F, H, J1, K, `sealingCleanValve`, O, P, R, S, T; `CIP_ready/open_drain/blow_request := FALSE`; `drive.stop()` wszystkich FB etapów | → 0 | – | – |

Weryfikacja „no transition leads here”: potwierdzone dla 100 (i zależnych 110–130), 500 (i zależnych 503–505) oraz 2000 – w FL1 i FL2 nie ma żadnego `distep_AutoCleaning := …` prowadzącego do 100, 500 ani 2000, a jedyną zmienną zewnętrzną jest odczyt `autocleaning_step` w `MB_REFRESH_Tank`. Uwaga: dla 503/504/505 istnieją przypisania (z 500/503/504), ale łańcuch startuje z nieosiągalnego 500 – martwe w praktyce.

### 2.5 Łańcuchowanie etapów (stan faktyczny)

```
0 → 10 → 20 → 30 (dysze do mycia) → 50 (pozycja OK, CIP_ready) → 60 SELECT_STAGE
  60 ─Bypass_stage→ 200..230 (connection) ─→ 60
  60 ─Tank_stage──→ 300..330 (tank)       ─→ 60
  60 ─Nozzles_stage→ 400..430 (nozzles)   ─→ 60
  60 ─Drain_Stage─→ 600 (wszystko otwarte) ⇄ 605 (zamknij) ─→ 60
  60 ─CIP_End (i brak żądania z czasem>0)→ 510..530 (blowing) ─→ 3000 STOP → … → 3090 → 0
```
Kolejność etapów nie jest zdefiniowana w PLC – wynika wyłącznie z flag stacji CIP (priorytet Bypass > Tank > Nozzles > Drain). Każdy FB etapu sam kończy się, gdy jego flaga `CIP_*_stage` zgaśnie (`StageEnd`). Tank emptying (100–130) nie jest używany – opróżnianie realizują FB-y etapów i blowing. Nie ma osobnego etapu „Emptying” na początku (zbiornik po produkcji nie jest opróżniany przed CIP przez autoCleaning).

### 2.6 Zakończenie normalne

Jedyna normalna ścieżka końcowa: `CIP_End` w SELECT_STAGE → blowing → BLOWING_STOP → **STOP 3000** (ta sama sekwencja co przy przerwaniu). Skutek: `xMB_AutoCleaning:=FALSE` → PackML w Execute bez flagi → komenda Stop PackML. `xCleaningProcedureDone` nigdy nie staje się TRUE (FINISH_RESET martwy), `CIP_ready_next_stage` zostaje TRUE. Brak sygnału „mycie zakończone OK” dla stacji CIP/MES (poza symulatorem, który patrzy na `nozzlesBlowing.done`).

### 2.7 Zachowanie przy stopie / błędzie / zaniku safety – per krok

| Kroki | Stop (`xMB_AutoCleaning:=FALSE` / HMI stop) | Alarm / safety | Ryzyko |
|---|---|---|---|
| 0 | HMI stop `wMBStop_Cleaning.5` wymusza 3000 także z IDLE → otwarcie drenów 5 s + **ruch dysz „back”** mimo że maszyna nie myła | – | ruch osi bez potrzeby |
| 10–30 | → 3000 (dysze w trakcie ruchu – `nozzlePosCleaning` dostaje `init/back` w 3060) | → 5000: dysze zostają tam, gdzie były, `nozzlePosCleaning` nie zatrzymany przez worker (zatrzymuje się sam przez `enable:=emergencyDelayed`/`extError`) | brak cieczy – niskie |
| 50–60 | → 3000 | → 5000 | zbiornik może zawierać ciecz z poprzedniego etapu. **UWAGA:** 5000 nie zrzuca ciśnienia (`tankPressure` nie jest stopowany w ERROR) |
| 200–430 (etapy) | → 3000: zamknięcie wszystkiego, FB etapu dostaje `stop()` i równolegle wykonuje własną sekwencję końcową; 5 s drenażu F/J1/J2/N/O–S, zamknięcie, powrót dysz. **UWAGA:** 5 s nie wystarcza do opróżnienia zbiornika napełnionego do `setTankLvlMax` – reszta CIP zostaje w zbiorniku; dysze zamknięte przed odjazdem, więc bez rozlania przy ruchu, ale ciecz zostaje w układzie (ryzyko przy kolejnym otwarciu dysz poza pozycją mycia / start produkcji na resztce CIP). CIP_supply/`CIP_return_pump_cmd` nie są zerowane przez STOP (zależne od FB etapu). | → 5000: zamknięcie, **bez drenażu, bez zrzutu ciśnienia, bez powrotu dysz**; nie zamyka J2, N, I. Dysze zostają w pozycji mycia (bezpiecznie dla rozlania), ale zbiornik pełny i ewentualnie pod ciśnieniem do czasu, aż sekwencja końcowa FB etapu (po `stop()`) zrzuci ciśnienie. Na zaniku safety feedback zaworów fałszywy (xSafetyOff). | **UWAGA** – ciecz w zbiorniku; po ERROR operator musi ręcznie wycofać dysze i opróżnić zbiornik |
| 220 (connection) | – | alarm **nie** jest sprawdzany przez master (tylko w FB przez `xAlarm`) | – |
| 510–530 (blowing) | → 3000 (blowing: zbiornik może być w trakcie opróżniania przez dysze pod ciśnieniem – STOP zrzuca ciśnienie i zamyka dysze w tym samym cyklu) | → 5000 | jak wyżej; dodatkowo blowing FB ERROR ustawia `done` → jeśli FB sam przerwie (xAlarm), master uzna to za koniec i przejdzie do STOP |
| 600 (drain – wszystko otwarte, w tym A, T, H, I, D) | → 3000 | → 5000 (D i I nie zamykane w 5000 → **I i J2, N zostają otwarte**) | **UWAGA:** A otwarte przy drenażu – ciecz z linii zasilającej spływa przez zbiornik do drenów; jeśli stacja CIP nie zamknie zasilania, przepływ trwa aż do zamknięcia A |
| 605 | D pozostaje otwarty (nie zamykany w 605) aż do STOP/ERROR | – | – |
| 3000–3080 | ponowny HMI stop restartuje od 3000 | 3050: safety → 5000; 3080: alarm/init → 5000 (dysze w pół drogi, `nozzlePosCleaning.stop()`) | **UWAGA:** przerwany powrót – dysze nie w pozycji produkcyjnej i nie w pozycji mycia, nadzór pozycji już nie działa (krok ≥2000) |
| global | utrata `nozzleOnCleaningPos` w 60–1999 → 3000 | – | STOP otwiera F, J1, J2, N, O–S na 5 s przy dyszach poza pozycją mycia – dysze zamknięte, więc z dysz nie leci, ale kolektor/miski bez uszczelnienia |

### 2.8 Zależności od FL2

- Start przez PackTag/HMI Start blokowany przez `ETH_FL2ToFL1_ClnVentActive` – **FL2 nigdy go nie ustawia** → blokada martwa (pkt 3.2).
- `xMB_AutoCleaning` wchodzi do `ETH_FL1ToFL2_ClnVentActive` → w FL2 blokuje tylko start `worker_tank_emptying` (jedyne miejsce w FL2 używające `ETH_OtherFL_ClnVentActive`).
- Brak nadzoru w trakcie (interlock tylko przy starcie), brak koordynacji etapów/wspólnej stacji CIP między FL1 i FL2, brak master/slave. FL2 ma identyczną sekwencję i identyczny symulator CIP.

### 2.9 Problemy (autoCleaning)

1. Handshake z CIP istnieje tylko w symulatorze (`CIP_Inputs`, `CIP_*_stage`, mapowanie Status) – brak realnej warstwy komunikacji; `CIP_BlowReady` nie jest ustawiany nawet w symulacji → blowing (510/520) nie kończy się bez forsowania.
2. Normalny koniec = gałąź STOP; brak stanu „Complete”, brak `xCleaningProcedureDone`, brak informacji dla CIP o poprawnym zakończeniu.
3. Martwe kroki 100–130, 500–505, 2000 (ok. 30% kodu); jedyne ustawienie `CIP_open_drain:=TRUE` w masterze jest w martwym 505.
4. SELECT_STAGE: `CIP_End` sprawdzany tylko w ELSIF po żądaniach CIP/flush z czasem > 0 → przy aktywnym `RequestToCIP` z `TimeRemainingInCIP>0` i braku flag etapów sekwencja wisi; brak timeoutu na brak etapu.
5. STOP nie opróżnia zbiornika (5 s stały drenaż), nie czeka na poziom; ERROR nie zrzuca ciśnienia, nie drenuje, nie wycofuje dysz, nie zamyka J2/N/I; `vD_tankDirectInput` martwy.
6. `wMBStop_Cleaning.5` wymusza STOP z każdego kroku (także IDLE i w trakcie STOP) – zbędny ruch osi i restart sekwencji stopu.
7. Start z bitu HMI `wMBRun_Cleaning.5` bez blokad (venting/emptying/oilflush/FL2/tryb PackML) – możliwy równoległy venting (wspólne: `nozzlePosCleaning`, `sealingCleanValve`, J1/J2, O–S, F, `tankPressure`, `CIP_Outputs`).
8. Brak sprawdzenia alarmu w 220 i 120; brak timeoutów kroków oczekiwania (30, 60, 220, 320, 420, 520, 600, 3080).
9. DRAIN_OPEN_ALL otwiera A (zasilanie) i wszystkie dysze jednocześnie, bez kontroli ciśnienia/poziomu; DRAIN_CLOSE_ALL zostawia D otwarty.
10. Sekwencje końcowe FB-ów etapów (po `stop()`) i kroki STOP mastera sterują tymi samymi zaworami równolegle.
11. `worker_cip_param` nie jest wołany przy starcie w trybie Cleaning (krok 2000 PackML starting omija krok 1000).
12. `CIP_ready_next_stage` nie jest zerowany przy STOP/ERROR.

---

## 3. Powiązania: autoVenting i interlock FL1↔FL2

### 3.1 worker_autoVenting / FB_AUTO_VENTING – tylko interlocki

- `PRESSURE_TANK/TANK_AUTO_CLEAN/worker_autoVenting.prg.st` (flaga `xMB_AutoVentingStart`), FB `machine.fillerAutoVenting.drive` (`E_VentingStep`), wołany w `POU_Tank_Main` po `worker_autoCleaning`.
- Wspólne zasoby z myciem: `nozzlePosCleaning` (kroki 30–50, 210–220), `sealingCleanValve` (otwierany w 50, zamykany w 25/200), J1/J2, O/P/R/S, F, X/Y/Z, `tankPressure`, `CIP_Inputs/CIP_Outputs` (`CIP_purge_request`, `WAIT_CIP_PURGE_READY` 105), pozycjonery Burkert. Nadzór `nozzleOnCleaningPos` w krokach 100/110 → 1000.
- Blokady wzajemne (tylko przy starcie):
  - start venting (`MAN_WORK_MFILL`, bit `wMBRun_Manual.2`; packTag start w trybie venting): `NOT xMB_EmptyingTankAutoClean AND NOT xMB_AutoCleaning (AND NOT xMB_OilFlush – tylko packTag) AND NOT ETH_FL2ToFL1_ClnVentActive`;
  - start autoCleaning przez packTag: `NOT xMB_AutoVentingStart …`; **przez bit HMI `wMBRun_Cleaning.5` – brak blokady**;
  - `worker_blowing`: tylko `NOT xMB_AutoCleaning` (venting nie blokuje);
  - `worker_tank_emptying`: `NOT venting AND NOT autoCleaning AND NOT oilFlush AND NOT ETH_OtherFL_ClnVentActive`;
  - `worker_tank_oilFlush`: `NOT venting AND NOT autoCleaning AND NOT emptying AND NOT ETH_FL2ToFL1_ClnVentActive AND PackML idle`.
- Wpływ mycia na venting: STOP/ERROR autoCleaning zeruje `CIP_purge_request` i wszystkie zawory → przerwałby równoległy venting. `xMB_PressureNotOk` liczony w autoCleaning obejmuje venting. `xMB_LineControlPurgeNotReady` (WORK_TANK_DRIVES) – venting 105..700 i emptying.
- PackML: tryby Cleaning/Venting współdzielą logikę w `controlStateFullVer` (Execute bez obu flag → Stop) i w `starting` (krok 2000).

### 3.2 Interlock FL1↔FL2 `ClnVentActive`

| | FL1 | FL2 |
|---|---|---|
| Nadawanie (`WORK_ETH_CHG`, task ETH_CHG 30 ms) | `ETH_FL1ToFL2_ClnVentActive := xMB_EmptyingTankAutoClean OR xMB_AutoVentingStart OR xMB_AutoCleaning OR xMB_OilFlush` (GVL `GV_ETH_FL1_TO_FL2`) | **brak przypisania** `ETH_FL2ToFL1_ClnVentActive` (zadeklarowany w `GV_ETH_FL2_TO_FL1`) → zawsze FALSE |
| Odbiór (NVL) | `NVL_ETH_FL2_TO_FL1.ETH_FL2ToFL1_ClnVentActive` (zawsze FALSE z FL2) | `NVL_ETH_FL1_TO_FL2.ETH_FL1ToFL2_ClnVentActive` (działa) |
| Mapowanie `worker_Filler_mapping` | `ETH_OtherFL_ClnVentActive := ETH_FL2ToFL1_ClnVentActive` | `ETH_OtherFL_ClnVentActive := ETH_FL1ToFL2_ClnVentActive` |
| Gdzie blokuje | `worker_tank_emptying` (OtherFL), packTag start cleaning/venting, `MAN_WORK_MFILL` venting, `worker_tank_oilFlush` (bezpośrednio `ETH_FL2ToFL1_…`) → w praktyce **nigdy nie blokuje** (FL2 nie nadaje) | `worker_tank_emptying` (OtherFL) – **jedyna działająca blokada**; packTag start, `MAN_WORK_MFILL`, `worker_tank_oilFlush` sprawdzają `ETH_FL2ToFL1_ClnVentActive` = własne, nieustawiane wyjście FL2 → martwe (powinno być `ETH_OtherFL_ClnVentActive`) |

Wniosek: obecnie jedyna skuteczna blokada międzymaszynowa: FL1 w trakcie emptying/venting/autoCleaning/oilFlush blokuje start **tank emptying** w FL2. Nie obejmuje: `worker_blowing` i pojedynczych workerów (connection/tank/nozzles – flagi `xMB_ConnectionTankAutoClean`, `xMB_PressureTankAutoClean`, `xMB_NozzlesAutoClean`), blokady działa tylko przy starcie (nie przerywa trwającej sekwencji), brak blokady w przeciwnym kierunku.
