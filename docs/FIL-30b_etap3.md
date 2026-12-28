# FIL-30b etap 3: różnice FL1/FL2 w 40 plikach

Stan na 2026-12-23, main `aae28d8`. Porównano kod bez komentarzy: 122 miejsca w 40 plikach. Kod nie był zmieniany.

| Grupa | Pliki | Wynik |
|---|---|---|
| A. Do wyrównania od razu | 9 | plik wspólny, bez zmiany działania produkcji |
| B. Do decyzji, potem wspólne | 3 | plik wspólny, zmienia się działanie |
| C. Do wydzielenia części stacji | 24 | reszta pliku wspólna |
| D. Zostają osobne | 4 | bez zmian |

## Dlaczego nie same parametry `hasRotator`

Parametr nie wystarczy tam, gdzie kod FL1 używa osi, zmiennych lub bloków, których w FL2 nie ma (`Rotator1_Axis`, `rotatorMachine`, `machine.pseCentrFiller`). Taki plik nie skompiluje się w FL2, nawet jeśli warunek jest zawsze FALSE. Dlatego kod rotatora i PSE trafi do osobnych programów stacji, wywoływanych tylko w FL1. Dla sygnałów różniących się tylko nazwą wystarczy istniejący `worker_Filler_mapping`.

## Decyzje

Różnice, które zmieniają działanie. Żadnej nie sprawdzano na maszynie.

| # | Miejsce | FL1 | FL2 | Propozycja |
|---|---|---|---|---|
| 1 | `POU_Slow`, `MOTION_DIAG` | wywoływany | nie jest wywoływany, więc opis błędu osi Y i P w alarmie HMI jest pusty | wywołać w FL2 |
| 2 | `controlStateFullVer`, tryb fillera 3 (wyłączony) | PackML przechodzi w Manual | PackML zostaje w Production | wziąć FL1 |
| 3 | `worker_Filler_PML_station_ctrl`, Clearing | czeka do 10 s, aż PackML wejdzie w Clearing | nie czeka, może przerwać Clearing zbyt wcześnie | wziąć FL1 |
| 4 | `starting`, krok 1000 | kasuje statystykę wydajności przy każdym starcie | nie kasuje | wziąć FL1 |
| 5 | `MB_StartStop`, włączenie trybu transparentnego | nic | ustawia `firstCycle`, więc dozowanie zaczyna od pierwszego cyklu z decyzją operatora | wziąć FL2 do obu |
| 6 | `MOTIONS_PWR`, załączenie napędów Y i P | E-stop i gotowość fillera | dodatkowo `emergencyDelayed` (2 s po załączeniu zasilania) | wziąć FL2 do obu, sygnał jest liczony tak samo w obu projektach |

**Stan 2026-12-23:** punkty 1–6 przyjęte i wdrożone.

Uwaga do punktu 3: po przejściu sekwencji wpływ jest mniejszy, niż opisano w tabeli. Krok Clearing zaczyna się dopiero, gdy PackML jest już w Clearing, więc oczekiwanie kończy się zwykle po jednym cyklu.

Punkt 3 obejmuje też dwa warunki FL1: przejście tylko w trybie auto i niezgłaszanie przerwania, gdy PackML jest już w Stopped. Przed wdrożeniem trzeba przejść całą sekwencję Clearing.

Drobne, z propozycją FL1:
- kolejność kontroli przy starcie: najpierw traplock, potem blokada UNS (zmienia się tylko kolejność komunikatów);
- kasowanie żądania mycia i odpowietrzania przy zmianie trybu (w FL2 kasuje je dopiero stan Aborted, który i tak następuje);
- ponowne ustawienie `stoping` w kroku 500 zatrzymania (bez praktycznego efektu, `WORK_ALL` kasuje je w następnym cyklu).

Abort po zaniku `emergencyDelayed` jest w FL1 rozbity na dwa miejsca (`controlStateFullVer` i `abort`), w FL2 jest jedno. Wynik jest ten sam.

## A. Do wyrównania od razu (wdrożone 2026-12-23)

| Plik | Różnica | Co zrobić |
|---|---|---|
| `GV/GVL.gvl` | stałe `CENTR_*` i zmienne zerowania tylko w FL1 | dodać do FL2, tam nieużywane |
| `GV_MB_Param.gvl` | `%MW498`, `%MW499` tylko w FL1 | jak wyżej, adresy w FL2 są wolne |
| `GV_MB_State.gvl` | `%MW1283` tylko w FL1 | jak wyżej, adres w FL2 jest wolny |
| `ALARM_ENUM.enum` | numery alarmów rotatora i PSE tylko w FL1 | jak wyżej |
| `MB_SendAlarm/tcp_connect` | inny zakres pętli wysyłania | wziąć FL1, w FL2 dochodzą tylko puste pozycje |
| `worker_flowmeter/manual` | podział linii | wziąć FL1 |
| `worker_filler` | czas symulacji dozowania 3,0 / 4,01 s, nieużywany `R_TRIG_InputPaxSensor` | wziąć FL1, usunąć trigger w obu |
| `States/resetting` | `ETH_PDPToFl1_SafetyOff` / `ETH_PDPToFl2_SafetyOff` | użyć wspólnego `ETH_PDPToFl_SafetyOff` z mapowania |
| `worker_Filler_packTagStCtrl` | tylko deklaracje, liczniki testowe | jedna lista zmiennych, usunąć nieużywane |

## B. Do decyzji, potem wspólne (wdrożone 2026-12-23)

- `worker_Filler_PML_station_ctrl` (decyzja 3)
- `States/starting` (decyzja 4 i kolejność kontroli)
- `States/stopping`

## C. Do wydzielenia części stacji

| Pliki | Część stacji |
|---|---|
| `MOTIONS_INIT`, `MOTIONS_MAIN`, `MOTIONS_PWR`, `MOTION_DIAG`, `SR_Motion` | osie rotatora R1–R4, emulacja E3D |
| `POU_Main`, `POU_Medium`, `POU_Slow`, `worker_drives`, `worker_pump` | wywołania rotatora i PSE |
| `MB_SendAlarm`, `write_alarms_array` | alarmy rotatora i PSE, drugi HMI (PDP) |
| `MAN_AX_NOZZLES`, `States/clearing` | ruch PSE centrownika, kontrola kamery rotatora |
| `MB_StartStop` | przyciski globalne i rotatora (FL1) |
| `common/abort`, `reset`, `start`, `stop` | potwierdzenia komend dla FL1 (FL2) |
| `MB_REFRESH`, `worker_Filler_PackML_U2`, `controlStateFullVer` | dane drugiego fillera na HMI, rotator, numer trybu fillera |
| `worker_mc_filler`, `worker_actuators` | nazwy sygnałów ETH, wyjścia rynienki i centrownika |

**Partia 1, wdrożona 2026-12-23:** `POU_Main`, `POU_Medium`, `POU_Slow`, `worker_drives`, `worker_pump`. Kod stacji jest w akcjach programu `TASK/worker_station` (`stMachine`, `stPackML`, `stMedium`, `stSlow`, `stPump`). W FL2 akcje są puste.

**Partia 2, wdrożona 2026-12-23:** `MB_SendAlarm`, `write_alarms_array`, `MOTION_DIAG`. Akcje `stAxisDiag`, `stAlarmText`, `stAlarmSend`; wysyłka na panel PDP to osobny program FL1 `MB_SendAlarm_PDP`. Numery tekstów osi Y i P są w `worker_line_config`.

**Partia 3, wdrożona 2026-12-23:** `MOTIONS_INIT`, `MOTIONS_MAIN`, `MOTIONS_PWR`, `SR_Motion`. Akcje `stMotionData`, `stSercosCheck`, `stAxisPower`, `stAxisType`, `stAxisInit`, `stMotions` oraz sygnały `xSercosLost`, `xAxesPowered`, `xAxesError` (w FL2 stałe). Emulacja E3D usunięta z FL1.

**Partia 4, wdrożona 2026-12-23:** `MB_StartStop`, `common/abort`, `reset`, `start`, `stop`. Akcje `stHmiCmd` (FL1: przyciski globalne i rotatora), `stCmdIn` i `stCmdAck` (FL2: komenda Abort z FL1 i potwierdzenia). Osobno poprawiony indeks stacji w kroku 5000 `worker_Filler_packTagStCtrl` i `worker_Rotator_packTagStCtrl`.

**Partia 5, wdrożona 2026-12-23:** `MB_REFRESH`, `worker_Filler_PackML_U2`, `controlStateFullVer`. Akcje `stHmiData`, `stPackMLState`, `stInitLost`, numer trybu fillera `wFillerMode`. Abort po zaniku zasilania w obu fillerach jak w FL2.

Zauważone w `MB_REFRESH`, bez zmian (oba fillery): kasowanie okna czasu pracy pompy zeruje bit 10 zamiast 11 słowa `wMBStr_ClearAck` (decyzja 2026-12-23: bez poprawki); `xMBHoldUp_NoPackage` nigdy się nie włączy, bo jego timer nie jest wywoływany.

**Partia 6, wdrożona 2026-12-23, grupa C zakończona:** `MAN_AX_NOZZLES`, `States/clearing`, `worker_mc_filler`, `worker_actuators`. Akcje `stCentrHomeCmd`, `stCentrHome`, `stClearing`, `stActSens`, `stActOut`, `stComm`. Razem z nią poprawka w FL1: pozycja kamery rotatora była zaokrąglana do pełnych milimetrów, a Clearing porównywał ją z zadaną z dokładnością 0,1 mm i mógł zbędnie wysłać Abort do rotatora. Teraz Clearing używa `inWorkPosition` napędu (0,25 mm).

## D. Zostają osobne

- `simulation_config`: numery urządzeń i napędów stacji
- `SR_Motion/InOut`: wejścia i wyjścia
- `GVL_PackML.gvl`: liczba stacji (FL1 ma też rotator)
- `MACHINE_GENERAL.struct`: napędy PSE tylko w FL1

## Kolejność

1. Grupa A: jeden commit, po nim 9 plików schodzi z listy wyjątków.
2. Grupa B i zaakceptowane decyzje: osobny commit na każdą zmianę działania.
3. Grupa C: partiami według tabeli, po każdej kompilacja FL1 i FL2.

## Etap 4, wdrożony 2026-12-28

`worker_machine`, `worker_machine/config`, `MAN_INIT` i `E_ManInitStep` są wspólne.

- Akcje dla `worker_machine`: `stSafetyIn`, `stStacklight` (dawna metoda `worker_stacklight` w FL1), `stAirIn`, `stAirCheck`, `stFillerMode`.
- Akcje dla `MAN_INIT`: `stInitIn`, `stCentrWorkCheck`, `stCentrWorkStart`, `stCentrWork`, `stInitEnd`. FL1 rusza centrownikiem PSE bezpośrednio, FL2 wysyła polecenie do FL1.
- Usunięte nieosiągalne kroki `MAN_INIT`: zjazd centrownika PSE przed ruchem osi P (opcja `centerDownDuringHMove`), drugi dojazd osi P do pozycji dozowania, ustawianie Bürkertów (robi to Resetting). `P1_MOVE_WAIT` i `P1_AT_WAIT` mają w obu fillerach numery 620 i 630.
- FL2 jak FL1: polecenie zamknięcia dysz po inicjalizacji kasuje `worker_flowmeter`, alarm ciśnienia powietrza tylko przy otwartym zaworze głównym.
- Usunięte stare sterowanie lampami i odczyt E-stopów i drzwi z nieustawianych wejść (FL2).

Zostało po usuniętej opcji: polecenie `ETH_FL2ToFL1_CentrPSE_MoveHome` (FL2 już go nie wysyła, obsługa w FL1 bez zmian) i bit HMI `xMB_CenterPseMoveConfirm`, zawsze 0.
