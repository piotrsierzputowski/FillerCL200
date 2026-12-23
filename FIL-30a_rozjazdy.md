# FIL-30a: rozjazdy FL1/FL2 (etap 1)

Stan na 2026-12-16 (commit c67c514). **Wzorzec: FL1.** Porównanie: deklaracja + implementacja, bez GUID i pustych linii.

> Tabela szczegółów opisuje kod z 2026-12-16. Późniejsze zadania (FIL-54 do FIL-71) zamknęły część pozycji. Przed wdrożeniem każdą pozycję sprawdzić w aktualnym kodzie i w historii commitów.

| | Liczba |
|---|---|
| Wspólne pliki z różnicami | 96 (ok. 2550 linii) |
| Pliki tylko w FL1 | 185 (głównie rotator, PSE, trace) |
| Pliki tylko w FL2 | 51 (głównie trace, PackML pod inną nazwą, DataLog, Visu) |

Klasy:
- **zamierzona:** zostaje, oznaczona komentarzem `// FL1 only:` / `// FL2 only:`;
- **rozjazd:** ujednolicić (domyślnie wziąć FL1);
- **martwe:** usunąć;
- **kosmetyka:** wziąć FL1 bez wpływu na działanie.

Rozszerzona lista różnic zamierzonych (dopisać do FIL-30a): FL1 jest masterem wspólnych zasobów (status safety z PDP, zawór główny i zawory powietrza zbiorników, czujniki powietrza, globalny Start/Stop/Reset/Abort z HMI → FL2), rynienka, centrownik, PSE centrownika, rotator (z CANopen), tożsamość stacji (ETH/NVL, EtherNet/IP do MC, UA), mapowanie I/O Festo zależne od modułów.

## Najważniejsze sprawy do decyzji

Sprawdzone przeze mnie w kodzie (poprawiają raporty cząstkowe):
- `safetyStatus.estopComplete` w FL2 jest zasilane: cała struktura `machine.safetyStatus:= ETH_PDPToFl2_safetyStatus`. Przejście FL2 na enable napędów jak w FL1 (G1 #27) jest więc możliwe.
- FL2: `containerOK:= TRUE` na sztywno w `worker_filler`, `worker_container` nie jest wywoływany (potwierdzone). **Usunięte 2026-12-23 z obu projektów.**
- FL2 nie przypisuje nigdzie `ETH_FL2ToFL1_ClnVentActive` – blokada mycia/odpowietrzania w kierunku FL2→FL1 nie działa (potwierdzone; FL1 ma przypisanie w `WORK_ETH_CHG`). **Nieaktualne: blokada usunięta w FIL-56 (22a49ee), dreny są osobne.**
- FL1: `iwEthernetIP_IW9` czytane jednocześnie jako sygnały Rotator2 i jako `ProductOk[1..8]` (potwierdzone).
- `worker_ethip_params` (strojenie Burkertów): od 2026-12-23 taki sam w FL1 i FL2, każdy obsługuje tylko swoje zawory (D12).

| # | Temat | Ryzyko | Propozycja |
|---|---|---|---|
| D1 | PackML: Abort i Stop w FL2. Sprostowanie: FL2 robił już Abort po E-stopie w czasie pracy (`controlStateFullVer`), brakowało go tylko w stanie Stopped | safety | **zrobione 2026-12-23** (FL2): Abort też w Stopped, filtr traplock 200 ms, Stop kasuje opróżnianie zbiornika. Suspend dodany w FL2 jak w FL1; UnHold/UnSuspend nie nadpisują już Abort w Stopped (FL1, FL2); do testu na maszynie |
| D2 | Enable napędów P1/N1: FL1 status safety, FL2 `emergencyDelayed` (ten sam status z opóźnieniem załączenia 2 s) | safety/ruch | **zrobione 2026-12-23** (FL2): `emergencyDelayed` AND status safety; opóźnienie 2 s zostaje celowo |
| D3 | MAN_INIT FL2: PSE centrownika nie jechał do pozycji pracy, skróty P1 | ruch | **zrobione 2026-12-23** (FL2, do testu na maszynie): w produkcji FL2 na końcu init PSE jedzie do pozycji pracy przez FL1 (limit 130 s, alarm `xMBErr_PozCentr`), P1 zawsze dojeżdża do pozycji |
| D4 | MAN_INIT FL2: brak `TRAY_WAIT` i `CLEANING_OFF`, timeout N1 60 vs 120 s; `CLOSE_NOZZLES` tylko w FL2 | dozowanie | **zrobione 2026-12-23** (FL2, do testu na maszynie): kroki i czasy jak w FL1, `center.init()` przed otwarciem. `CLOSE_NOZZLES` dodane też w FL1 |
| D5 | Dozowanie FL2: kontrola dawki min/max, `centerOnlyCheck`, pojemnik | dozowanie | **zrobione 2026-12-23**: `checkMinMax` TRUE i limity /10 jak w FL1, `centerOnlyCheck` FALSE jak w FL1, obsługa pojemnika usunięta z FL1 i FL2 |
| D6 | Centrownik FL2: sprawdzanie zamknięcia wyłączone | ruch | **zrobione 2026-12-23** (FL1 = FL2, do testu na maszynie): zamknięcie sprawdzane przy `xMBPar_CheckCentrClose`, otwarcie zawsze, obie kontrole pominięte, gdy centrownikiem steruje drugi filler (w FL1 usuwa to możliwy fałszywy alarm); `center.init()` po błędzie usunięty z FL2 |
| D7 | Blokada mycia i odpowietrzania między fillerami (`ClnVentActive`) | – | **nieaktualne**: usunięta z obu projektów w FIL-56 (22a49ee), fillery mają osobne dreny i są rozdzielone hydraulicznie. Nie przywracać |
| D8 | Zawór K mycia | mycie | **zrobione w FIL-58** (0df312e): FL1 i FL2 sterują K przez `qwModule_12_QW0.5` |
| D9 | Zawór X kolektora płukania | mycie | **nieaktualne**: zawór usunięty w FIL-56 (22a49ee) |
| D10 | Mapowanie Festo dysz/zaworów przesunięte | I/O | nie ujednolicać; zostawić, potwierdzić ze schematem |
| D11 | `nozzlesPos_Clean` 2850 vs 2700 | ruch | **zrobione 2026-12-23**: 2700 w FL1 i FL2 (decyzja użytkownika), do weryfikacji po zmontowaniu maszyny |
| D12 | `worker_ethip_params` tylko w FL2 (pisał do zaworów obu fillerów) | dozowanie | **zrobione 2026-12-23** (FL1 = FL2, do testu na maszynie): każdy filler konfiguruje i stroi tylko swoje Bürkerty, IP z własnych `FL_CPX_1` / `FL_CPX_2`, start zablokowany podczas produkcji (`machine.state.active`); bit `ETH_FL1ToFL2_BurkertTuning` usunięty |
| D13 | Poprawki z FL2 do ewentualnego przeniesienia do FL1 | – | **zrobione 2026-12-23** (do testu na maszynie): `xResetFromAborted` w FL1 i FL2 (błąd resetu tylko przy odmowie albo nowym Abort); `clearingDone` zbędne (kasuje je `clearPMLStatus`); pętla alarmów bez zmian (R1..ATV_R3R4 idą w FL1 do HMI PDP). Przy okazji start mycia i odpowietrzania w FL2 jak w FL1. Otwarte: globalny Start/Stop/Reset z HMI (przez `ETH_FL1ToFL2_Cmd`) nie uruchamia FL2, działa tylko Abort |
| D14 | FL1 IW9: Rotator2 i `ProductOk[1..8]` na tym samym słowie (także IW10, IW11) | komunikacja | **zrobione 2026-12-23** (FL1 = FL2): odczyt `ProductOk` z MC był nieużywany, usunięty razem z `WORD_TO_ProductOK`; IW9–IW11 w FL1 należą do rotatora |
| D15 | Nazwy POU PackML (`worker_Filler_*` vs `worker_*`), trace, Visu, DataLog, E3D | – | **zrobione 2026-12-23** (FL2): nazwy jak w FL1; usunięte `worker_order`, `FillerToCapper`, `PackML_Mode_Type` i zmienne testowe dysz w `SR_Motion`. DataLog (tylko FL2, nieużywany) do usunięcia w Machine Expert. `worker_printf` z `FB_TCP_PRINTF` (wysyłka statystyk dozowania po TCP) usunięte z FL1 i FL2. Alarmy komunikacji (FL, PDP, MC) w FL2 zostają do skasowania jak w FL1. E3D, trace i Visu bez zmian |

## Kolejność ujednolicania (po zatwierdzeniu)

1. Martwe i kosmetyka (bez wpływu na działanie).
2. Inicjalizacja i tryby ręczne (G1).
3. Maszyna, safety, dozowanie (G2).
4. Modbus, ETH, PackML (G3).
5. Zbiornik, mycie, pliki tylko w jednym projekcie, biblioteki (G4).

Po każdej partii: kompilacja w ME i osobne commity FL1/FL2. Partie 2–4 wymagają smoke testu na FL2.

---

# Szczegóły

## G1 – GV/GVL_E3D, MANUAL, MOTIONS, SR_Motion, WORK, WORK_INIT

Konwencja: FL1 = wzorzec. "Martwe" = kod nieosiągalny/testowy/pusty. Uwagi o konfiguracji: w obu projektach `machine.config.centerDownDuringHMove := FALSE`, `machine.config.trayCheckEn := TRUE`; kroki `BURKERT_*` (3200–3230) i `RESET_ONLY_*` (50/60) są nieosiągalne (żadne przejście do nich nie prowadzi).

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 1 | GV/GVL_E3D.gvl | Tylko wcięcia/tabulatory w deklaracjach (xOut_Nozzle, CentringDevice, Tray, AirPressureSensor) | kosmetyka | wziąć FL1 | brak |
| 2 | MANUAL/CLR_MAN_GO_POS, MOTIONS/DRV_RESET, WORK_INIT/CLR_INIT, WORK_INIT/WORK_ERR | Nagłówek "Called from": FL1 wymienia MOTIONS_ROTATORx, worker_pse_*, worker_Filler_/Rotator_*; FL2 worker_PML_station_ctrl/worker_packTagStCtrl | kosmetyka | wygenerować nagłówki ponownie po ujednoliceniu nazw workerów (FL1 + oznaczenie POU FL1-only) | brak |
| 3 | MANUAL/MAN_AX_NOZZLES, MOTIONS/MOTIONS_DRIVES, MOTIONS_JOG, MOTIONS_MAIN_P1, MOTIONS_PWR (VAR), MOTIONS_INIT (końcowe separatory), WORK/WORK_ALL, WORK/WORK_TST_DOSING | Dodatkowe/brakujące linie `(* ### *)`, przeniesiony komentarz "Centring device drive", wcięcie VAR, podwójna spacja przed THEN | kosmetyka | wziąć FL1 | brak |
| 4 | MANUAL/MAN_AX_NOZZLES | Po "nozzle move to outside": FL1 kroki 40–60 zjazd PSE centrownika do home (`pseCentrFiller.moveHomePosition`, błąd → `xMBErr_PozCentr`, 5000); FL2 od razu 40 = koniec (PSE usunięty z FL2, FIL-49) | zamierzona (PSE fizycznie na FL1) | zostawić, oznaczyć `// FL1 only: PSE centring local`; rozważyć w FL2 odpowiednik przez `ETH_FL2ToFL1_CentrPSE_MoveHome` | brak (jeśli zostawione) |
| 5 | MANUAL/MAN_INIT (VAR) | FL1: `TON_WaitForCleanOff`, `inx : UINT`; FL2: `xTestMoveHome/xTestMoveWork`, `TON_WaitForCentrStart`, `inx : INT` | rozjazd/martwe | wziąć FL1; usunąć xTest*; `TON_WaitForCentrStart` tylko jeśli zostają kroki PSE z #20/#22 | brak |
| 6 | MANUAL/MAN_INIT (nagłówek) | FL2: `centerPseSafetyPos := ETH_FL1ToFL2_CenterPseSafetyPos`, kasowanie `ETH_FL2ToFL1_CentrPSE_MoveHome/MoveWork` gdy brak emergencyDelayed | zamierzona | zostawić w FL2, oznaczyć `// FL2 only: PSE via FL1` | brak |
| 7 | MANUAL/MAN_INIT (nagłówek) | FL2: blok testowy `xTestMoveHome/xTestMoveWork` → ręczne komendy PSE przez ETH + auto-kasowanie po osiągnięciu pozycji | martwe (test) | usunąć | brak (UWAGA: obecnie można z debuggera ruszyć PSE na FL1) |
| 8 | MANUAL/MAN_INIT (nagłówek) | Kasowanie popupu potwierdzenia PSE poza init: FL1 kasuje Confirm i Skip gdy `xMB_CenterPseMoveConfirm`; FL2 kasuje tylko Skip (bez warunku na popup) | rozjazd | wziąć FL1 | FL2: Confirm wciśnięty poza init też zostanie skasowany (HMI) |
| 9 | MANUAL/MAN_INIT, E_ManInitStep | FL1 krok 15 `TRAY_WAIT` (2 s po CLEAR); FL2 brak | rozjazd | wziąć FL1 | FL2: init dłuższy o 2 s |
| 10 | MANUAL/MAN_INIT, E_ManInitStep | FL1 kroki 40/50 `CLEANING_OFF_INIT/WAIT_CLEANING_OFF`: kasuje xMB_EmptyingTankAutoClean/AutoCleaning/AutoVentingStart i czeka (20 s) na stop mycia/odpowietrzania/opróżniania, inaczej ABORT; FL2 brak | rozjazd | wziąć FL1 | FL2: init najpierw zatrzyma mycie/odpowietrzanie/opróżnianie zbiornika (lub przerwie się po 20 s) |
| 11 | MANUAL/MAN_INIT, E_ManInitStep | FL2 kroki 50/60 `RESET_ONLY_START/WAIT` (reset bez bazowania) – nieosiągalne; FL1 brak | martwe | usunąć | brak |
| 12 | MANUAL/MAN_INIT | CHECK_TRAY / N1_MOVE_HOME_POS: FL2 dodatkowo `OR NOT machine.config.trayCheckEn` (FL1 ma bypass już w `TrayInSens`) | rozjazd (nadmiarowy) | wziąć FL1 (bypass w jednym miejscu – sprawdzić, że FL2 `TrayInSens`/`ETH_FL1ToFL2_TrayInOk` zawiera bypass) | brak (trayCheckEn = TRUE) |
| 13 | MANUAL/MAN_INIT | N1_HOME timeout `TON_WaitForHoming`: FL1 T#120S, FL2 T#60S | rozjazd | wziąć FL1 | FL2: dłuższy czas do alarmu bazowania N1 |
| 14 | MANUAL/MAN_INIT, E_ManInitStep 320 | FL1 `N1_AT_HOME_POS` → zawsze P1 safe; FL2 `CHECK_PRODUCTION_MODE_N1`: gdy `fl2_production` (i N1 bez bazowania) skok od razu do `CENTR_PSE_MOVE_WORK` → pomija cały P1 (bazowanie/pozycja napełniania), N1_HOME_POS_2, CHECK_TRAY_2 | rozjazd | wziąć FL1 | UWAGA (motion): FL2 w produkcji zacznie zawsze przechodzić sekwencję P1 → pozycja napełniania, jak FL1 |
| 15 | MANUAL/MAN_INIT | CENTR_PSE_CHECK (i analogicznie P1_MOVE_WAIT_INIT, CHECK_NOZZLE_FILLING_POS): FL2 sprawdza `config.centerDownDuringHMove` + `centerPseSafetyPos` i pokazuje popup potwierdzenia; FL1 zawsze dalej | rozjazd (martwy przy config FALSE) | wziąć FL1 (albo przenieść do obu, jeśli funkcja ma żyć – patrz Do decyzji) | brak (config = FALSE) |
| 16 | MANUAL/MAN_INIT, E_ManInitStep 620–650 | FL2 nowe kroki `CENTR_PSE_3_*` (popup + zjazd PSE home przed P1→wait); FL1 brak; FL2 przesunął `P1_MOVE_WAIT/P1_AT_WAIT` na 700/710 (FL1 620/630) | rozjazd | wziąć FL1 (numery kroków jak FL1) | brak (osiągalne tylko przy centerDownDuringHMove) |
| 17 | MANUAL/MAN_INIT | P1_MOVE_WAIT_INIT: FL2 gdy `nozzleH_CleaningPos` pomija ruch P1 do wait; CHECK_NOZZLE_FILLING_POS: FL2 gdy już `nozzleH_FillingPos` pomija ruch P1; FL1 zawsze jedzie (obie gałęzie → P1_MOVE_FILLING) | rozjazd | wziąć FL1 | UWAGA (motion): FL2 zawsze wykona ruch P1 do pozycji wait/filling, także gdy już tam jest |
| 18 | MANUAL/MAN_INIT | CENTR_PSE_MOVE_HOME/WAIT_HOME, CENTR_PSE_2_*: FL1 lokalnie `machine.pseCentrFiller.*` (tolerancja <10 mm, błąd → `xMBErr_PozCentr`); FL2 przez `ETH_FL2ToFL1_CentrPSE_MoveHome/Stop` i `ETH_FL1ToFL2_CenterPSE*` (tolerancja ≤1) | zamierzona | zostawić, oznaczyć `// FL1 only` / `// FL2 only`; ujednolicić strukturę i tolerancję (Do decyzji) | brak |
| 19 | MANUAL/MAN_INIT | CHECK_PRODUCTION_MODE: `fl1_production` vs `fl2_production`; P1_MOVE_FILLING_INIT: `ETH_FL2ToFL1_NozzleH_FillingPos` vs `ETH_FL1ToFL2_NozzleH_FillingPos` (blokada, gdy druga głowica w pozycji napełniania) | zamierzona | zostawić, oznaczyć | brak |
| 20 | MANUAL/MAN_INIT, E_ManInitStep 1700–1730 | FL1 `PASS_1700` + nieosiągalne `P1_MOVE_FILLING_2*` (z `ETH_FL2ToFL1_PushRuning/PushActPos`); FL2 `CENTR_PSE_TIMER_RESET` (1620) + kroki `CENTR_PSE_MOVE_WORK/WAIT_WORK/WORK_DONE` przez ETH (timeout 3 s) | rozjazd + martwe | wziąć FL1 (P1_MOVE_FILLING_2* usunąć w obu jako martwe); kroki PSE→work w FL2 przenieść na pozycje FL1 (#22) | brak |
| 21 | MANUAL/MAN_INIT | TRAY_OUT_CENTR_OPEN: FL1 `machine.center.init()` przed `fastStop`; FL2 bez init | rozjazd | wziąć FL1 | FL2: zerowanie stanu FB centrownika przed otwarciem (bez ruchu) |
| 22 | MANUAL/MAN_INIT, E_ManInitStep 1820–2020 | FL1 `CHECK_PRODUCTION_MODE_2` + `CENTR_PSE_CHECK_WORK_POS/MOVE_WORK/WAIT_WORK`: w produkcji na końcu init PSE jedzie do pozycji pracy (jeśli >15 mm); FL2 `PASS_1820/PASS_2000` – w normalnej ścieżce PSE nie jedzie do pracy | rozjazd | wziąć FL1 (w FL2 ruch przez `ETH_FL2ToFL1_CentrPSE_MoveWork`) | UWAGA (motion): FL2 w produkcji po init zleci FL1 zjazd PSE centrownika do pozycji pracy |
| 23 | MANUAL/MAN_INIT, E_ManInitStep 2500 | FL1 `PASS_2500`; FL2 `CLOSE_NOZZLES`: wszystkie `fillerMachine.nozzles[].close := TRUE`, a w INIT_DONE kasuje open/close | rozjazd | wziąć FL1 (Do decyzji) | UWAGA (dozowanie): FL2 przestanie zamykać dysze na końcu init |
| 24 | MANUAL/MAN_INIT, E_ManInitStep 3200–3230 | Kroki Burkert (nieosiągalne w obu): FL1 w myciu `openValve`/1000, warunek posOk ×32, brak BURKERT_DONE; FL2 `xAllBurkertPosOk`, ABORT przy `NOT fillerRDY OR ETH_PDPToFl2_SafetyOff`, krok BURKERT_DONE, zakomentowany warunek ×32 | martwe | usunąć w obu (albo wziąć FL1) | brak |
| 25 | MANUAL/MAN_INIT | INIT_DONE / ABORT: FL1 kasuje `xMB_CenterPseMoveConfirm`; FL2 kasuje `ETH_FL2ToFL1_CentrPSE_MoveWork/MoveHome/Stop` (+ nozzles open/close – #23) | rozjazd + zamierzona | wziąć FL1 + zostawić kasowanie ETH w FL2 (`// FL2 only`) | FL2: popup PSE zawsze zgaszony po init/abort |
| 26 | MOTIONS/MOTIONS_INIT, MOTIONS_MAIN, MOTIONS_PWR (R1–R4), MOTION_DIAG (R1–R4) | FL1: rotatory R1–R4 (modulo 3600, PwrON, ErrorStop, Sercos diag, `MOTIONS_ROTATOR*`, kody błędów); FL2 brak | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 27 | MOTIONS/MOTIONS_PWR | Enable zasilania osi P1/N1: FL1 `safetyStatus.estopComplete AND safetyStatus.fillerRDY`; FL2 `machine.state.emergencyDelayed` (= xMB_PWR OR safetySim) | rozjazd | wziąć FL1 (sprawdzić, że FL2 ma zasilane `estopComplete/fillerRDY` z ETH_PDPToFl2_*) | UWAGA (safety/motion): FL2 załączy napędy dopiero przy pełnym statusie safety, a nie przy xMB_PWR/safetySim |
| 28 | MOTIONS/MOTION_DIAG | FL2 brak nagłówka POU (Purpose/Called from) | kosmetyka | wziąć FL1 (bez wzmianki o R1–R4 w FL2) | brak |
| 29 | SR_Motion | Deklaracja: FL1 `TON_NozzleClo` rozbite na dwie linie (nazwa uszkodzona), FL2 `TON_NozzleClose` | kosmetyka | wziąć FL2 do obu (poprawka nazwy; zmienna nieużywana – ew. usunąć) | brak |
| 30 | SR_Motion | FL2 zmienne testowe `xTest1/2/5`, `xCTest1/2/5` + kod otwierający/zamykający dysze 1,2,5; FL2 `a := Ethernet_2_Status.Status` | martwe (test) | usunąć | brak (UWAGA: obecnie z debuggera można otworzyć dyszę na FL2) |
| 31 | SR_Motion | FL1 mapowanie prądów/momentów rotatorów `iuiDRV_R*`, `iTorqueRotoator*` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 32 | SR_Motion | FL1 `IF GVL_E3D.EmulationEnabled THEN E3D_InOut() ELSE InOut()`; FL2 tylko `InOut()` (brak akcji E3D_InOut, GVL_E3D jest) | rozjazd | wziąć FL1 (dodać E3D_InOut do FL2) | brak (EmulationEnabled = FALSE) |
| 33 | SR_Motion | FL2 wywołuje pustą akcję `FillerToCapper()` | martwe | usunąć (akcję też) | brak |
| 34 | SR_Motion/InOut | FL1 wejścia moduł 5 IW0.6–14: potwierdzenia zaworów main/tank1/tank2, czujniki ciśnienia main/tank FL1/FL2; moduł 11 IW0.0/0.1 `NozzleBreakFL1/FL2AirPressure`; FL2 brak | zamierzona (FL1 master powietrza) | zostawić, oznaczyć `// FL1 only: air valves/sensors` | brak |
| 35 | SR_Motion/InOut | Lampy kolumny QW0.8–15: FL1 `machine.stacklight.lightZone1/2.*` (FB_Stacklight); FL2 `machine.io.out.FL1_Lamp*/FL2_Lamp*` (= LampGreen… z worker_machine) | rozjazd | wziąć FL1 (wymaga też wywołania `worker_stacklight` w FL2 – inna grupa) | FL2: logika kolumny świetlnej jak na FL1 (strefy) |
| 36 | SR_Motion/InOut | `qwModule_12_QW0.5`: FL1 `FALSE`; FL2 `machine.io.out.K_cleaningValve` (w FL1 `io.out.K_cleaningValve` nie jest nigdzie wystawiany fizycznie) | rozjazd | Do decyzji – prawdopodobnie wziąć FL2 do obu (poprawka) | UWAGA (mycie): wg FL1 zawór K (Y1710) na FL1 nie jest sterowany; po przejęciu FL1 zacznie nim sterować |
| 37 | SR_Motion/InOut | Komentarze sekcji `(* TM3DI16G_1 *)`, `(* TM3DI16 *)`, separatory | kosmetyka | wziąć FL1 | brak |

### Do decyzji

- **#14 / #22 (MAN_INIT, produkcja FL2):** FL2 w trybie `fl2_production` (bez bazowania N1) pomija sekwencję P1 i od razu zleca PSE do pozycji pracy, a w zwykłej ścieżce nigdy nie zleca PSE→work. Wersja FL1 wygląda na kompletną, ale skrót w FL2 mógł być celowy (np. P1 FL2 nie jedzie do napełniania, bo FL2 produkuje przez inną głowicę?). Potwierdzić przy maszynie przed ujednoliceniem – ruch osi.
- **#15 / #16 (centerDownDuringHMove):** FL2 ma rozbudowaną obsługę popupu „opuść centrownik PSE przed ruchem poziomym” (3 miejsca), FL1 tylko szczątki. Przy config = FALSE to martwy kod. Decyzja: usunąć w obu albo dorobić w FL1, jeśli funkcja ma być włączana.
- **#17 (pomijanie ruchu P1):** skrót FL2 (bez ruchu, gdy już w pozycji) jest rozsądny; FL1 ma `IF nozzleH_FillingPos` z identycznymi gałęziami – wygląda jak celowo wyłączony skrót. Zostać przy FL1, chyba że ktoś pamięta powód.
- **#23 (CLOSE_NOZZLES):** zamykanie wszystkich dysz na końcu init w FL2 może być poprawką (stan dysz po init). Zależy od tego, czy `nozzles[].close` jest gdzieś później kasowany w FL1 – sprawdzić przed decyzją.
- **#27 (enable napędów):** FL1 używa statusu safety, FL2 `xMB_PWR`. Wersja FL1 jest bezpieczniejsza, ale `safetyStatus.estopComplete` w FL2 jest zasilane z PDP (cała struktura `ETH_PDPToFl2_safetyStatus`) – sprawdzone.
- **#36 (zawór K_cleaningValve):** w FL1 wyjście jest na sztywno FALSE, więc zawór K na FL1 nie działa w myciu – albo FL1 ma inny okablowany zawór, albo to błąd FL1. Sprawdzić schemat (Y1710) dla FL1.
- **#4 / #18 (PSE w FL2):** FL2 przy „nozzle move to outside” nie zleca zjazdu PSE do home, a tolerancje pozycji PSE różnią się (FL1 <10 mm, FL2 ≤1 przez ETH). Ustalić, czy FL2 ma zlecać ruch przez ETH i jaką tolerancję przyjąć.

## G2 – rozjazdy FL1 / FL2 (stacklight, GV, struktury, POU_Main/Medium/Slow, SAFETY, TASK, TASK_ETHIP, TASK_ORDER, TASK_PRINTF)

FL1 = wzorzec. „FL1 only” / „FL2 only” = kod istnieje tylko w jednym projekcie.

### Struktury, GV, POU

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 1 | worker_stacklight, worker_container, worker_printf (nagłówki) | FL1 ma komentarz Purpose/Called from, FL2 nie ma | kosmetyka | wziąć FL1 | brak |
| 2 | GVL_MachineGeneral, GV_ALL, MACHINE_FILLER.struct, FB_KeysLampModule, worker_safety_hmi, worker_CPX_diagnosis, worker_cip_ds, worker_production, worker_pump (komentarz xPumpFlowNC), worker_filler (wcięcia param.*, `vN_ManifoldValve:=`), worker_mc_filler (`xSafeToMoveCarriers` komentarz) | separatory `(* ### *)`, wcięcia, spacje, komentarze końca linii | kosmetyka | wziąć FL1 | brak |
| 3 | MACHINE_GENERAL.struct | FL1 ma `pseFillerCentr_L/M/R : PSE_MOTOR`, `pseCentrFiller : PSE_x3`; FL2 nie | zamierzona | zostawić, oznaczyć `// FL1 only: silniki PSE centrownika` (albo zostawić deklarację w obu – nie szkodzi) | brak |
| 4 | MACHINE_GENERAL.struct | kolejność `centerNozzleSafetyPos`, separatory, wcięcie `watchdog_FL` | kosmetyka | wziąć FL1 | brak |
| 5 | POU_Main | FL1 ma zakomentowane wywołanie `initSercos(...)` | martwe | usunąć (w FL1) | brak |
| 6 | POU_Main | FL1 woła `worker_rotator_machine`, `worker_Rotator_PackML_U2` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 7 | POU_Main | FL1 woła `worker_container()`, FL2 NIE (POU istnieje w FL2, ale nie jest wywoływany) → na FL2 `state.containerOK/containerEmpty` nie liczone | rozjazd | wziąć FL1 (dodać wywołanie w FL2) – razem z #22 | FL2: zacznie działać obsługa pojemnika (kontener pusty → niebieska lampa, blokada dozowania). UWAGA dozowanie: najpierw sprawdzić HMI kontenera na FL2 |
| 8 | POU_Main | `worker_Filler_PackML_U2()` przed/za separatorem | kosmetyka | wziąć FL1 | brak (kolejność wywołań ta sama) |
| 9 | POU_Medium | FL1 woła `worker_printf()` (logger TCP statystyk dysz), FL2 nie (POU jest) | rozjazd | wziąć FL1 (wołać w obu) – IP hosta do sprawdzenia | FL2: zacznie wysyłać statystyki TCP; ewentualnie błąd połączenia, jeśli brak hosta |
| 10 | POU_Medium | FL1 woła `worker_pse_motors`, `worker_pse_rotator`, `worker_rotatorCamera` | zamierzona | zostawić, oznaczyć `// FL1 only: PSE/rotator` | brak |
| 11 | POU_Slow | FL1 woła `MB_StateAlarm_Rotator`, `ALARMS_Rotator` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 12 | POU_Slow | FL1 woła `MOTION_DIAG()` (POU jest w FL2, nie wołany) | rozjazd | wziąć FL1 | FL2: zacznie działać diagnostyka osi (alarmy/diag. na HMI) |
| 13 | POU_Slow | FL1 woła `worker_TM3_FirmwareRead()`; w FL2 POU nie istnieje | rozjazd | wziąć FL1 (skopiować POU do FL2) | FL2: odczyt firmware TM3 (tylko informacyjnie) |
| 14 | POU_Slow | `worker_CPX_diagnosis`, `MB_SendAlarm` przed `POU_Tank_Slow` (FL1) vs po (FL2) | kosmetyka | wziąć FL1 | brak (kolejność w tym samym cyklu, praktycznie bez znaczenia) |

### SAFETY

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 15 | worker_safety | `ETH_PDPToFl1_safetyStatus` vs `ETH_PDPToFl2_safetyStatus` | zamierzona | zostawić, oznaczyć `// FL1/FL2: tożsamość stacji` | brak |
| 16 | worker_safety | FL1: zmienne debug `a0,a8,a15,a16,a31` | martwe | usunąć (FL1) | brak |
| 17 | worker_safety | FL1: `fillerPSE_safetyOK := wEstopStatus2.15`, używane w xEstopOK/xGuardOK lamp ES12–14 | zamierzona | zostawić, oznaczyć `// FL1 only: PSE` | brak |
| 18 | worker_safety | FL1 wysyła do PDP fizyczne klucze `ETH_FL1ToPDP_KeyReset/KeyUnlockCover ES12–14` z `machine.io.in`; FL2 bierze `KeyUnlockCoverES12–14` z PDP `stopStatus.11–13`. FL1 mapuje za to ES15–17 z `stopStatus.14–16` | zamierzona? | zostawić, oznaczyć; potwierdzić z elektryką, na której stacji fizycznie są skrzynki ES12–14 | brak (jeśli to zgodne ze schematem). UWAGA safety |
| 19 | worker_safety | FL1: `xStopRotatorButton` (ES01..ES17) | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 20 | worker_safety | Lampki ES12–14 (`machine.es1x_keysLamp`): FL1 `unlocked` = stopped/aborted/idle FL1 **i FL2 i MC**, `active` = stany PackML FL1 lub FL2, `stoping` + FL2packMLState; FL2: `unlocked := io.out.DoorLock`, `active := state.active`, bez stanu FL1 | rozjazd | wziąć FL1, w FL2 z `FL1packMLState` w miejsce `FL2packMLState` (wspólne skrzynki) | FL2: lampki reset/odblokuj ES12–14 zaczną uwzględniać stan drugiej nalewaczki i MC. UWAGA safety (tylko sygnalizacja, nie funkcja bezp.) |
| 21 | worker_unlock | `FL2packMLState := ETH_PackMLToFl_FL2packMLState` (FL1) vs `FL1packMLState := ..._FL1packMLState` (FL2) | zamierzona | zostawić, oznaczyć `// tożsamość stacji: stan drugiej nalewaczki` | brak |

### TASK

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 22 | worker_filler | `containerOK:= machine.state.containerOK OR (NOT xMBPar_DosingON)` (FL1) vs `containerOK:= TRUE` (FL2, obejście, bo FL2 nie woła worker_container) | rozjazd | wziąć FL1 (razem z #7) | FL2: cykl wstrzymany przy pustym/nieOK pojemniku. UWAGA dozowanie |
| 23 | worker_filler | dosingModule: FL1 `simulateTimeCycle 3.0`, `totalDoseMin/Max := rTotalDose*/10`, `checkMinMax := TRUE`; FL2 `4.01`, bez /10, `checkMinMax := FALSE` | rozjazd | wziąć FL1 | FL2: włączona kontrola min/max dawki (skala /10 jak w FL1) – możliwe nowe błędy dawki, jeśli receptury na FL2 mają inne granice. UWAGA dozowanie |
| 24 | worker_filler | `centerOnlyCheck := FALSE` (FL1) vs `:= machine.state.startProduction` (FL2) – w FB_FILLER krok CENTR_CHECK_CLOSED: przy startProduction cykl bez dozowania, liczenie noBottle | rozjazd | wziąć FL1 (do decyzji) | FL2: na starcie produkcji brak „cyklu tylko-centrowanie” (zachowanie jak FL1). UWAGA dozowanie |
| 25 | worker_filler | FL2: `IF R_TRIG_InputPaxSensor.Q THEN performanceFiller.main.trig` – R_TRIG nigdzie nie wywoływany (Q zawsze FALSE) | martwe | usunąć (FL2) | brak |
| 26 | worker_filler | FL1 zakomentowane `//flowWork=>`, `//flowDosing=>` | martwe | usunąć (FL1) | brak |
| 27 | worker_actuators | Tray: FL1 `inEndSensor := io.in.TrayInSens` (trayCheckEn uwzględnione w festo_in); FL2 `TrayInSens OR NOT trayCheckEn` | rozjazd (skutek #39) | wziąć FL1; na FL2 TrayInSens przychodzi z sieci/TRUE – sprawdzić źródło | brak, jeśli FL2 dostaje TrayInSens; inaczej błąd rynienki na FL2 |
| 28 | worker_actuators | Center: FL1 `param.ctrl := xMBPar_CheckCentrClose`, `outEndSensor := CentrCloseSensor`, `inEndSensor := CentrOpenSensor`; FL2 `ctrl := TRUE`, `outEndSensor := TRUE`, `inEndSensor := CentrOpenSensor OR NOT fl2_production` | rozjazd | wziąć FL1 (FL2 i tak dostaje `CentrOpen/CloseSensor` z FL1 przez `ETH_FL1ToFL2_CentrOpen/CloseSens` w WORK_ETH_CHG) | FL2: kontrola zamknięcia centrownika wg parametru HMI; gdy FL1 produkuje, FL2 nie ignoruje czujnika otwarcia (możliwe alarmy). UWAGA ruch |
| 29 | worker_actuators | FL2: `machine.center.init()` po inErr/outErr (reset FB po alarmie), FL1 tylko alarm | rozjazd | do decyzji: FL2 do obu (poprawka?) | FL1: po błędzie czujnika centrownik zresetuje się zamiast czekać na reset FB |
| 30 | worker_actuators | Wyjścia: FL1 `io.out.CentringDevice/Tray := ETH_FL2ToFL1_Center/Tray` gdy `fl2_production`, inaczej z FB; FL2 przypisuje z FB bezpośrednio | zamierzona | zostawić, oznaczyć `// FL1 only: fizyczne wyjścia centrownika/rynienki` | brak |
| 31 | worker_drives | FL1 woła `worker_RotatorPump()` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 32 | worker_pump | FL1: `wMB_vacumPumpRotator_THR_12/34` | zamierzona | zostawić, oznaczyć `// FL1 only: pompy próżniowe rotatora` | brak |
| 33 | worker_machine | FL1: nieużywane `xTestMode`, `tankLowLevel`, `fl_nState`; wywołanie pustego `worker_stacklight()` | martwe | usunąć | brak |
| 34 | worker_machine | `ETH_PDPToFl1_*` vs `ETH_PDPToFl2_*`; FL1 czyta `xMainAirValve`, `xTankFL1/FL2AirValveCheck` z bitów 23–25 | zamierzona | zostawić, oznaczyć `// FL1 only: zawór główny/zbiorniki` | brak |
| 35 | worker_machine | FL1: `estopStatus := ... OR 2#1111_1111_1100_0000_...` (bity 22–31 wymuszone na 1); FL2 bez maski | rozjazd? | do decyzji; jeśli bity 22–31 to nieistniejące/zawory → wziąć FL1 | FL2: zmiana widocznego stanu estop dla bitów 22–31 (HMI/lampki). UWAGA safety (tylko diagnostyka) |
| 36 | worker_machine | Popupy estop/drzwi: FL1 zeruje na stałe `xMB_EstopSwitch1–4`, `xMB_FrontDoor1–3`, `xMB_RearDoor1–3`, `xMB_ESTOP_NotReleased`, `xMB_GUARD_Opened` (safety z PDP); FL2 ma starą logikę z lokalnych wejść `io.in.EstopSwitchX/FrontDoorX` + `xMB_InitDrives := FALSE` przy KeyReset | rozjazd | wziąć FL1 | FL2: znikną stare wskazania wyłączników/drzwi z lokalnych wejść (i tak niepodłączone); `xMB_InitDrives` nie będzie kasowany przy resecie z otwartym estop – sprawdzić. UWAGA safety-HMI |
| 37 | worker_machine | FL1 wysyła `ETH_FL1ToFL2_xIn_MainValveAirPressureSensor/TankFL1/FL2AirPressure`; FL2 odbiera `MainValveAirPressureSensor` | zamierzona | zostawić, oznaczyć | brak |
| 38 | worker_machine | `airPressure`: FL1 `xAirSensor` maskowany `NOT fillerRDY OR NOT mainAirValve_fl`, `xMainValve := fillerRDY AND mainAirValve_fl`, alarm gdy `fillerRDY AND mainAirValve_fl`; FL2 `xMainValve := Estop_OK AND Guard_OK`, alarm gdy `fillerRDY` | rozjazd | wziąć FL1 (FL2 ma `mainAirValve_fl` z worker_safety) | FL2: brak fałszywego alarmu ciśnienia powietrza przy zamkniętym zaworze głównym |
| 39 | worker_machine | FL1: `mainAirValveCheck`, `tankFL1/FL2_airPressure`, `tankFL1/FL2AirValveCheck` | zamierzona | zostawić, oznaczyć `// FL1 only: zawory/czujniki powietrza wspólne` | brak |
| 40 | worker_machine | FL1: `nozzleBreakFL1_airPressure`, `nozzleBreakFL2_airPressure` (czujniki hamulców dysz obu nalewaczek na FL1) | zamierzona? | zostawić, oznaczyć; potwierdzić, że czujniki są fizycznie na FL1 | brak |
| 41 | worker_machine | Lampy: FL1 steruje wspólną kolumną `FL1_Lamp*` i `FL2_Lamp*` (InOut) z `xGlobalActive/xGlobalAlarm` = FL1 OR `ETH_FL2ToFL1`; FL2 liczy tylko własne `LampGreen/...` (w FL2 InOut i tak mapuje `FL1_Lamp*/FL2_Lamp*`, nieprzypisywane) | zamierzona? | zostawić, oznaczyć `// FL1 only: kolumna sygnalizacyjna wspólna`; w FL2 uprościć | brak |
| 42 | worker_machine | FL1: `xCheckFillerTrigger`/`TON_xCheckFillerTrigger` (wynik nieużywany) | martwe | usunąć | brak |
| 43 | worker_machine | FL1: `state.suspendCondition := NOT MC execute/completing/stopping` (używane w PackML controlStateFullVer FL1); FL2 nie liczy | rozjazd | wziąć FL1 (zależy od grupy PackML) | FL2: suspend nalewaczki, gdy MC nie pracuje (jak FL1) |
| 44 | worker_machine | `nozzleMoveToOutside` po zmianie formatu gdy `fl1_production` (FL1) vs `fl2_production` (FL2) | zamierzona | zostawić, oznaczyć; docelowo `fl_production` | brak |
| 45 | worker_machine / config | FL1: tryby `fl1/fl2_workMode` z HMI `wMB_Filler1/2_Mode`, wysyła `ETH_FL1ToFL2_fl1/fl2_FillingMode`; FL2 odbiera | zamierzona | zostawić, oznaczyć `// FL1 master trybów` | brak |
| 46 | worker_mc_filler | FL2 wysyła `ETH_FL2ToFL1_Center/Tray` | zamierzona | zostawić, oznaczyć `// FL2 only` | brak |
| 47 | worker_mc_filler | watchdog: `ETH_FL2ToFL1.watchdog/_Cnt`, `ETH_PDPToFL1` (FL1) vs `ETH_FL1ToFL2`, `ETH_PDPToFl2` (FL2) | zamierzona | zostawić, oznaczyć | brak |
| 48 | worker_mc_filler | `xMBErr_CommErrorFL1/PDP/MC`: FL1 zatrzaskuje (`IF error THEN :=TRUE`), FL2 przepisuje (samokasujące) | rozjazd | wziąć FL1 | FL2: alarm komunikacji zostaje do resetu (jak inne alarmy) |
| 49 | worker_mc_filler | FL1 alarm komunikacji z FL2 nazywa się `xMBErr_CommErrorFL1` | kosmetyka | zostawić (nazwa = zmienna Modbus/HMI); ewent. tekst alarmu HMI | brak |

### TASK_ETHIP (Festo)

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 50 | worker_festo_in | FL1: czujniki centrownika `FL_Center1.0–2, .9–12` → `CentrOpenSensor/CloseSensor`; rynienka `TrayOpen1–6` → `TrayInSens` (gdy `fl1_production`) + zmienne `xIn_CentrCl*`, `xIn_CentrCloseOK_380A3_B*` | zamierzona | zostawić, oznaczyć `// FL1 only: centrownik/rynienka`; usunąć nieużywane `xIn_CentrCl1–5`, `..._B21–B52` | brak |
| 51 | worker_festo_in | `TrayInSens` na FL1 = TRUE gdy produkuje FL2 – na FL2 skąd TrayInSens? | do sprawdzenia | patrz #27 | – |
| 52 | worker_festo_in | `NozzlePresent[1..32]`: FL1 od `FL_BeamIn1.8`, FL2 od `FL_BeamIn2.0` (stałe przesunięcie o 8 bitów) | do decyzji (HW) | zostawić, jeśli zgodne ze schematem; oznaczyć `// mapowanie HW FLx` | brak (jeśli zgodne ze sprzętem) |
| 53 | worker_festo_in | FL2: `X_Rinse_ValveClose/Open := FL_BeamIn1.8/1.9`; FL1 nie czyta (na FL1 te bity to dysze 1/17); FL2 używa w `worker_tank_valves` | rozjazd (HW) | do decyzji – czy FL1 ma czujniki zaworu X | FL1: brak kontroli położenia zaworu X |
| 54 | worker_festo_in | Zawory A,D,O,P,R,S,J1,J2: `FL_Center2.x` (FL1) vs `FL_Valves.x` (FL2) – te same bity, inna nazwa modułu I/O | kosmetyka (HW) | ujednolicić nazwę zmiennej I/O w konfiguracji (opcjonalnie) | brak |
| 55 | worker_festo_in | FL1: `NozzleBarrierAll` (BARRIER1–4) | rozjazd | wziąć FL1 (jeśli używane w FL1) | sprawdzić użycie – prawdopodobnie brak |
| 56 | worker_festo_in | kolejność linii `N_ManifoldValve*`, separator | kosmetyka | wziąć FL1 | brak |
| 57 | worker_festo_io | FL1: `RTRIG_cpx`/`temp` – licznik testowy statusu CPX; FL2: nieużywane zmienne `CPX_AP_BeamDiag`, `BeamDiag_*`, `IpArray` | martwe | usunąć w obu | brak |
| 58 | worker_festo_out | FL1: `FL_Out1.0–5` = centrownik/rynienka (pary +/–) | zamierzona | zostawić, oznaczyć `// FL1 only` | brak |
| 59 | worker_festo_out | Zawory: FL1 `FL_Out2.8–3.9`, FL2 `FL_Out1.0–2.1`; dysze: FL1 `FL_Out4.0–7.11`, FL2 `FL_Out2.8–6.3` (stałe przesunięcie 24 bity – dodatkowy moduł centrownika na FL1) | zamierzona (HW) | zostawić, oznaczyć `// mapowanie HW FLx`; potwierdzić z konfiguracją CPX-AP. UWAGA dozowanie | brak (jeśli zgodne ze sprzętem) |
| 60 | worker_festo_out | FL2 hamulec poziomy `TRUE;//FALSE;`, FL1 komentarz `// JK NOTE: SWAPPED` | kosmetyka | wziąć FL1 | brak |

### Do decyzji

- **#18** – ES12–14 / ES15–17: na której stacji fizycznie są skrzynki kluczy i czy FL2 ma je czytać z PDP `stopStatus.11–13`; trzeba schematu safety.
- **#20** – lampki ES12–14: wersja FL1 zakłada wspólne skrzynki dla FL1+FL2+MC. Jeśli każda nalewaczka ma własne, wersja FL2 (DoorLock) może być poprawna dla FL2.
- **#24** – `centerOnlyCheck`: FL2 ma „cykl tylko-centrowanie” na starcie produkcji (wykrywanie braku butelek). FL1 to wyłączył; nie wiadomo, czy celowo. **Rozstrzygnięte 2026-12-23: jak FL1.**
- **#23** – skala `totalDoseMin/Max` (/10) i `checkMinMax`: FL1 wygląda na nowszy, ale trzeba sprawdzić jednostki na HMI FL2, zanim kontrola zacznie generować błędy dawki. **Rozstrzygnięte 2026-12-23: jak FL1.**
- **#29** – `center.init()` po błędzie czujnika (FL2) może być poprawką; FL1 tego nie ma.
- **#35** – maska `estopStatus OR 2#1111_1111_11...` w FL1: nie wiadomo, czy FL2 PDP ma te same bity nieużywane.
- **#27/#28/#51** – źródło `TrayInSens` na FL2 oraz `inEndSensor OR NOT fl2_production`: po przejściu na FL1 sprawdzić, że FL2 nie zgłasza alarmów rynienki/centrownika, gdy produkuje FL1.
- **#7/#22** – włączenie `worker_container` na FL2 i odblokowanie `containerOK`: najpierw sprawdzić, czy operator na FL2 obsługuje dodawanie pojemnika w HMI. **Rozstrzygnięte 2026-12-23: obsługa pojemnika usunięta z FL1 i FL2.**
- **#52/#53/#59** – mapowanie I/O Festo (dysze, zawór X): przesunięcia wyglądają na różnicę modułów sprzętowych. Potwierdzić z konfiguracją CPX-AP/schematem; nie ujednolicać w ciemno.
- **#40/#41** – czujniki hamulców dysz FL1/FL2 i wspólna kolumna sygnalizacyjna tylko na FL1: prawdopodobnie zamierzone (zasoby wspólne), ale nie ma ich na liście różnic zamierzonych.

## G3 – CONFIG_LINE, ETH_IP_MC_WORK, ETH_WORK, OPC UA, MODBUS, TASK_PACKML_FL, UA_DATA

FL1 = wzorzec. Ścieżki względem `Application`.

### CONFIG_LINE / ETH / OPC UA / UA

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 1 | worker_line_config.simulation_config | FL1 ustawia `rotator12/34VacumPump.driveCtrl.dir`, `R1..R4_errorCode.motorName` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 2 | worker_line_config.simulation_config | `Y/P_errorCode.motorName` 52A1/54A1 vs 56A1/58A1; CPX `i_sDeviceName` 380A1/392A1/392A2 vs 480A1/492A1/492A2, `NumberOfModules` 16 vs 13, `ConnectionID` 264-266 vs 257-259, `DynamicTextNumber` 3-5 vs 6-8 | zamierzona | zostawić (tożsamość sprzętu stacji); oznaczyć `// FL1/FL2 specific` | brak |
| 3 | worker_line_config.simulation_config | `machine.config.nozzlesPos_Clean` 2850 (FL1) vs 2700 (FL2); metoda jest wołana zawsze, nie tylko w symulacji | rozjazd | wziąć FL1 po sprawdzeniu na maszynie (albo przenieść do parametru stacji) | UWAGA ruch: FL2 dysze zjadą do mycia 150 jedn. niżej/wyżej |
| 4 | worker_line_config.simulation_config | `MES := SIMULATION` vs `LINE_MES_CONFIG_ENUM.SIMULATION`; inna kolejność linii | kosmetyka | wziąć FL1 (albo kwalifikowaną nazwę w obu) | brak |
| 5 | work_ethIP_mc_in | FL1 czyta z MC: `ETH_PackMLToFl1_RotCmd` (IW3.4-7), `ROTpackMLState`, `ETH_MCToRotator1/2_*` (IW8.8-15, IW9.0-6), vacuum IW10/IW11 | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 6 | work_ethIP_mc_in | Układ słów wejściowych z MC przesunięty: FL1 FL1State=IW5L, FL2State=IW5H, CAP1=IW6L, CAP2=IW6H, CDP=IW7L, OUT=IW7H, `SDI_In.Start[]`=IW8.0-2; FL2 odpowiednio IW4H..IW7L, `Start[]`=IW7.8-10 | zamierzona (assembly EtherNet/IP per stacja) | zostawić; ujednolicenie tylko razem ze zmianą po stronie MC | brak (bez zmiany MC) / UWAGA komunikacja przy zmianie |
| 7 | work_ethIP_mc_in | FL1 czyta bity przezbrojenia/completing z IW16.0-7 (`ETH_PackMLToFl_*ChangeOver`, `completingState`, `completeState`); FL2 nie | rozjazd | wziąć FL1, jeśli MC wysyła IW16 do FL2 (sprawdzić assembly MC) | FL2 dostanie stan przezbrojenia/completing (OPC UA) |
| 8 | work_ethIP_mc_out | `ETH_FLToMC_FillingMode := fl1_workMode` vs `fl2_workMode` | zamierzona | zostawić, oznaczyć; lub mapować przez wspólną zmienną w worker_Filler_mapping | brak |
| 9 | work_ethIP_mc_out | FL1 wysyła rotator `Done[]`, `xSafeToMoveCarriers`, Ack/State rotatora (QW6-QW8); FL2 brak | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 10 | work_ethIP_mc_out | Przesunięty układ wyjść: ProductOk QW9-12 vs QW7-10, FillingMode QW13 vs QW12, completingRequest QW14.0 vs QW13.0 | zamierzona (assembly per stacja) | zostawić; ujednolicenie tylko z MC | brak / UWAGA komunikacja przy zmianie |
| 11 | work_ethIP_mc_out | FL1 wysyła `QW16 := g_W_Performance_ALL`; FL2 nie (FL2 przekazuje wydajność do FL1 po NVL) | zamierzona | zostawić, oznaczyć `// FL1 only: wydajność linii do MC` | brak |
| 12 | ETH_NOZZLE.struct | `TYPE  ETH_NOZZLE:` vs `TYPE ETH_NOZZLE :` | kosmetyka | wziąć FL1 | brak |
| 13 | worker_Filler_mapping | Mapowanie FL1/FL2: `ClnVentActive`, `ETH_PDPToFl1/2.*`, `fl1/fl2_production`, `mainAirValve_tank1/2`, czujnik ciśnienia lokalny vs z NVL FL1 | zamierzona | zostawić (to jest punkt odcięcia różnic stacji) | brak |
| 14 | WORK_ETH_CHG | FL1 wysyła do FL2 `ETH_FL1ToFL2_*` (Push, Tray, Centr sensory, PSE, NozzleH, Cnt, ClnVentActive); FL2 wysyła `ETH_FL2ToFL1_*` (Push, NozzleH, Cnt, State, UserCounter, wFillerPerformance) i czyta Tray/Centr z FL1 (`TrayInSens` zależny od `fl2_production`) | zamierzona | zostawić, oznaczyć `// FL1 master` / `// FL2 slave` | brak |
| 15 | WORK_ETH_CHG | FL2 `ETH_FL2ToFL1_StartDosingPump := FALSE` (stała, FL1 deklaruje w NVL) | martwe | usunąć lub zostawić z komentarzem (sprawdzić użycie w FL1) | brak |
| 16 | WORK_ETH_CHG | `ClnVentActive` między fillerami | – | nieaktualne: usunięte w FIL-56 | brak |
| 17 | WORK_ETH_CHG | `ETH_FillerToPDP` (FL1) vs `ETH_FLToPDP` (FL2) | kosmetyka (nazwa) | ujednolicić nazwę na FL1, sprawdzić mapowanie I/O/NVL do PDP | brak (jeśli zmienna nie jest zmapowana po nazwie po stronie PDP) |
| 18 | WORK_ETH_CHG | Wcięcia, liczba linii `(* ### *)`, `;;` w FL2 | kosmetyka | wziąć FL1 | brak |
| 19 | worker_OpcUA | FL1 wypełnia `opcUA_machine.*ChangeOver`, `completingState`, `completeState`; FL2 nie | rozjazd (zależny od #7) | wziąć FL1 razem z #7 | FL2 OPC UA pokaże stan przezbrojenia |
| 20 | worker_UAData | `UA*_Fl1`, 'Filler 1 - L12' vs `UA*_Fl2`, 'Filler 2 - L12' | zamierzona | zostawić | brak |

### MODBUS

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 21 | ALARMS, ALR_CLR_AUTO.ACT_CLR_ERR_MFILL, ALR_CLR_FILL, AlarmAutoClear (kod), MB_StateRefresh_MFill, MB_StateRefresh_Zx | Tylko wcięcia, spacje, linie `(* ### *)`; maski bitów i przypisania identyczne | kosmetyka | wziąć FL1 | brak (adresy/bity HMI bez zmian) |
| 22 | AlarmAutoClear (nagłówek) | Lista „Called from” różna (FL1: rotator, MAN_INIT; FL2: worker_ethip_params, inne nazwy PackML) | kosmetyka | po ujednoliceniu nazw POU wygenerować listę od nowa | brak |
| 23 | MB_StateAlarm_MFill | Komentarze adresów: FL2 zdublowane `(* 41004 *)`/`(* 41005 *)`, brak `(* 41009 *)` | kosmetyka | wziąć FL1 | brak (bloki Refr_ i bity bez zmian) |
| 24 | MB_REFRESH | FL1: `wCNT_GOOD_*` i `g_W_Performance_ALL` z FL2 (`ETH_FL2ToFL1_UserCounter/wFillerPerformance`) gdy `fl2_production` | zamierzona | zostawić, oznaczyć `// FL1 only: liczniki linii` | brak |
| 25 | MB_REFRESH | Linie `(* ### *)` | kosmetyka | wziąć FL1 | brak |
| 26 | ALARM_ENUM | FL1 ma R1..R4, ATV_R1R2/R3R4, PSE_Centr_L/M/R, PSE_Centr_Verif (5-14) | zamierzona | zostawić, oznaczyć `// FL1 only: rotator, PSE centr.` | brak |
| 27 | MB_SendAlarm.write_alarms_array | FL1 wysyła szczegóły alarmów rotatora, pomp, PSE centr., kamery | zamierzona | zostawić, oznaczyć | brak |
| 28 | MB_SendAlarm.tcp_connect | FL1: pętle `Y_Drive..CPX_3` i `PSE_Centr_L..PSE_Centr_Verif` (pomija R1..ATV_R3R4!); FL2: `0..G_AlarmDetailsMax` | rozjazd | wziąć pętlę FL2 `0..G_AlarmDetailsMax` do obu (poprawka) – w FL2 identyczne działanie, w FL1 dojdą R1-R4/ATV | FL1: HMI zacznie dostawać szczegóły błędów napędów rotatora i pomp |
| 29 | MB_SendAlarm | FL1 drugie połączenie TCP do HMI PDP (`HMI_PDP`, `HMI_IP_PDP`, `tcp_connect_hmi_pdp`, `fb_TON_TCP_CommDelay_PDP`) | zamierzona? | zostawić jako FL1 only (FL1 = master do PDP) – potwierdzić | brak |
| 30 | MB_SendAlarm | FL2 `Test1`, `Test2`, `sTest` | martwe | usunąć | brak |
| 31 | MB_StartStop | FL1: globalne START/STOP/RESET/ABORT z HMI (`wMBRun/Stop_StartReset.5/.6`) → `ETH_FL1ToFL2_Cmd` zależnie od `wMB_Filler2_Mode`, kasowanie po Ack | zamierzona | zostawić, oznaczyć `// FL1 only: master Start/Stop` | brak |
| 32 | MB_StartStop | FL1: Start/Stop/Reset/Abort rotatora z HMI (`.3/.4`) | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 33 | MB_StartStop | FL2: zakomentowane warunki stopu w `IF xMBStop_START_HMI (*...*)`, podwójna spacja | martwe | usunąć komentarz (wziąć FL1) | brak |
| 34 | MB_StartStop | FL2 przy włączaniu `transparentMode` ustawia `machine.state.firstCycle := TRUE`; FL1 nie | rozjazd | do decyzji; raczej wziąć FL2 do obu (poprawka – po trybie transparentnym napełnianie startuje jak pierwszy cykl) | UWAGA dozowanie: FL1 po wyjściu z transparent nie wymusza pierwszego cyklu (popup / pominięcie) |

### TASK_PACKML_FL (GVL, PackML_U2)

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 35 | GVL_PackML | FL1 `STATION_ROTATOR := 1`, `NBR_STATIONS_1 := 1`, `xRotator*HMI`, `xStopRotatorButton`; FL2 `NBR_STATIONS_1 := 0` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 36 | worker_Filler_PackML_U2 (decl.) | FL1 `xTestProduction..xTestVenting` nieużywane | martwe | usunąć z FL1 | brak |
| 37 | worker_Filler_PackML_U2 | FL1 liczy `xMB_PackMLGLmodeState` ze stanu FL2 (`ETH_FL2ToFL1_State`, `wMB_Filler2_Mode`), zmienne `byteMode/wState/wGlobalState` | zamierzona | zostawić, oznaczyć `// FL1 only: stan globalny na HMI` | brak |
| 38 | worker_Filler_PackML_U2 | Wywołania `worker_Filler_packTagStCtrl/PML_station_ctrl` vs `worker_packTagStCtrl/PML_station_ctrl` | kosmetyka | ujednolicić nazwę POU na FL1 (`worker_Filler_*`), poprawić wywołania | brak |
| 39 | controlStateFullVer | Abort przy `NOT emergencyDelayed`: FL1 tylko gdy `machine.state.active`, FL2 zawsze | rozjazd | wziąć FL1 | UWAGA safety/PackML: FL2 przestanie abortować przy E-stop gdy maszyna nieaktywna (patrz #40) |
| 40 | controlStateFullVer | FL1 Abort gdy `NOT safetyStatus.estopComplete` (`iCntAbort3`); FL2 brak | rozjazd | wziąć FL1 | UWAGA safety: FL2 zacznie przechodzić w Aborted przy niepełnym E-stop |
| 41 | controlStateFullVer | FL1 przy F_TRIG init abort/stop także `rotator_packML_u2` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 42 | controlStateFullVer | FL1 Suspend/UnSuspend wg `machine.state.suspendCondition` (MC nie w execute); FL2 brak | rozjazd | wziąć FL1 (sprawdzić, że FL2 liczy `suspendCondition` w worker_machine) | UWAGA PackML: FL2 przejdzie w Suspended gdy MC stoi – zmiana stanu raportowanego do MC/OPC UA |
| 43 | controlStateFullVer | Zmiana trybu: FL1 kasuje `xMB_AutoVentingStart/xMB_AutoCleaning` przy przełączeniu i obsługuje tryb 3 = Manual; FL2 nie | rozjazd | wziąć FL1 | FL2: przełączenie trybu przerwie zlecone mycie/odpowietrzanie; tryb 3 da Manual zamiast Production |
| 44 | controlStateFullVer | FL2 `iCntAbort3` liczy w kroku 10 (FL1 używa go dla estop); spacje, linie `###` | kosmetyka | wziąć FL1 | brak |
| 45 | controlStateFullVer | `actFillerMode := fl1_workMode` vs `fl2_workMode` | zamierzona | zostawić lub mapować przez worker_Filler_mapping | brak |

### TASK_PACKML_FL – PML_station_ctrl

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 46 | PML_station_ctrl (nazwa) | `worker_Filler_PML_station_ctrl` vs `worker_PML_station_ctrl`, inny opis Purpose | kosmetyka | ujednolicić nazwę POU na FL1 | brak |
| 47 | PML_station_ctrl (decl.) | FL1 `stepDelay`, `wClearingExitCode`; FL2 `iCntAbort1..4` (nieużywane) | martwe/rozjazd | wziąć FL1, usunąć `iCntAbort*` z FL2 | brak |
| 48 | PML_station_ctrl | Powrót z abort: FL1 `NOT stationAborted AND workMode.auto`, FL2 bez `auto` | rozjazd | wziąć FL1 | FL2 w trybie innym niż auto zostanie w kroku stationAborted |
| 49 | PML_station_ctrl | Clearing: FL1 krok 105 czeka max 10 s aż PackML wejdzie w `clearing` (lub clearingDone); FL2 od razu 110 | rozjazd | wziąć FL1 (poprawka wyścigu) | FL2 nie przerwie clearingu, zanim PackML zmieni stan |
| 50 | PML_station_ctrl | Krok 110: FL1 przerywa tylko gdy `NOT clearing AND NOT stopped`; FL2 gdy `NOT clearing`; FL1 `wClearingExitCode` diagnostyka | rozjazd | wziąć FL1 | FL2: brak fałszywego „stateChangeAborted” po udanym clearingu |
| 51 | PML_station_ctrl | FL1 pusty `1100:` w CASE | martwe | usunąć z FL1 | brak |
| 52 | States/clearing | FL2 `stationPML.clearingDone := FALSE` (redundantne – robi to `clearPMLStatus()`) | martwe | wziąć FL1 | brak |
| 53 | States/clearing | FL1 krok 10 abort rotatora gdy `ABS(wMB_ActPosRotatorCam_PSE - wMB_RotatorCamPosition) > 1` | zamierzona | zostawić, oznaczyć `// FL1 only: rotator` | brak |
| 54 | States/completing, States/resetting | Wcięcia (`distep_Completing := 510`, `distep_Resetting := 200`, `setPosition`) | kosmetyka | wziąć FL1 | brak |
| 55 | States/resetting | `ETH_PDPToFl1_SafetyOff` vs `ETH_PDPToFl2_SafetyOff` | zamierzona | ujednolicić na `ETH_PDPToFl_SafetyOff` (już mapowane w worker_Filler_mapping) | brak |
| 56 | States/starting | FL1: cleaning/venting → krok 2000 (pomija traplock i UNS), potem traplock (5) → UNS block (10) → 100; FL2: UNS (10) → traplock (20), brak gałęzi 2000 | rozjazd | wziąć FL1 | UWAGA: FL2 w myciu/odpowietrzaniu przestanie wymagać traplocka i blokady UNS; kolejność komunikatów zmieni się |
| 57 | States/starting | FL1 krok 1000 `machine.performanceFiller.main.clear()`; FL2 brak | rozjazd | wziąć FL1 | FL2: wydajność kasowana przy każdym starcie |
| 58 | States/stopping | FL2 dodatkowy pusty krok 10; FL1 w kroku 500 ponownie `machine.state.stoping := TRUE` | rozjazd | wziąć FL1 | FL2: `stoping` trzymane też w fazie 500 |

### TASK_PACKML_FL – packTagStCtrl

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|------|--------------------------------------|-------|------------|--------------------|
| 59 | packTagStCtrl (nazwa, decl.) | `worker_Filler_packTagStCtrl` vs `worker_packTagStCtrl`; `iCheckReset` vs `iCntReset`, FL2 `iCntAbort1`; FL1 `TON_TraplockOff`, `xTraplockOff` | kosmetyka | ujednolicić nazwę POU i liczniki na FL1 | brak |
| 60 | common/abort, reset, start, stop | FL2 obsługuje `ETH_FL1ToFL2_Cmd.*` i odsyła `ETH_FL2ToFL1_Ack.*Done/*Error` | zamierzona | zostawić, oznaczyć `// FL2 only: slave globalnego Start/Stop z FL1` (opcja: kod wspólny pod `IF station = FL2`) | brak |
| 61 | common/abort | Uwaga do #60: w FL2 tylko abort ma `ETH_FL1ToFL2_Cmd.abortCmd` w `TP_abortCmd`; reset/start/stop tylko odsyłają Ack (kto wyzwala komendę w FL2?) | **bez zmian** (decyzja użytkownika 2026-12-23) | sprawdzić ścieżkę reset/start/stop z FL1 do FL2 | UWAGA komunikacja: globalny Start/Reset z FL1 może nie uruchamiać FL2 |
| 62 | common/abort | FL1 abort przy `NOT machine.state.emergencyDelayed` (2 warunki); FL2 tylko `globalAlarm` | rozjazd | wziąć FL1 | UWAGA safety: FL2 zacznie abortować PackML przy E-stop |
| 63 | common/reset | Błąd resetu: FL1 `cmd.reset AND (aborted OR aborting)`; FL2 dodatkowo `AND NOT xResetFromAborted` | rozjazd | wziąć FL2 do obu (poprawka) – FL1 może zgłosić chwilowy `sts.error.reset` przy resecie z Aborted, zanim PackML wyjdzie z Aborted | FL1: brak fałszywego błędu resetu do PackTag/MC |
| 64 | common/start | Spacje (`xStartHMI OR  (`, `)AND`) | kosmetyka | wziąć FL1 | brak |
| 65 | common/stop | FL1: stop od traplocka z filtrem `TON_TraplockOff` 200 ms; FL2 bez filtra + dodatkowo `F_TRIG_stopTL.Q` | rozjazd | wziąć FL1 | FL2: brak stopu na krótkie zaniki traplocka |
| 66 | common/stop | FL1 przy stopie `xMB_EmptyingTankAutoClean := FALSE`; FL2 nie | rozjazd | wziąć FL1 | FL2: Stop przerwie automatyczne opróżnianie zbiornika (UWAGA zbiornik/mycie) |
| 67 | common/stop | FL1 liczy `F_TRIG_stopTL`, ale go nie używa | martwe | po ujednoliceniu usunąć `F_TRIG_stopTL` | brak |
| 68 | aborting, complete, clearPMLErrors, clearPMLStatus, stationPackTagIn/Out, checkStationStatus, clearPackTagCmd | Treść identyczna, różni się tylko nazwa POU-rodzica | kosmetyka | załatwia #38/#46/#59 | brak |

### Dodatkowe obserwacje (poza różnicą FL1/FL2)

- work_ethIP_mc_in FL1: `iwEthernetIP_IW9` jest czytane jednocześnie jako `ETH_MCToRotator2_SDI_In.Start[0..2]`, `Path1/2`, `On`, `ReleasingMode` (IW9.0-6) i jako `ProductOk[1..8]` (`WORD_TO_ProductOK(IW9, ...)`). Jedno z mapowań jest błędne albo `ProductOk` z MC jest nieużywane. UWAGA komunikacja – sprawdzić z assembly MC.

### Do decyzji

- **#3 `nozzlesPos_Clean` 2850/2700** – to może być realna różnica mechaniczna (pozycja mycia dysz), a nie dryf; trzeba potwierdzić na maszynie, zanim FL2 dostanie 2850.
- **#6/#10 układ słów EtherNet/IP z MC** – różny przez brak rotatora w FL2; ujednolicenie wymaga zmiany konfiguracji MC, inaczej zostawić.
- **#7/#19 bity przezbrojenia IW16 w FL2** – nie wiadomo, czy MC wysyła je do FL2.
- **#16 `ETH_FL2ToFL1_ClnVentActive`** – nie znaleziono przypisania w FL2 (tylko deklaracja i odczyty); jeśli FL2 tego nie wysyła, blokada wzajemna mycia nie działa w kierunku FL2→FL1. **Nieaktualne: blokada usunięta w FIL-56 (22a49ee), dreny są osobne.**
- **#28 pętla wysyłania szczegółów alarmów** – wersja FL2 jest ogólniejsza; w FL1 pomija R1..ATV_R3R4, nie wiadomo, czy celowo.
- **#29 drugie połączenie do HMI PDP** – czy FL2 też powinien wysyłać szczegóły alarmów do panelu PDP.
- **#34 `firstCycle` po włączeniu trybu transparentnego (FL2)** – nowsza logika FL2, związana z ostatnimi zmianami pierwszego cyklu; potwierdzić, czy przenieść do FL1.
- **#42 Suspend/UnSuspend** – zmienia stany PackML widziane przez MC/OPC UA na FL2.
- **#61 przekazywanie start/stop/reset z FL1 do FL2** – w FL2 widoczna tylko obsługa Ack; sprawdzić, czy komenda w ogóle wyzwala akcję.
- **#63 błąd resetu z Aborted** – wersja FL2 wygląda na poprawkę, ale zmienia zachowanie FL1 wobec PackTag/MC.
- **Dodatkowa: IW9 w FL1** – ten sam word mapowany na rotator 2 i na ProductOk.

## G4 – Zbiornik ciśnieniowy, mycie, przepływomierz/dozowanie, FB_POS_VALVE, Libraries.json, pliki tylko w jednym projekcie

FL1 = wzorzec. Ścieżki względem `Application.application.xml.v3^`.

### G4.1 Różnice w plikach wspólnych (G4.diff)

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|---|---|---|---|---|
| 1 | FBs_POU/FB_ATV320/…/ATV320_ReadWriteSDO.act.st, ATV320_THR.act.st | Tylko objectGuid w metadanych | kosmetyka | Zostawić (GUID-y się nie ujednolica) | Brak |
| 2 | FBs_POU/FB_ATV320 (cały folder) w FL2 | FB_ATV320_DRIVE + ATV.struct są w FL2, ale ATV używany tylko w MACHINE_ROTATOR (FL1); FL2 nie ma bibliotek GIATV/GICAN | martwe | Usunąć z FL2 (napęd pomp próżni rotatora – tylko FL1) | Brak (nieużywane; kompiluje się tylko dlatego, że nic go nie wywołuje) |
| 3 | FB_POS_VALVE.fb.st | Nagłówek „Called from” (nazwa worker_Filler_PML_station_ctrl vs worker_PML_station_ctrl); FL1 ma 1 dodatkową linię `(* ### *)` | kosmetyka | Ujednolicić po zmianie nazw PackML (G4.2 #20) | Brak |
| 4 | FB_CLEAN_CONNECTION.fb.st | Wcięcia w VAR_IN_OUT | kosmetyka | Wziąć FL1 | Brak |
| 5 | FB_CLEAN_CONNECTION/workConnectionCleaning | Wcięcie `CIP_open_drain` (FL2 bez taba) | kosmetyka | Wziąć FL1 | Brak |
| 6 | FB_CLEAN_NOZZLES/workNozzlesCleaning | Wcięcia END_IF / FOR w BY_8_CLOSE_ALL (FL2 poprawne) | kosmetyka | Wziąć wcięcia z FL2 do FL1 | Brak |
| 7 | FB_TANK_CLEANING.fb.st + workTankCleaning | Wcięcia; FL2 ma separator przed SPRAY_I; FL1 ma stary komentarz „attempt to blow out condensate 530;//505…” przy SET_PRESSURE | kosmetyka | Wziąć FL1, usunąć nieaktualny komentarz (wersja FL2) | Brak |
| 8 | worker_autoCleaning.prg.st | FL1 ma zdublowany separator | kosmetyka | Wziąć FL2 (bez duplikatu) | Brak |
| 9 | worker_cip_param.prg.st | Nagłówek „Called from” (nazwa PackML) | kosmetyka | Po zmianie nazw – regenerować nagłówki | Brak |
| 10 | Libraries.json – CANopen | FL1 ma _CIA405, CANbusDevice, CIA405, FDT_CAN, GIATV, GICAN, GIPLC, IoDrvCanOpen + mapping GMC/CANopen | zamierzona | Zostawić (CANopen rotatora tylko FL1) | Brak |
| 11 | Libraries.json – FL2 extra | FL2 ma Standard64, VisuDialogs, VisuElemBase (od wizualizacji tylko w FL2), SEDL DataLogging (od DataLogManager), SystemConfigurationItf, TM5D, TM5PacDriveCompatibility | rozjazd | Po usunięciu Visu/DataLog z FL2 usunąć zbędne biblioteki; TM5/SystemConfigurationItf – sprawdzić czy ME doda je z powrotem automatycznie | Brak funkcjonalny; ryzyko błędów kompilacji przy usuwaniu |
| 12 | GV_Tank.gvl | Liczba separatorów | kosmetyka | Wziąć FL1 | Brak |
| 13 | MAN_TANK_VALVES.prg.st | Liczba separatorów | kosmetyka | Wziąć FL1 | Brak |
| 14 | VALVE_OFF.prg.st | Tylko nagłówek „Called from” (lista POU rotatora/PSE w FL1, worker_ethip_params w FL2) | zamierzona | Zostawić (nagłówek generowany z grafu wywołań) | Brak |
| 15 | POU_Tank_Main.prg.st | FL2 wywołuje `worker_ethip_params()` (patrz G4.2 #27); separatory | rozjazd | Zgodnie z decyzją dla worker_ethip_params | Zależy od #27 |
| 16 | worker_autoVenting.prg.st | Spacja przed komentarzem; wcięcie `distep_AutoVenting:= 1000` (FL2 poprawne) | kosmetyka | Wcięcie z FL2 do FL1 | Brak |
| 17 | ALARMS_TANK.prg.st, ALR_CLR_TANK.prg.st | Liczba separatorów | kosmetyka | Wziąć FL1 | Brak |
| 18 | MB_StateAlarmTank.prg.st | FL1 komentarz `(* 403005 *)` (nr rejestru Modbus), FL2 separator | kosmetyka | Wziąć FL1 (komentarz informacyjny) | Brak |
| 19 | MB_StateRefreshTank.prg.st | FL2 ma zakomentowane stare nazwy zmiennych przy B12/B04 | martwe | Wziąć FL1 (bez starych komentarzy) | Brak |
| 20 | WORK_CTRL_ESTOP.prg.st | Podwójne spacje | kosmetyka | Wziąć FL2 (pojedyncze spacje) | Brak |
| 21 | worker_positioner_valves.prg.st | Nagłówek: FL2 „Called from MAN_INIT, POU_Tank_Main” – FL2 MAN_INIT czyta `worker_positioner_valves.xAllBurkertPosOk`, FL1 nie | rozjazd | Sprawdzić w grupie MAN_INIT (różnica w MAN_INIT, nie tutaj) | Inicjalizacja Burkertów |
| 22 | worker_tank_pressure.prg.st | Spacje / wyrównanie przypisań | kosmetyka | Wziąć FL1 | Brak |
| 23 | worker_tank_valves.prg.st – zawór X (kolektor płukania) | FL1: vX bez krańcówek (in/outEndSensor:=TRUE, ctrl FALSE, 4 s), wyjście FL_Out3.7 i wysyła `ETH_FL1ToFL2_OpenValveX`; FL2: vX startuje/stopuje zboczem z ETH od FL1, ma krańcówki X_Rinse_ValveOpen/Close (FL_BeamIn1.8/1.9), ctrl=MainValveAirPressureSensor, 2.5 s, alarmy RinseValveX_O/C, wyjście FL_Out1.15 | zamierzona? | UWAGA: wygląda na wspólny zawór fizycznie na FL2, sterowany przez FL1 – potwierdzić na schemacie. Jeśli tak: oznaczyć jako zamierzoną (zasób wspólny) i opisać komentarzem w obu | Płukanie kolektora/odpowietrzanie; FL2 ignoruje rozkaz FL1 gdy FL2 nie jest active/manual |
| 24 | worker_tank_valves.prg.st – wcięcie R_TRIG_X_RinseValveO, separator przed Z | Wcięcie/separator | kosmetyka | Wziąć FL1 | Brak |
| 25 | FB_PLC_DOSING.fb.st | Wcięcie `drive.start()` (FL2 poprawne) | kosmetyka | Wcięcie z FL2 do FL1 | Brak |
| 26 | worker_flowmeter FBhandling / errorHandling / manual | Wcięcia, separatory, łamanie linii dla dyszy 11 w FL2 | kosmetyka | Wziąć FL1 (wcięcie nozzleON idx=1 z FL2) | Brak |

### G4.2 Pliki tylko w jednym projekcie

| # | Plik | Różnica (krótko, co robi FL1 vs FL2) | Klasa | Propozycja | Wpływ na działanie |
|---|---|---|---|---|---|
| 1 | **Rotator**: FBs_POU/FB_ROTATOR_MODULE/*, GV/GVL_Rotators, TASK_ROTATOR/* (worker_rotator_machine, Station1/2, RotatorPump, rotatorCamera, pse_rotator, MACHINE_ROTATOR, GVL_RotatorGeneral), MOTIONS/MOTIONS_ROTATOR1-4, MOTIONS_ROTATORS, MOTIONS_SET_ZERO_ROTATOR, MODBUS/ROTATORS/*, TASK_PACKML_ROT/*, WORK/First_RUN (init pomp próżni rotatora) | Tylko FL1; wszystkie wywoływane (POU_Main/Medium/Slow, MOTIONS_MAIN, worker_drives) | zamierzona | Zostawić tylko w FL1 | — |
| 2 | ETH_IP_MC_WORK/USE_VIA_ETH_IP/GVL_MC_ROT.gvl | Wymiana MC↔rotator (SDI, path, vacuum, PackML rotatora) – używane w MOTIONS_ROTATOR*, rotatorStation1 | zamierzona | Zostawić w FL1 | — |
| 3 | MODBUS/MB_SendAlarm/…/tcp_connect_hmi_pdp.act.st | FL1 wysyła po TCP alarmy napędów rotatora (R1…ATV_R3R4) do HMI PDP | zamierzona | Zostawić w FL1 | — |
| 4 | **PSE**: FBs_POU/FB_PSE325_MOTOR/*, FBs_POU/FB_PSE_x3/*, TASK_PSE/worker_pse_motors (+4 akcje) | Tylko FL1 (silniki centrowania fizycznie na FL1, FL2 zleca po sieci); worker_pse_motors wołany z POU_Medium | zamierzona | Zostawić tylko w FL1 | — |
| 5 | TASK/worker_machine.prg.st^/worker_stacklight.meth.st | FL1 steruje kolumną sygnalizacyjną stanem FL1 lub FL2 (wg fl1_production, ETH_FL2ToFL1_State/tankLowLevel); w FL2 PROGRAM FB_STACKLIGHT/worker_stacklight nie jest nigdzie wołany (w FL1 też – przesłonięty metodą) | zamierzona | Zostawić metodę w FL1; usunąć nieużywany PROGRAM worker_stacklight z obu (martwy) | Brak |
| 6 | **ETH/NVL identyfikacja**: GV_ETH_FL1_TO_FL2 / NVL_ETH_FL2_TO_FL1 (FL1), GV_ETH_FL2_TO_FL1 / NVL_ETH_FL1_TO_FL2 (FL2), NVL_ETH_PDP_TO_FL1 / _FL2 | Pary nadawca/odbiorca mają identyczne listy zmiennych i ListIdentifier (37, 47); PDP_TO_FLx identyczne po zmianie nazwy | zamierzona | Zostawić | — |
| 7 | GV_ETH_FL1_TO_PDP vs GV_ETH_FL2_TO_PDP | FL1 dodatkowo: klucze Reset/Unlock ES12–ES14, błędy rotatora do PDP; struktura nazywa się `ETH_FillerToPDP` (FL1) vs `ETH_FLToPDP` (FL2) | zamierzona (+kosmetyka nazwy) | Zostawić zmienne FL1; nazwę struktury ujednolicić (do potwierdzenia po stronie PDP – musi pasować do listy odbiorczej) | UWAGA: zmiana nazwy tylko jeśli NVL po stronie PDP się nie zmieni (lista po pozycji) |
| 8 | GV_ETH_FL1_TO_OUT, NVL_ETH_OUT_TO_FL1 + MACHINE_MES/PACKTAG/MONTERREY/ISATR880002_* (6 struktur) | Wymiana PackTag z Outfeed; żadna zmienna nie jest używana w kodzie (0 odwołań), ale NVL jest aktywna w sieci | martwe | Usunąć z FL1 (razem ze strukturami MONTERREY), chyba że planowana integracja z Outfeed | Mniej ruchu UDP; brak wpływu na logikę |
| 9 | ETH_IP_MC_WORK/USE_VIA_ETH_IP/GVL_MC_Complete.gvl | FL1 czyta z MC bity changeover/completing/complete (IW16) i wystawia w OPC UA (worker_OpcUA); FL2 tego nie ma | rozjazd | Do decyzji: jeśli UA FL2 ma raportować to samo – dodać do FL2 (mapowanie w work_ethIP_mc_in i worker_OpcUA); inaczej zostawić jako „FL1 raportuje linię” | Tylko raportowanie UA |
| 10 | UA_DATA/GVL_UAData_Fl1 vs GVL_UAData_Fl2 | Identyczne poza nazwą FL1/FL2 | zamierzona | Zostawić | — |
| 11 | **PackML nazwy**: TASK_PACKML_FL/worker_Filler_PML_station_ctrl (FL1) vs worker_PML_station_ctrl (FL2); worker_Filler_packTagStCtrl vs worker_packTagStCtrl | Ten sam program, różne nazwy (FL1 ma prefiks bo ma też PackML rotatora) | kosmetyka | Zmienić nazwy w FL2 na FL1 (worker_Filler_*) i poprawić wywołania/nagłówki/trace | Brak (po poprawnej refaktoryzacji) |
| 12 | worker_*PML_station_ctrl – clearing (program główny) | FL1: wyjście z clearing tylko w trybie auto (`AND workMode.auto`), krok 105 czeka do 10 s na clearing/clearingDone, wClearingExitCode (diagnostyka), krok 110 wymaga NOT stopped; FL2: bez tych warunków | rozjazd | Wziąć FL1 | Sekwencja Clearing PackML |
| 13 | …PML_station_ctrl/States/clearing.meth | FL1: Abort rotatora gdy pozycja kamery rotatora ≠ zadana; FL2: kasuje `clearingDone:=FALSE` na starcie | rozjazd (+zamierzona część rotatora) | Wziąć FL1 + sprawdzić czy reset clearingDone z FL2 nie jest poprawką (FL1 ma krok 105 czekający na clearingDone – bez resetu może przejść od razu) | UWAGA: PackML – możliwe zbyt szybkie przejście Clearing |
| 14 | …PML_station_ctrl/States/starting.meth | FL1: w trybie cleaning/venting od razu startingDone (krok 2000), sprawdza traplock na początku, czyści `performanceFiller.main` przy starcie; FL2: traplock w kroku 20, brak obsługi cleaning/venting i czyszczenia statystyk | rozjazd | Wziąć FL1 | Start w trybie mycia/odpowietrzania, statystyki wydajności |
| 15 | …PML_station_ctrl/States/stopping.meth | FL1 ustawia `machine.state.stoping:=TRUE`; FL2 ma dodatkowy krok 10 (pusty) | rozjazd | Wziąć FL1 | Flaga stoping (używana w logice zatrzymania) |
| 16 | …PML_station_ctrl/States/resetting.meth | `ETH_PDPToFl1_SafetyOff` vs `ETH_PDPToFl2_SafetyOff`; wcięcia | zamierzona (+kosmetyka) | Zostawić nazwy; wcięcia z FL1 | — |
| 17 | …PML_station_ctrl/States/completing.meth, krok 1100 (pusty, FL1) | Wcięcia; pusty krok 1100 w FL1 | kosmetyka / martwe | Wcięcia z FL1; pusty krok 1100 usunąć | Brak |
| 18 | …packTagStCtrl/common/abort.act | FL1: abort także przy NOT emergencyDelayed (gdy nie aborted/stopped); FL2: tylko globalAlarm. FL2: przyjmuje abortCmd z FL1 po ETH i odsyła Ack | rozjazd (logika E-stop) + zamierzona (ETH Ack) | Wziąć FL1 dla warunku E-stop; zostawić część ETH_FL1ToFL2_Cmd/Ack w FL2 (FL1 master Start/Stop) | UWAGA safety: FL2 może nie przejść w Aborted po zaniku obwodu bezpieczeństwa |
| 19 | …packTagStCtrl/common/stop.act | FL1: stop od traplocków po filtrze 200 ms (TON_TraplockOff), kasuje xMB_EmptyingTankAutoClean; FL2: bez filtra + dodatkowo F_TRIG_stopTL (stop na zbocze otwarcia traplocka), przyjmuje stopCmd z FL1 | rozjazd | Wziąć FL1 (filtr 200 ms, kasowanie opróżniania); część ETH zostaje w FL2; F_TRIG_stopTL – do decyzji | UWAGA safety: zatrzymanie od otwarcia osłon |
| 20 | …packTagStCtrl/common/reset.act, start.act | FL2: blokada `NOT xResetFromAborted` dla resetu z packTag + Ack do FL1; liczniki diagnostyczne iCheckReset (FL1) / iCntReset, iCntAbort1-4 (FL2) | rozjazd + martwe (liczniki) | Część ETH zostawić w FL2; warunek xResetFromAborted – do decyzji; liczniki diagnostyczne usunąć z obu | Reset z Aborted |
| 21 | TASK_PACKML_FL/FB_PackML/…/common/PackML_Mode_Type.enum (FL2) | Enum niewykorzystywany nigdzie | martwe | Usunąć z FL2 | Brak |
| 22 | SR_Motion.prg.st^/E3D_InOut.act (FL1) | Mapowanie I/O z emulatora 3D (GVL_E3D) gdy `GVL_E3D.EmulationEnabled`; GVL_E3D jest w obu, akcja tylko w FL1 | martwe | Usunąć z FL1 razem z GVL_E3D z obu (emulacja nieużywana na maszynie) albo dodać do FL2 – patrz „Do decyzji” | Brak na produkcji (EmulationEnabled=FALSE) |
| 23 | SR_Motion.prg.st^/FillerToCapper.act (FL2) | Pusta akcja (same separatory), wołana z SR_Motion | martwe | Usunąć z FL2 (i wywołanie) | Brak |
| 24 | worker_TM3_FirmwareRead.prg.st (FL1) | Odczyt wersji firmware modułów TM3 do zmiennych lokalnych, wołany z POU_Slow; wynik nigdzie nie używany | martwe | Usunąć z FL1 (diagnostyka uruchomieniowa) | Brak |
| 25 | TASK_ORDER/worker_order.prg.st (FL2) | Przepisuje liczniki zlecenia na słowa Modbus – nigdzie nie wołany | martwe | Usunąć z FL2 | Brak |
| 26 | DataLogManager + LogFile (FL2) | Konfiguracja logowania do flash, żaden kod nie loguje (brak SEDL w ST) | martwe | Usunąć z FL2 wraz z biblioteką SEDL | Brak |
| 27 | PRESSURE_TANK/WORK_TANK/worker_ethip_params.prg.st (FL2) | Na przycisk HMI (wMBStr_PositionerAll.11–14) zapisuje parametry/tuning Burkertów przez CPX explicit messaging; IP na sztywno .81 (FL1) i .83 (FL2) – FL2 może parametryzować też zawory FL1 | rozjazd | Do decyzji: narzędzie uruchomieniowe – przenieść do FL1 (wzorzec, każda maszyna swoje IP z FL_CPX_1_RemoteAdapter) albo usunąć z FL2 | UWAGA dozowanie: zmienia parametry regulacji pozycjonerów Burkert |
| 28 | Visu_GlobalParams.visual (FL2) | Wizualizacja bez zmiennych (pusty szablon) | martwe | Usunąć z FL2 | Brak |
| 29 | Visu_PSE_Motors.visual (FL2) | Podgląd pozycji silników PSE – fizycznie są na FL1 | martwe | Usunąć z FL2 (ew. przenieść do FL1) | Brak |
| 30 | Visu_Statistics.visual (FL2) | Statystyki dozowania 32 dysz (rHmiDosingActValue, rDoseOverFill…), podlinkowana z Visu_menu | rozjazd | Do decyzji: przydatna diagnostyka – dodać do FL1 albo usunąć z FL2 (wtedy też Standard64/VisuDialogs/VisuElemBase) | Brak na produkcję (tylko webvisu/target visu) |
| 31 | **Trace**: FL1 48 plików (24 tylko w FL1), FL2 42 (19 tylko w FL2) – np. TraceRotator*, Trace_PSE_L, TraceNozzle20, Trace_PLC_Overload, Trace_venitngTest, Trace_NVL/TraceNVL (duplikaty) | Robocze trace z uruchomienia, różne w obu | martwe | **Polityka:** usunąć wszystkie trace z obu projektów (są ładowane do sterownika i zajmują pamięć/CPU gdy aktywne); w razie potrzeby tworzyć lokalnie, nie commitować. Ew. wspólny minimalny zestaw 3 trace (dozowanie, oś P/Y, Burkert) identyczny w FL1/FL2 | Mniej obciążenia sterownika, mniejszy diff |

### Do decyzji

- **G4.1 #23 zawór X (kolektor płukania)** – kod sugeruje, że zawór z krańcówkami jest podłączony do FL2, a FL1 tylko zleca go po ETH; jednocześnie FL1 steruje własnym wyjściem FL_Out3.7. Potwierdzić na schemacie, co jest pod FL_Out3.7 w FL1, i czy zawór X ma być zasobem wspólnym (jeśli tak – dopisać do listy różnic zamierzonych, wtedy masterem jest FL2, nie FL1).
- **G4.2 #13 clearingDone** – FL2 kasuje `clearingDone` na starcie Clearing, FL1 nie, a jednocześnie FL1 w kroku 105 czeka na `clearingDone`; reset z FL2 może być brakującą poprawką dla FL1.
- **G4.2 #18/#19 abort i stop (safety)** – FL1 robi Abort przy zaniku emergencyDelayed i filtruje traplock 200 ms; FL2 ma F_TRIG_stopTL. Domyślnie FL1, ale F_TRIG_stopTL może być celowym dodatkiem – sprawdzić z procesem/safety.
- **G4.2 #20 xResetFromAborted** – blokada resetu z packTag po Aborted tylko w FL2; nie wiadomo czy to poprawka (FL2) czy pozostałość.
- **G4.2 #27 worker_ethip_params** – narzędzie potrzebne, ale z FL2 może pisać do zaworów FL1 (IP na sztywno). Decyzja: przenieść do FL1/obu z IP własnego CPX czy usunąć.
- **G4.2 #9 GVL_MC_Complete / OPC UA** – czy UA FL2 ma raportować changeover/complete tak samo jak FL1.
- **G4.2 #22 E3D / #30 Visu_Statistics** – narzędzia (emulacja, wizualizacja) bez wpływu na proces; decyzja czy utrzymywać je w obu projektach czy usunąć.
- **G4.1 #11 biblioteki TM5/SystemConfigurationItf w FL2** – prawdopodobnie dodane automatycznie przez ME; usunięcie może wrócić przy kolejnym otwarciu projektu.
