# Zmiany HMI – rejestr

Jeden plik ze wszystkim, co zmieniło się w HMI albo co trzeba w nim uzupełnić po zmianach w PLC. Każda zmiana PLC, która dotyka HMI (nowy rejestr, alarm, ostrzeżenie, zmiana znaczenia lub zakresu, usunięty parametr), trafia tutaj.

Pliki HMI są w osobnym repozytorium `config/` (`menu.xml`, `translations.xml`, `alarms.xml`, `comm.xml`, receptury w `def.sqlite`). Zmiany w `config/` wprowadza i commituje użytkownik.

**Adresacja w `menu.xml`.** Format to `[w:[WĘZEŁ]4000xx]`, gdzie `4000xx = 400001 + numer %MW − offset węzła` (`comm.xml`, `GlobalOffset`):
- węzeł `FL1`/`FL2`: offset 0, np. %MW115 → `[FL1]400116`;
- węzeł `PTANK1`/`PTANK2`: offset 3000, np. %MW3110 → `[PTANK1]400111`;
- węzeł `DOS1`/`DOS2`/`CPU`: offset 6000.

**Statusy:**
- **do zrobienia** – brak w HMI;
- **w config (niezacommitowane)** – wpis jest w `config/`, ale niezacommitowany;
- **gotowe** – zacommitowane w `config/`;
- **czeka** – zależy od decyzji.

## Zbiorcze uzupełnienie plików XML (28.12.2026)

Wszystkie zaległe zmiany z tego rejestru są wpisane do `HMI config/` (niezacommitowane). Ukryte wpisy mają `Active="false"`, więc łatwo je przywrócić.

| Plik | Dodane / zmienione | Ukryte lub usunięte |
|---|---|---|
| `menu.xml` | FIL-60: `FLn.MECH.BURKERT.INIT.DOSE`, `MAIN.DOSE`, `POS.DIFF` (Id jak w CL100). FIL-50: `…EMPTYING.SECTION.TIME`, `…DRAIN.AFTER.CIP.TIME`, nowe nazwy czasów opróżniania jedną wylewką, mycia sekcji kolektora i zaworu A. FIL-54: tryb zera i „Set 0” (wszystkie, L, M, R). J1 → J. | Ukryte: zawory H, I, J2, X, parametry odpowietrzania 400482, 400483, 400485, 400488, oil flush, „Air pressure dropping valve opening level”. Usunięte: `FL1.MECH.CENTR.PSE.SAFEPOS`. |
| `mechsettings.xml` | FIL-54: 5 przycisków ustawiania zera. FIL-30a: konfiguracja i strojenie Bürkertów FL1 na `[FL1]400067`, 16384 i 8192. | Usunięte: przyciski pojemnika, `MAIN.VALVE`, `PTANK.SPRAYBALL.VALVE`, `CENTR.PSE.SAFEPOS`. |
| `alarms.xml` | Alarmy 44, 45: J1 → J. | Ukryte: `PTANKn.ALARM.20, 21, 52, 53, 56–59`, `FLn.ALARM.150`. |
| `fun.xml` | – | Usunięte okno „Container empty”. |
| `translations.xml` | Opisy EN / PL i nazwy PL nowych oraz zmienionych wpisów. | Teksty `CENTR.PSE.SAFEPOS`. |

Sprawdzone skryptem: poprawność XML, tłumaczenia wszystkich nowych Id, każdy przycisk z menu ma wpis w `mechsettings.xml`, adresy FL i PTANK aktywnych wpisów istnieją w PLC. Wyjątki, sprzed naszych zmian: `400047` (bariera centrownika), `400508` (stan centrownika, „Purge ready”, „Purge request”), `400949` (`PARAM.FILLING.PLC`). Pliki nie były jeszcze uruchomione w UniTouch.

Do zrobienia przez użytkownika:
- commit w repozytorium `HMI config`;
- skopiowanie baz receptur na panel: 18 nowych parametrów jest dodanych 28.12.2026 w `def.sqlite` i `L7_fl.sqlite` z wartościami domyślnymi. Kolumny, których brakuje w bazie, UniTouch dodaje sam przy starcie;
- mniejsza wartość „Time of emptying the tank by one nozzle” w recepturach: 30 s × 32 wylewki = 16 min.

## 1. Parametry (rejestry)

| Zadanie | Zmienna PLC (FL1 = FL2) | %MW | Adres w `menu.xml` (FL1 / FL2) | Status HMI | Opis / propozycja wpisu |
|---|---|---|---|---|---|
| FIL-05 | `wMB_NozzleSafeDownPos` | %MW115 | `[FL1]400116` / `[FL2]400116` | w config (niezacommitowane) | `*.MECH.NOZZLE.POS.SAFE.BEFORE.CENTRING`, „Filling pipes safe position before centring is closed”, 0 = wył. |
| FIL-06 | `wMB_NozzleDosingTriggerPos` | %MW128 | `[FL1]400129` / `[FL2]400129` | w config (niezacommitowane) | `*.MECH.NOZZLE.POS.DOSING.START.LOWERING`, „Filling pipes position to start dosing (during lowering)”, 0 = wył. |
| FIL-08 | `wMB_NozzleReleaseCarrierPos` | %MW130 | `[FL1]400131` / `[FL2]400131` | w config (niezacommitowane) | `*.MECH.NOZZLE.POS.RELEASE.CARRIER`, „Filling pipes position to release the carrier (going up)”, 0 = wył. |
| FIL-50 | `wMB_AutoClean_DrainTime` | %MW3110 | `[PTANK1]400111` / `[PTANK2]400111` | w config 28.12.2026 (niezacommitowane) | Czas drenu po `CIP_End` [s], 0 = 30 s (szczegóły pod tabelą). |
| FIL-60 | `wMB_TotalDosePercentageLowFlow` | %MW422 | `[FL1]400423` / `[FL2]400423` | w config 28.12.2026 (niezacommitowane) | Początek zakresu „high flow” Bürkerta, 0,1 % dawki (np. 200 = 20 %). Te same adresy co w CL100. |
| FIL-60 | `wMB_TotalDosePercentageHighFlow` | %MW423 | `[FL1]400424` / `[FL2]400424` | w config 28.12.2026 (niezacommitowane) | Koniec zakresu „high flow”, 0,1 % dawki (np. 800 = 80 %). Musi być większy od początku. |
| FIL-60 | `wMB_BurkertHighFlowOffset` | %MW424 | `[FL1]400425` / `[FL2]400425` | w config 28.12.2026 (niezacommitowane) | O ile Bürkert jest bardziej otwarty w zakresie, 0,1 % skoku (np. 50 = 5 %), 0 = funkcja wyłączona. %MW422 zajmował wcześniej nieużywany `wMB_ServoPush_DelayFwd`. |
| FIL-50 | `wMB_TankClean_EmptyingSectionTime` | %MW3111 | `[PTANK1]400112` / `[PTANK2]400112` | w config 28.12.2026 (niezacommitowane) | Opróżnianie: czas jednej sekcji kolektora (N+O, N+P, N+R, N+S) [s], 0 = 5 s. Propozycja: `Id="FL1.MECH.PARAM.AUTO.CLEAN.TANK.EMPTYING.SECTION.TIME"`, „Time of emptying one manifold section”, 0–600 s, ValueDef 5, menu obok „Time of emptying the tank by nozzles”. |
| – | `wMB_TankClean_EmptyingDrainTime` | %MW3112 | `[PTANK1]400113` / `[PTANK2]400113` | w config 29.12.2026 (niezacommitowane) | Opróżnianie: czas spustu przez F przy otwartym A, bez ciśnienia w zbiorniku [s], 0 = etap pominięty (wcześniej stałe 30 s). `*.MECH.PARAM.AUTO.CLEAN.TANK.EMPTYING.DRAIN.TIME`, „Time of draining through the drain valve F (without pressure)”, 0–600 s, ValueDef 30. |
| FIL-50 | `rCipSplitBypass`, `rCipSplitTank` (VAR w `worker_autoCleaning`) | – | – | czeka | Podział czasu etapu CIP: przyłącze 30 %, zbiornik 30 %, dysze reszta. Na razie stałe w PLC; do HMI potrzebne dwa nowe rejestry. |

**Propozycja wpisu dla `wMB_AutoClean_DrainTime`** (menu „Automatic cleaning procedure”):
- `Id="FL1.MECH.PARAM.AUTO.CLEAN.DRAIN.AFTER.CIP.TIME"`;
- `Name="Drain time after CIP end"`, `Unit="s"`, `Type="unsigned int"`;
- `ValueMin="0"`, `ValueMax="600"`, `ValueDelta="1"`, `ValueDef="30"`;
- dla FL2 analogicznie: `FL2.…` i `[PTANK2]400111`;
- dodać tłumaczenie w `translations.xml`.

## 2. Usunięte / zmienione znaczenie

| Zadanie | Co | Wpływ na HMI |
|---|---|---|
| FIL-50 | Usunięty Flush z `worker_autoCleaning` (zostaje tylko CIP) | Brak wpisów menu. `FL_CIP_signals.1` (`RequestToFlush`) w `MB_REFRESH_Tank` jest jeszcze wysyłany; do usunięcia razem z ręcznymi workerami mycia. |
| FIL-50 | Usunięte kroki autoCleaning 500–505 (WAIT_TIME_END, COMM_DELAY, CHECK_TIME_REMAINING, CHECK_PROCESS_STATE) | `machine.state.autocleaning_step` nie przyjmie już tych wartości. W `config/` nie znaleziono tekstów kroków, więc nic do zmiany. |
| FIL-50 | Etapy mycia liczone przez filler z czasu etapu CIP | Brak zmian w menu. |
| FIL-50 | Oil flush zostaje, ale nieobsługiwany (opcja) | Menu oil flush jest nieaktywne; bez zmian. |
| FIL-50 | Opróżnianie przez dysze: dysze pojedynczo zamiast wszystkich naraz | `wMB_TankClean_EmptyingNozzleTime` (%MW3144, `[PTANK1]400145` / `[PTANK2]400145`, „Time of emptying the tank by nozzles”, domyślnie 30 s) to teraz czas **jednej** dyszy. Przy 32 dyszach całość trwa 32 × ten czas, więc trzeba zmniejszyć wartość i zmienić nazwę, np. „Time of emptying by one nozzle”. |
| FIL-50 | Mycie kolektora (N + O, P, R, S) przeniesione z connectionCleaning do nozzlesCleaning | `wMB_ManifoldCleaningTime` (%MW475, `[FL1]400476` / `[FL2]400476`, „Time of manifold cleaning”, menu mycia dysz) działa teraz jako czas mycia **jednej** sekcji, sekcje myte raz po kolei. Wcześniej ten parametr nie miał wpływu, bo kroki były martwe. Do rozważenia nowa nazwa w HMI, np. „Time of manifold section cleaning (N+O, N+P, N+R, N+S)”. |
| – | `WORK_TANK_AUTO`: tryb zbiornika 2 „Keep level” (`wMB_TankPressure_Mode` = 2) | Wcześniej działał jak tryb 1 (poziom i ciśnienie). Teraz tylko regulacja poziomu (`tankVolume`), bez regulacji ciśnienia; ciśnienie w zbiorniku zrzucane na starcie (`releasePressure`). Opis wyboru trybu w HMI bez zmian. |

## 3. Alarmy i ostrzeżenia

| Zadanie | Co | Status HMI | Uwagi |
|---|---|---|---|
| FIL-52 | Ostrzeżenia (Warning) w tej samej strukturze co alarmy, z bitem kasującym | zrobione w PLC (21.12.2026), config HMI gotowy, niezacommitowany | `Type="WARN"`, `[FLn]401013` / `409013`; szczegóły w sekcji FIL-52 niżej. |

## 4. Czeka na decyzje (wpływ na HMI)

| Zadanie | Temat |
|---|---|
| FIL-47a K1 | Korekty dysz: w recepturze czy globalnie na filler. Zmienia `def.sqlite` i `menu.xml`. |
| FIL-47a K7 | Kolizja adresu `PARAM.NOZZLES.NUMBER.BEFORE.CPU` i `PARAM.1ST.CYCLE.DOSE.DEFF` (obie na `[DOS]400155`). |
| FIL-47a | Parametry klasy „usunąć” / „stała”: wpisy menu i kolumny `def.sqlite` do usunięcia po akceptacji. |

## FIL-50b: zatrzymanie mycia bez rozlewania (16.12.2026)

- Nowe kroki do opisów kroków na HMI, jeśli HMI je wyświetla:
  - `E_NozzlesCleaningStep.COLLECTOR_RELEASE` = 1005;
  - `E_TankEmptyingStep.COLLECTOR_RELEASE` = 1005;
  - `E_AutoCleaningStep.ERROR_COLLECTOR_RELEASE` = 5010.
- Czas odciążania kolektora (10 s) jest stały. Jeśli ma być ustawiany z HMI, trzeba dodać rejestr.

## FIL-50c: komunikacja ze stacją CIP (16.12.2026)

- `CIP_CommOk` (GV_CIP_Signals) mówi, czy jest komunikacja ze stacją CIP. Na razie nie ma go na HMI.
- Do rozważenia: ostrzeżenie „Brak komunikacji ze stacją CIP” i lampka stanu na ekranie mycia. Kandydat nr 1 w `FIL-52_spis_alarmow.md`, sekcja 1a.

## Przedmuch: dmuchanie przez H, I, T, D (16.12.2026)

- Nowe kroki `E_NozzlesBlowingStep`, do opisów kroków na HMI, jeśli HMI je wyświetla:
  - `INLET_BLOW_OPEN` = 40;
  - `INLET_BLOW` = 50;
  - `INLET_BLOW_CLOSE` = 60.
- Czas 30 s (`timInletBlow`) jest stały. Jeśli ma być ustawiany z HMI, trzeba dodać rejestr.

## Przedmuch: liczba cykli dysz zgodna z HMI (17.12.2026)

- Parametr „Number of blowing nozzles cycle repeatings” (`wMB_BlowingReapeatCycle`, PTANK1 400139) daje teraz dokładnie tyle cykli przedmuchu dysz, ile jest ustawione (minimum 1). Wcześniej dawał o jeden mniej. Przy recepturze 55 (2) dysze są przedmuchiwane 2 razy zamiast 1, więc przedmuch trwa o ok. 32 s dłużej.

## Mycie wlotu: czas mycia zaworu A z wMB_TankDrainTime (17.12.2026)

- Parametr „Time of cleaning manifold drains (O,P,R,S)” (`wMB_TankDrainTime`, FL1/FL2 400475) ustawia teraz czas kroku `CLEAN_INLET` (220) w `FB_CLEAN_CONNECTION`: CIP płynie przez A do zbiornika i spustem F. Wcześniej ten krok używał czasu mycia odpływów D, F (PTANK1 400130).
- Do zmiany na HMI: opis parametru, np. „Time of cleaning main inlet valve (A)”, bo sekcje O, P, R, S myje teraz mycie dysz z własnym czasem (400476).

## Odpowietrzanie: porządki w FB_AUTO_VENTING (17.12.2026)

- Odpowietrzanie zawsze idzie dawką. Usunięte z PLC parametry, które przestały działać. Do ukrycia lub usunięcia na ekranie odpowietrzania FL1 i FL2:
  - „Nozzles grouping” (`wMB_AutoVentNozzleGroup`, 400485);
  - „Time of venting for each nozzle” (`wMB_AutoVentNozlleOpen`, 400488);
  - „Time of pause in rinsing” (`wMB_AutoVentRinseOff`, 400483);
  - „Time of opening O,P,R,S valves” / „Time of rinsing” (`wMB_AutoVentRinseOn`, 400482). Działał tylko w usuniętych trybach czasowych.
- Tolerancja na brak poziomu niskiego albo Purge ready podczas dozowania dawki to teraz stała 6 s w FB (wcześniej parametr 400488, w recepturach 6,00 s).
- Alarm „No flow during venting” (`xMBErr_NoFlowDuringVenting`, słowo błędów 8, bit 9) teraz może wystąpić: otwarta dysza poniżej dawki bez impulsów przepływomierza przez 10 s, gdy jest Purge ready, poziom niski i otwarte J1, J2. Odpowietrzanie kończy się wtedy przez END. Do sprawdzenia, czy tekst alarmu jest na HMI.
- Usunięte kroki `E_VentingStep` (jeśli HMI wyświetla opis kroku): 10, 20, 30, 130, 200, 210, 220, 230, 300, 310, 320, 330, 340, 360, 370, 810, 820, 830, 840. Pozostałe numery bez zmian.

## Digital twin: maska alarmów w symulacji (gałąź twin-simulation, 18.12.2026)

- `worker_twinAlarmMask` (FL1, `TWIN_TEST`) zeruje wybrane bity słów alarmów `wMBErr0..9` i `g_W_Tank_MBErr0..4` przed `ALARMS` / `ALARMS_TANK`. Działa tylko, gdy `twin_xAlarmMask = TRUE`; ustawia to panel „PLC na żywo” w symulatorze produkcji przez most ME.
- Gdy maska jest włączona, zamaskowane alarmy nie są widoczne na HMI. Domyślnie maska jest wyłączona, a na prawdziwym sterowniku nikt jej nie ustawia, więc w HMI nie trzeba nic zmieniać.

## FIL-54: ustawianie zera napędów PSE centrownika (21.12.2026, FL1)

Nowy tryb „ustawianie zera”, tylko w trybie ręcznym (Mechanical settings) i gdy maszyna nie pracuje. W trybie dolny limit napędów jest obniżony o 20 mm (`rCentrZeroMargin`) w PLC i w napędzie (Par. 38). Dzięki temu istniejące przyciski Up/Down (400490) zjeżdżają poniżej obecnego zera. „Ustaw 0” zapisuje bieżącą pozycję jako 0 i zapisuje do EEPROM napędu. Po wyjściu z trybu limity 0..250 mm wracają do napędów.

**Nowe rejestry (FL1, w config 28.12.2026, niezacommitowane):**

| Zmienna PLC | %MW | Adres | Znaczenie |
|---|---|---|---|
| `wMBRun_CentrZero` | %MW498 | `[FL1]400499` | ustaw (PLC kasuje bit): bit 0 = tryb wł., bit 1 = zero L+M+R (tryb kończy się sam po udanym zerowaniu), bit 2/3/4 = zero L/M/R (tryb zostaje) |
| `wMBStop_CentrZero` | %MW499 | `[FL1]400500` | kasuj: bit 0 = tryb wył. |
| `wMB_StateCentrZero` | %MW1283 | `[FL1]401284` | status: bit 0 = tryb aktywny, bit 1/2/3 = napęd L/M/R zbazowany, bit 4 = zerowanie w toku |

**Propozycja wpisów w `mechsettings.xml`** (obok `FL1.MECH.CENTR.*.PSE.*`):
- `FL1.MECH.CENTR.PSE.ZERO.MODE`: `Type="MECH.BIN"`, OnButton „On”, OffButton „Off”, `StatusReg="[b:[FL1]401284.0]"`, `SetReg="[w:[FL1]400499]" SetVal="1"`, `ClearReg="[w:[FL1]400500]" ClearVal="1"`, `Confirm="True"`, np. „Zero setting mode: the drives can be moved below the current zero. Continue?”;
- `FL1.MECH.CENTR.PSE.ZERO.SET` (wszystkie trzy): `Type="MECH.BIN"`, OnButton „Set 0”, `SetReg="[w:[FL1]400499]" SetVal="2"`, `Confirm="True"`, np. „Set the actual position of all centring drives as 0?”;
- `FL1.MECH.CENTR.L/M/R.PSE.ZERO.SET`: jak wyżej, `SetVal="4"` / `"8"` / `"16"`, status zbazowania `[b:[FL1]401284.1]` / `.2` / `.3`.

**Zmiana znaczenia:** pozycje aktualne centrownika `wMB_ActPosFillerCentr*_PSE` (%MW1240–1243, `[FL1]401241`–`401244`) mają teraz rozdzielczość 0,1 mm (wcześniej pełne mm × 10) i są ze znakiem (INT). W HMI muszą być typu „signed int” z jednym miejscem po przecinku, żeby w trybie zera pokazać wartości ujemne.

## FIL-55: sygnały CIP w wizualizacji zbiornika (21.12.2026, FL1 = FL2)

Rejestry `GV_Tank_MB_State_Outfeed_visu` wypełniane w `MB_REFRESH_Tank`:
- `FL_CIP_remaining_time` (%MW19011) i `FL_CIP_total_stage_time` (%MW19014): zawsze czasy CIP (`TimeRemainingInCIP`, `TotalCIPStageTime`). Wcześniej przełączane flagą `CIP_Flush` z `RequestToCIP`/`RequestToFlush`; bez `RequestToCIP` pokazywały czasy Flush, czyli 0.
- `FL_CIP_actual_stage` (%MW19012) i `FL_CIP_actual_state` (%MW19015): zawsze 0 – pola `CurrentCIPStage` i `CIPProcessState` usunięte. Do usunięcia z wizualizacji.
- `FL_CIP_signals` (%MW19013): bit 2 = CIP in progress (bez zmian), **nowy bit 6 = CIP End**. Bity 0 (RequestToCIP), 1 (RequestToFlush), 3 (FlushInProgress), 4 i 5 (oil flush ready / in progress) zawsze 0 – do usunięcia z wizualizacji.

## FIL-55: usunięty oil flush (21.12.2026, FL1 = FL2)

Funkcja oil flush jest usunięta z PLC: `FB_OIL_FLUSH`, `worker_tank_oilFlush`, `machine.oilFlushing`. Na HMI trzeba usunąć ekran / przyciski oil flush. Rejestry, które przestały działać:
- 40081 bit 6 (`wMBRun_Cleaning.6`) i 40082 bit 6 (`wMBStop_Cleaning.6`): start / stop oil flush, bez reakcji.
- 40045 bit 14 (`wMB_StateCleaning`, oil flush w toku): zawsze 0.
- 41012 bit 6 (`wMBErr9`, alarm timeout oil flush): zawsze 0.
- %MW123 (40124, `wMB_OilFlush_Volume`), %MW129 (40130, `wMB_HoldOilFlushTime`), %MW3159 (43160, `wMB_OilFlushingSetPointPressureMeasureBuffertank`): zmienne usunięte, rejestry wolne.
- %MW19016 (`FL_OilFlush_HoldTimer`, wizualizacja zbiornika): zmienna usunięta, rejestr wolny.

## FIL-56: dreny osobne, bez blokad między fillerami, bez zaworu X (21.12.2026, FL1 = FL2)

Zawór X (kolektor płukania) jest usunięty z PLC. Na HMI trzeba usunąć przycisk i wskazanie zaworu X oraz alarmy X. Rejestry, które przestały działać:
- 403070 bit 12 (`wMBRun_BufferValves.12`) i 403071 bit 12 (`wMBStop_BufferValves.12`): otwórz / zamknij zawór X, bez reakcji.
- 403033 bit 12 (`wMB_TankStateRinseValves`, zawór X otwarty): zawsze 0.
- 403004 bity 4 i 5 (`g_W_Tank_MBErr1`, alarmy otwarcia / zamknięcia zaworu X): zawsze 0. Kasowanie bitów 4 i 5 z HMI nadal działa.

Start produkcji, opróżniania i odpowietrzania nie jest już blokowany, gdy drugi filler myje albo odpowietrza (`ClnVentActive` usunięte). HMI nie musi o tym informować.

## FIL-58 cz. 1: zawory K, J, zawór wejściowy pompy, D_TankDirectInput (21.12.2026, FL1 = FL2)

- **Zawór wejściowy pompy (`inputValve`, „Main valve”)** jest usunięty (nie miał wyjścia ani krańcówek). Na HMI trzeba usunąć przycisk i wskazanie:
  - 40057 bit 11 i 40058 bit 11 (`wMBRun/wMBStop_NozzleAxis.11`): otwórz / zamknij zawór, bez reakcji;
  - 40009 bit 13 (`xMB_MainValve1`, zawór otwarty): zawsze 0.
- **Zawór J (`vJ_CleaningManifoldValve`)** jest usunięty. Nie miał sterowania z HMI ani własnych alarmów. Jego błąd krańcówek ustawiał przez pomyłkę alarmy zaworu J1, więc alarmy J1 pochodzą teraz tylko z J1.
- **Zawór K w FL1** ma teraz wyjście `qwModule_12_QW0.5`, tak jak w FL2. Na HMI nic się nie zmienia (wskazanie K: 403042 bit 7, `wMB_TankStateValves`).
- `vD_tankDirectInput`, `D_TankDirectInput` i `RefillPneumaticPump` są usunięte (nieużywane, bez wyjść). Bez wpływu na HMI.

## FIL-63: usunięte zawory H i I, jeden zawór J zamiast J1 i J2 (21.12.2026, FL1 = FL2)

> **Aktualizacja 29.12.2026:** zawór J2 wrócił. Obowiązuje rozdział „Zawory J1 i J2 z powrotem”. Usunięte są nadal tylko H i I.

Zawory H i I (kule myjące) nie istnieją na maszynie. Kule zasila bezpośrednio zawór T. Zamiast zaworów J1 i J2 jest jeden zawór J (`vJ_collectorDrainValve`), podłączony do wyjścia i krańcówek dawnego J1. Na HMI trzeba usunąć te przyciski, wskazania i alarmy, które od teraz nic nie robią:

- **Przyciski bez reakcji** (otwórz / zamknij):
  - 403072 / 403073 (`wMBRun/wMBStop_TankValves`): bit 2 (I), bit 6 (H), bit 12 (J2);
  - 403070 / 403071 (`wMBRun/wMBStop_BufferValves`): bit 5 („Sanitation sprayball”, H);
  - 403076 / 403077 (`wMBRun/wMBStop_TankAuxValves`): bit 2 („Washing pear valve”, H).
- **Wskazania zawsze 0:**
  - 403042 (`wMB_TankStateValves`): bit 2 (I), bit 6 (H), bit 12 (J2);
  - 403014 (`wMB_TankStateAuxValves`): bit 9 (washing pear valve, H).
- **Alarmy, które nie wystąpią** (403006, `g_W_Tank_MBErr3`):
  - bity 4/5 (ALARM.52/53, J2);
  - bity 8/9 (ALARM.56/57, H);
  - bity 10/11 (ALARM.58/59, I).

  Teksty tych alarmów w `AlarmsTank_403006` / `worker_alrArray` zostały bez zmian.
- **Zawór J na HMI:** przejmuje przyciski, wskazania i alarmy J1 bez zmiany adresów:
  - przyciski 403072/403073 bit 11;
  - wskazanie 403042 bit 11;
  - przycisk „Collector drain” 403070/403071 bit 9;
  - alarmy 403005 bity 12/13 (ALARM.44/45, tekst nadal „J1”).

  Do zmiany na HMI są tylko etykiety: „J1” → „J”.
- **Wizualizacja PLC `Visu_PID_Tank`:** elementy zaworów H, I i J2 straciły zmienną (puste pole koloru). Można je usunąć w ME.
- **Wolne IO:**
  - FL1: wyjścia `FL_Out2.11`, `FL_Out2.12` (H, I) i `FL_Out3.4` (J2), wejścia `FL_Center2.2/2.3` (J2);
  - FL2: wyjścia `FL_Out1.3`, `FL_Out1.4` (H, I) i `FL_Out1.12` (J2), wejścia `FL_Valves.2/3` (J2);
  - obie linie: wejścia `iwModule_11_IW0.4–0.7` (krańcówki H, I).

## FIL-60: zmiana pozycji Bürkerta w trakcie dozowania (z CL100) (21.12.2026, FL1 = FL2)

Gdy licznik przepływomierza jest między `LowFlow` a `HighFlow` zadanej dawki, Bürkert danej dyszy otwiera się dodatkowo o `HighFlowOffset`. Poza tym zakresem i po zamknięciu zaworu dyszy offset wraca do 0. Trzy parametry są opisane w tabeli na górze (400423–400425, te same adresy co w CL100). Przy wartościach 0 zachowanie jest jak dotąd.

Różnice względem CL100:
- Offset nie jest dopisywany do `correctionValves`, tylko trzymany osobno (`nozzleDosing[n].state.rPosValveOffset`) i dodawany do `workPosition` w `worker_positioner_valves`. Automatyczna korekcja go nie „uczy” i nie kasuje, a przy wyłączonej korekcji (`ClearCorrection` w każdym cyklu) funkcja nadal działa.
- Offset jest liczony ze stanu, a nie ze zboczy. Nie zostaje na stałe, gdy dawka skończy się przed końcem zakresu albo dozowanie zostanie przerwane. Po przerwaniu (STOP) offset jest tylko zerowany, bez `setPosition`, bo Bürkert mógł zostać zamknięty przez obsługę błędów.

## FIL-52: ostrzeżenia (Warning) zamiast alarmów (21.12.2026, FL1 = FL2)

Sześć bitów przeniesiono ze słów alarmowych do nowego słowa ostrzeżeń `wMBWarn0` (%MW1012 → `[FL1]401013` / `[FL2]401013`). Kasowanie: `wWarn0_CLR` (%MW9012 → `[FL1]409013` / `[FL2]409013`), wartość = maska bitu. Ostrzeżenie jest zatrzaskiwane jak alarm (kasuje je bit kasowania, KeyReset i auto-kasowanie), ale **nie** ustawia `xMBErr_FAULT` / `globalAlarm`: maszyna pracuje dalej. Na starych adresach bity są teraz zawsze 0.

| Bit `401013` | Zmienna PLC | Stary adres alarmu (do usunięcia / zmiany) | Tekst | ClearVal |
|---|---|---|---|---|
| .0 | `xMBErr_TampTime` | `401003.6` (ALARM.6) | Maximal dosing time exceeded | 1 |
| .1 | `xMBErr_DosingCycle` | `401004.10` (ALARM.26) | Nozzles cycle time exceeded | 2 |
| .2 | `xMBErr_FestoCPX` | `401012.3` (ALARM.147) | Festo CPX 380A1 sensors-valves error | 4 |
| .3 | `xMBErr_FestoCPX_Burkert1` | `401012.4` (ALARM.148) | Festo CPX 392A1 Burkert 1-16 error | 8 |
| .4 | `xMBErr_FestoCPX_Burkert2` | `401012.5` (ALARM.149) | Festo CPX 392A2 Burkert 17-32 error | 16 |
| .5 | `xTank_MBErr_TempOvr` | `[PTANKn]400003.2` (PTANKn.ALARM.2) | Temperature too high | 32 |

Status HMI: **w config (niezacommitowane)**, 21.12.2026. Przegląd 21.12.2026: XML poprawny, adresy i `ClearVal` zgodne z PLC, stare wpisy FL1/FL2/PTANK1/PTANK2 `Active="false"`, tłumaczenia kompletne.
- Replika HMI w symulatorze produkcji (gałąź twin-simulation) pokazuje ostrzeżenia osobno (lampka „Ostrzeżenie”, pomarańczowy licznik na zakładce Alarmy, lista z przyciskiem Kasuj).
- Kandydaci na kolejne ostrzeżenia: `FIL-52_spis_alarmow.md`, sekcja 1a.
- `alarms.xml`: wpisy `Type="WARN"` `FL1.WARN.0..5` i `FL2.WARN.0..5` (za `FLn.ALARM.159`), `StatusReg="[b:[FLn]401013.x]"`, `ClearReg="[w:[FLn]409013]"`, teksty i `DynamicTextMode` skopiowane ze starych wpisów. Stare wpisy (`FLn.ALARM.6/26/147/148/149`, `PTANKn.ALARM.2`) mają `Active="false"`.
- `translations.xml`: dla nowych Id skopiowane wpisy starych alarmów (en Description, pl Name, pl Description).
- `comm.xml` bez zmian: węzeł FL czyta blok od %MW1000, długość 90, więc %MW1012 jest w zakresie.

Skutek dla MC: błąd dozowania jednej dyszy (czas dozowania, brak impulsów przepływomierza, błąd korekcji) albo przekroczony czas cyklu nie zatrzymuje już maszyny. Cykl kończy się normalnie, a dysze z błędem i niedokończone dostają `ProductOk = NOT_OK`.

## FIL-68: wykrywanie wycieków z zamkniętych dysz (22.12.2026, FL1 = FL2)

Blok liczy impulsy przepływomierza od końca dozowania do początku następnego (także w trakcie cyklu fillera). Działa, gdy „Leak detection” (`400100.15`) = On.

| Co | Adres | Status HMI | Opis |
|---|---|---|---|
| Ostrzeżenie „mały wyciek” (`xMBErr_LeakSmall`) | `[FLn]401013.6`, kasowanie `[FLn]409013`, ClearVal 64 | zrobione 22.12.2026 | `alarms.xml`: `Type="WARN"`, `Id="FLn.WARN.6"`, opisy EN/PL w `translations.xml`. Maszyna pracuje dalej. |
| Alarm 146 (`xMBErr_LeakDetection`) | `[FLn]401012.2`, bez zmian adresu | bez zmian | Duży wyciek: alarm, zamknięty Bürkert dyszy i zawór N, zrzut ciśnienia. |
| Numer cieknącej dyszy (`wMB_LeakNozzleNR`) | %MW1013, `[FLn]401014` | zrobione 22.12.2026 | `menu.xml`: „Leaking nozzle” (`FLn.MECH.LEAK.NOZZLE.CNT`, tylko odczyt), Filler n > Dosing, pod „Leak detection error”. 1–32, 0 = brak. Pierwsza wykryta dysza; zeruje się po skasowaniu alarmu i ostrzeżenia. |
| „Leak detection error” (`PARAM.LEAK.ERROR`) | `[FLn]400100.14`, bez zmian adresu | opis zmieniony 22.12.2026 | Wcześniej bez działania. Off: mały wyciek = ostrzeżenie. On: mały wyciek = alarm 146 i zamknięcie zaworów. |

- `comm.xml` bez zmian: %MW1013 mieści się w bloku od %MW1000 (długość 90).
- Progi startowe są w `worker_flowmeter` (nie w HMI): `rLeakFlow` = 200 imp. w 1 s (duży), `rLeakLevel` = 50 imp. od zamknięcia dyszy (mały), 1 imp. = 0,1 g. Do sprawdzenia i poprawienia po pomiarach na maszynie.
- Ściskanie produktu, powietrza i węży po zamknięciu dyszy też daje impulsy. Dlatego pomiar rusza po `timLeakDelay` (1 s), tylko gdy N jest otwarty i ciśnienie w zbiorniku jest w tolerancji od `timLeakPressure` (3 s). Przepływ, który zanika (okno poniżej 3/4 największego), nie jest liczony jako mały wyciek.
- Kontrola braku impulsów przy dozowaniu działa od teraz (wcześniej timer nigdy nie startował): 500 ms bez impulsu przy otwartej dyszy zamyka tę dyszę, produkt dostaje NOT_OK i pojawia się ostrzeżenie `401013.0` (WARN.0). Bity dysz 1–16: `wMBDos_Err1_*` .4–.9.


## FIL-69: zapowietrzenie na podstawie gęstości (22.12.2026, FL1 = FL2)

Dane z przepływomierzy po IO-Link. Sprzęt i konfiguracja: `docs/FIL-69_przeplywomierze_IO-Link.md`.

| Co | Adres | Status HMI | Opis |
|---|---|---|---|
| Próg gęstości (`wMB_DensityLimit`) | %MW425, `[FLn]400426` | dodane 22.12.2026 | Parametr receptury [g/l], 0–5000, domyślnie 0 = funkcja wyłączona. |
| Ostrzeżenie „możliwe zapowietrzenie” (`xMBErr_LowDensity`) | `[FLn]401013.7`, kasowanie `[FLn]409013`, ClearVal 128 | dodane 22.12.2026 | `Type="WARN"`, `Id="FLn.WARN.7"`. Maszyna pracuje dalej. |
| Ostrzeżenie „brak danych z przepływomierza” (`xMBErr_FlowIOL_Comm`) | `[FLn]401013.8`, kasowanie `[FLn]409013`, ClearVal 256 | dodane 22.12.2026 | `Type="WARN"`, `Id="FLn.WARN.8"`. Tylko przy progu > 0. |
| Numer dyszy z niską gęstością (`wMB_LowDensityNozzleNR`) | %MW1014, `[FLn]401015` | dodane 22.12.2026 | 1–32, 0 = brak. |
| Gęstość dysz 1–32 (`awMB_FlowDensity`) | %MW1334–1365, `[FLn]401335–401366` | dodane 22.12.2026 | [g/l], tylko odczyt. |
| Temperatura dysz 1–32 (`aiMB_FlowTemperature`) | %MW1400–1431, `[FLn]401401–401432` | dodane 22.12.2026 | [0,1 °C], ze znakiem. |
| Przepływ dysz 1–32 (`aiMB_FlowRate`) | %MW1432–1463, `[FLn]401433–401464` | dodane 22.12.2026 | [0,1 g/s], ze znakiem. |

- `comm.xml`: do `Offset` węzłów FL1 i FL2 dodany blok `1400` (temperatura i przepływ).
- `menu.xml`: próg `FLn.PARAM.DENSITY.LIMIT` i numer dyszy `FLn.MECH.LOWDENSITY.NOZZLE.CNT` w „Dosing”, pod „Leaking nozzle”. Podgląd w nowym menu „Flowmeters” (`FLn.FLOWMETERS`): trzy listy po 32 dysze, `FLn.STS.FLOWM.n.DENSITY/TEMP/FLOW`.
- Tłumaczenia PL i EN w `translations.xml`.
- Do sprawdzenia w UniTouch: wyświetlanie wartości ze znakiem (`signed int`) w temperaturze i przepływie. W konfiguracji nie było wcześniej takiego pola tylko do odczytu.
- Totalizer jest tylko w PLC (`flowIOL[n].rTotalizer`).

## FIL-70: grupy wylewek w myciu i odpowietrzaniu (22.12.2026, FL1 = FL2)

Mycie po 8 wylewek i odpowietrzanie dawką używają tego samego podziału na 4 grupy (stała `aiNozzleGroup` w GVL, nie w HMI):

| Grupa | Wylewki |
|---|---|
| 1 | 1, 5, 9, 13, 19, 23, 27, 31 |
| 2 | 2, 6, 10, 14, 20, 24, 28, 32 |
| 3 | 3, 7, 11, 15, 17, 21, 25, 29 |
| 4 | 4, 8, 12, 16, 18, 22, 26, 30 |

- Bez zmian w konfiguracji HMI: adresy, parametr grupowania (`[FLn]400486`) i numery kroków zostają.
- Odpowietrzanie: kroki 275 i 280 powtarzają się teraz 4 razy, po jednym razie dla grupy (wcześniej wszystkie 32 wylewki naraz). Limit czasu 180 s i kontrola braku przepływu liczą się dla każdej grupy osobno.

## FIL-19: alarm przepełnienia zbiornika (23.12.2026, FL1 = FL2)

Bez zmian w konfiguracji HMI: adresy i teksty zostają, ale poniższe elementy zaczynają działać.

| Co | Adres | Opis |
|---|---|---|
| Alarm `xTank_MBErr_TankFull` | 400003.5 (PTANK1.ALARM.5) | Wcześniej nie mógł się pojawić. Teraz: poziom > 99 % dłużej niż 1 s albo 0 z czujnika HH, w każdym trybie, od 120 s po starcie PLC. Zatrzymuje zbiornik, zamyka zawory i trzyma A zamknięty do skasowania. Wraca po skasowaniu, jeśli zbiornik nadal jest przepełniony. |
| Bit `xMB_HIGH_MAX_LEVEL` | 403029.0 | Wcześniej zawsze 1. Teraz stan czujnika HH z PDP: 1 = zbiornik niezapełniony, 0 = przepełniony albo brak danych z PDP od startu PLC. Po zerwaniu łączności zostaje ostatni stan. |

- Przy przepełnieniu mogą pojawić się dwa alarmy: ten i `xMBErr_TankOverfill` (401004.2) albo `xMBErr_Tank_HHLevelSesnor` (401012.15).
- Parametry maks. poziomu %MW3153 (produkcja) i %MW3148 (mycie) muszą być wyraźnie poniżej 99 %.

## FIL-30a: usunięta obsługa pojemnika (23.12.2026, FL1 = FL2)

Funkcja była wyłączona w konfiguracji obu fillerów (`containerEn` = FALSE). Adresy są wolne, PLC ich nie używa. Elementy HMI do usunięcia:

| Co | Adres | Plik HMI | Status HMI |
|---|---|---|---|
| Okno „Container empty” (`FUN.WINDOW.CONTAINER.EMPTY`) | `[PTANK1]400010.0` (403010.0), zawsze 0 | `fun.xml` | usunięte 28.12.2026 |
| Przyciski „Add” i „Clear” pojemnika (`FLn.FL.CONTAINER.ADD`, `FLn.FL.CONTAINER.CLR`) | `[PTANKn]400074`, `400075` (403074, 403075) | `mechsettings.xml` | usunięte 28.12.2026 |
| „Air pressure dropping valve opening level” (`FLn.MECH.PTANK.PRESSURE.DROP.VALVE.OPENING.LEVEL`) | `[PTANKn]400116` (403116) | `menu.xml` | ukryte 28.12.2026: w PLC pod tym adresem była tylko ilość dodawana do pojemnika, parametr nie sterował zaworem |

- Poziom pojemnika 403034 (%MW3033) usunięty z PLC, HMI go nie używało.
- Bit 403010.14 (zawór regulacji ciśnienia zbiornika buforowego) bez zmian.
- „Feeding source” (`[PTANKn]400100.1`, Pipeline/Container) to inna funkcja, bez zmian w tym zadaniu.

## FIL-30a: kontrola dawki min/max w FL2 (23.12.2026)

Bez zmian w konfiguracji HMI. „Total dose minimum/maximum” (`[DOS2]400157`, `400159`) zaczynają działać w FL2 tak jak w FL1: dawka poza zakresem = ProductOk NOT_OK, bez alarmu. W każdej recepturze dawka musi leżeć między min i max.

## FIL-30a: kontrola czujników centrownika (23.12.2026, FL1 = FL2)

Bez zmian w konfiguracji HMI, alarmy już istnieją:
- „Center device - no signal from close sensors” (401012.1) działa teraz także w FL2, po 3 s, przy włączonej opcji kontroli zamknięcia (%MW170, bit 14).
- „Center device - no signal from open sensors” (401012.0) działa zawsze, także w FL1 przy wyłączonej opcji.
- Alarm zgłasza tylko filler, który steruje centrownikiem. Nie da się go skasować, dopóki centrownik nie potwierdzi otwarcia.

## FIL-30a: konfiguracja i strojenie Bürkertów osobno w FL1 i FL2 (23.12.2026)

Każdy filler obsługuje tylko swoje zawory. W `mechsettings.xml` trzeba zmienić dwa przyciski FL1, bo wysyłały polecenie do FL2:

| Przycisk | Było | Ma być | Status HMI |
|---|---|---|---|
| `FL1.MECH.BURKERT.ALL.CONFIG` | `SetReg="[w:[FL2]400067]" SetVal="4096"` | `SetReg="[w:[FL1]400067]" SetVal="16384"` | w config 28.12.2026 (niezacommitowane) |
| `FL1.MECH.BURKERT.ALL.TUNE` | `SetReg="[w:[FL2]400067]" SetVal="2048"` | `SetReg="[w:[FL1]400067]" SetVal="8192"` | w config 28.12.2026 (niezacommitowane) |

- Przyciski FL2 bez zmian (`[FL2]400067`, 16384 i 8192).
- Do czasu zmiany przyciski FL1 nic nie robią: FL2 nie obsługuje już bitów 11 i 12.
- Podczas produkcji danego fillera polecenie jest kasowane bez komunikatu.

## FIL-30a: start mycia i odpowietrzania w FL2 (23.12.2026)

Bez zmian w konfiguracji HMI. Start w trybie Cleaning lub Venting nie uruchamia w FL2 sekwencji startu produkcji, tak jak w FL1:
- filler nie pokazuje pracy (400002.15) podczas mycia i odpowietrzania;
- rygiel osłon i blokada UNS nie są sprawdzane przy tym starcie.

## FIL-30a: stan Suspended w FL2 (23.12.2026)

Bez zmian w konfiguracji HMI. Gdy w produkcji MC nie pracuje, FL2 pokazuje stan Suspended zamiast Execute i wraca do Execute po starcie MC, tak jak FL1. Ten sam stan widzą MC i OPC UA, a w produkcji FL2 także kolumna świetlna.

## FIL-30a: alarmy komunikacji w FL2 (23.12.2026)

Bez zmian w konfiguracji HMI. Alarmy utraty komunikacji z drugim fillerem, PDP i MC (401011, bity 5, 6 i 7) zostają w FL2 aktywne do skasowania, tak jak w FL1. Wcześniej znikały same po powrocie komunikacji.

## FIL-30b: FL2 jak FL1, tryb transparentny (23.12.2026)

Bez zmian w konfiguracji HMI, ale zmienia się to, co widać:

- FL2: alarmy osi Y i P mają teraz opis błędu napędu.
- FL2: filler wyłączony (tryb 3) ma tryb PackML Manual zamiast Production i nie przyjmuje Startu.
- FL2: statystyka wydajności zeruje się przy każdym starcie produkcji.
- FL1: po włączeniu trybu transparentnego pojawia się pytanie o pierwszy cykl, tak jak w FL2.

## Teksty alarmów wysyłane po TCP (23.12.2026)

Bez zmian w konfiguracji HMI.

- FL1: opis błędu osi Y ma numer 9 (`FL1.ALARM.2`), osi P numer 10 (`FL1.ALARM.128`). Wcześniej FL1 wysyłał 11 i 12, czyli numery alarmów FL2.
- FL1 i FL2: tekst alarmu jest wysyłany 500 ms po wykryciu alarmu, żeby nie dotarł do HMI przed bitem alarmu.
- FL1: PLC łączy się z panelem PDP pod jego adresem (`172.16.111.215`), wcześniej krok 30 podawał adres głównego HMI. Teksty alarmów rotatora mogą zacząć pojawiać się na panelu PDP, numery tekstów do sprawdzenia na maszynie.

## FIL-30b: kamera rotatora i pozycja mycia centrownika (23.12.2026, FL1)

- Pozycja kamery rotatora (%MW1247, `[FL1]401248`) ma teraz dokładność 0,1 mm, wcześniej pełne milimetry. Jednostka bez zmian: 0,1 mm.
- **Usunięte 28.12.2026 z `menu.xml`, `mechsettings.xml` i `translations.xml`:** wpis `FL1.MECH.CENTR.PSE.SAFEPOS` („Centering device - go to cleaning position”, 2 miejsca, linie 1204 i 1636) ma adres `[FL1]400498`, czyli pozycję zadaną kamery rotatora (`wMB_RotatorCamPosition`, %MW497). Zmiana na HMI przestawia kamerę, a nie centrownik. Pozycja mycia centrownika jest stała w PLC (`CENTR_SAFETY_POS`), a przycisk „Go” (`400492` bit 8) i tak nic nie robił: PLC tylko kasuje ten bit.

## FIL-30b, etap 4: inicjalizacja i alarm powietrza (28.12.2026, FL1 = FL2)

Bez zmian w konfiguracji HMI.

- Potwierdzenie zjazdu centrownika PSE w czasie inicjalizacji (`xMB_CenterPseMoveConfirm`, odpowiedzi `wMBRun_Confirm` bity 2 i 3) nie jest już używane. Pytanie i tak nigdy się nie pojawiało.
- FL2: alarm ciśnienia powietrza tylko przy otwartym zaworze głównym, jak w FL1.

## FIL-74: blokada kolizji napędów poziomych (28.12.2026, FL1 = FL2)

Bez zmian w konfiguracji HMI, oba teksty już są.

- Alarm 140 („Filler … in collision position”) pojawia się teraz także przy ruchu ręcznym i jogu osi P oraz wtedy, gdy drugi filler nie jest zbazowany, ma błąd osi albo nie ma z nim komunikacji.
- Alarm 132 („Horizontal nozzle drive … collision”) działa. Wcześniej PLC nigdy go nie ustawiał. Oznacza zatrzymanie osi P w ruchu, bo drugi filler jest za blisko albo jego pozycja przestała być znana.
- Inicjalizacja w trybie produkcji wymaga, żeby drugi filler był zbazowany po włączeniu zasilania.

## Centrownik PSE: jedna pozycja dozowania (28.12.2026)

Zmiana w PLC i w `HMI config/` (niezacommitowane). Nowy program i pliki XML trzeba wgrać razem, do FL1 i FL2.

- **Jedna pozycja dozowania:** `FL1.MECH.CENTR.PSE.TARGETPOS`, `[FL1]400494`, wspólna dla napędów L/M/R.
- **Usunięte pozycje L/M/R:** `FL1.MECH.CENTR.L/M/R.PSE.TARGETPOS`, `[FL1]400495–400497` (%MW494–496). Rejestry nie są już używane, kolumny w bazie receptur mogą zostać.
- **Nowe przyciski** `FL1.MECH.CENTR.L/M/R.PSE.GO` („wyrównaj do pozycji dozowania”): „Go” `[FL1]400492` = 2 / 4 / 8, „Stop” `[FL1]400493` = 2 / 4 / 8. Jeden napęd jedzie do wspólnej pozycji dozowania.
- **Nowe odczyty** `FL1.MECH.CENTR.L/M/R.PSE.ACTPOS`, `[FL1]401242–401244`, 0,1 mm: bieżąca pozycja napędu. Wcześniej pokazywały ją usunięte wpisy.
- **„Go” działa tylko w trybie ręcznym** FL1 lub FL2 i gdy żaden filler nie pracuje. Niedozwolone polecenie PLC kasuje bez alarmu. FL2 wysyła do FL1 dwa nowe sygnały: `ETH_FL2ToFL1_ManualMode` i `ETH_FL2ToFL1_Active`.
- **Pozycja mycia:** bit 8 w `[FL1]400492/400493` usunięty z PLC, z `mechsettings.xml` usunięte też nieużywane wpisy `FL2.MECH.CENTR.PSE.SAFEPOS` i `FL2.MECH.CENTR.L/M/R.PSE.TARGETPOS`.
- **Opisy** EN / PL pozycji dozowania i przycisków góra / dół poprawione. Wcześniej polskie mówiły o opóźnieniu zamknięcia centrownika.

## FIL-75: Emptying jako tryb PackML (28.12.2026, FL1 = FL2)

Zmiana w PLC i w `HMI config/` (niezacommitowane). Program FL1 i FL2 oraz pliki XML trzeba wgrać razem.

- **Nowy tryb na liście** `FL1.PARAM.WORK.MODE` (`[FL1]400127`) i `FL2.PARAM.WORK.MODE` (`[FL1]400128`): 4 = Emptying. Wartości 0–3 bez zmian (Production, Cleaning, Venting, Stop).
- **Uruchamianie:** wybór trybu → Reset → Start w PackML. Stop przerywa, po końcu sekwencji PackML sam przechodzi do Stopped.
- **Usunięty przycisk** `FLn.MECH.AUTO.CLEAN.EMPTYING.TANK.START`: bit 0 w `[FLn]400081` (start) i `[FLn]400082` (stop) nie jest już obsługiwany. Parametry opróżniania zostają. Status `[FLn]400045.0` („opróżnianie trwa”) działa dalej.
- **Status PackML** (`[FL1]401238`, `[FLn]401240`): numer trybu 7 = Emptying. W `mech.xml` i `mechsettings.xml` dopisana czwarta nazwa w `OnStatus`: `Changeover;Cleaning;Venting;Emptying`. Do sprawdzenia, czy UniTouch ją pokaże.
- **Sygnał złego ciśnienia** (`xMB_PressureNotOk`) działa teraz także podczas opróżniania.
- **MC:** tryb fillera 4 jest wysyłany jako 3 (Stop), bo MC zna wartości 0–3. Numer trybu PackML (7) idzie do MC bez zmiany. Oba do uzgodnienia z MC.

## Usunięty wybór drogi opróżniania Shampoo / Conditioner / Drain (28.12.2026, FL1 = FL2)

PLC nie używał tego wyboru: rejestr %MW3126 (`wMB_DrainWay`) był tylko zadeklarowany. Deklaracja usunięta z FL1 i FL2, działanie programu bez zmian.

| Plik | Usunięte | Status |
|---|---|---|
| `menu.xml` | `FL1.MECH.AUTO.PURGE.WAY` i `FL2.MECH.AUTO.PURGE.WAY`, po 3 miejsca: ekran główny, opróżnianie zbiornika, odpowietrzanie | w config (niezacommitowane) |
| `translations.xml` | 18 wpisów obu parametrów | w config (niezacommitowane) |

Kolumny obu parametrów w bazach receptur zostały. HMI ich już nie pokazuje.

## Opróżnianie i mycie: PackML czeka na koniec zatrzymywania (29.12.2026, FL1 = FL2)

Bez zmian w plikach HMI. Po Stop w trybie Emptying status PackML pokazuje Stopping do końca spustu kolektora (ok. 10 s), dopiero potem Stopped. Po alarmie albo zmianie trybu w czasie opróżniania podobnie: Reset trzyma Clearing do końca spustu. Reset naciśnięty w Stopping albo Clearing nic nie robi, trzeba go nacisnąć ponownie w Stopped.

Tak samo w trybie Cleaning: Stopping trwa do końca zatrzymywania mycia, razem z cofnięciem dysz (kilkanaście sekund). Dotyczy też normalnego końca mycia. Stop w czasie dojazdu dysz do pozycji mycia (także w Venting) trzyma Stopping do końca dojazdu. Jeśli zatrzymywanie nie skończy się w 45 s, PackML przechodzi do Aborted.

## Zawory J1 i J2 z powrotem (29.12.2026, FL1 = FL2)

Kolektor pod dyszami ma dwa zawory spustowe, J1 i J2. Otwierają się i zamykają razem, a sekwencje czekają na krańcówki obu. Adresy są takie same jak przed FIL-63. J2 jest z powrotem włączony na HMI, a opis „J” zmieniony na „J1”:

| Element | J1 (bez zmian) | J2 (wrócił) |
|---|---|---|
| Przyciski 403072 / 403073 | bit 11 | bit 12 |
| Wskazanie 403042 | bit 11 | bit 12 |
| Alarmy | 403005 bity 12/13 (ALARM.44/45) | 403006 bity 4/5 (ALARM.52/53) |

Przycisk „Collector drain” 403070/403071 bit 9 steruje nadal tylko J1.

Podłączenie J2: FL1 wyjście `FL_Out3.4`, krańcówki `FL_Center2.2` (zamknięty) i `FL_Center2.3` (otwarty). FL2 wyjście `FL_Out1.12`, krańcówki `FL_Valves.2` i `FL_Valves.3`.

## Numery V w opisach zaworów na HMI (29.12.2026, FL1 = FL2)

Opisy zaworów mają literę i numer, np. „A (V1)   Product feeding valve - pipeline”. Pełna tabela numerów: [zawory_nazwy.md](zawory_nazwy.md). Adresy i Id parametrów bez zmian.

| Plik | Zmiana | Status |
|---|---|---|
| `menu.xml` | J2 włączony (ręczne sterowanie i stan, FL1 i FL2), numery V w nazwach zaworów i czasów | w config (niezacommitowane) |
| `alarms.xml` | ALARM.52 i ALARM.53 (J2) włączone dla PTANK1 i PTANK2, ALARM.48 i ALARM.49 (zawór L) wyłączone, numery V w nagłówkach alarmów krańcówek | w config (niezacommitowane) |
| `translations.xml` | te same numery w nazwach i opisach, opis zaworu T poprawiony (był skopiowany z zaworu S) | w config (niezacommitowane) |

Zawór dopuszczania powietrza ma teraz opis „U (V5)”, a proporcjonalny zawór upuszczania „M (V101)”. Bez numeru zostały zawory X, H, I i alarmy 48/49 zaworu L (wszystkie ukryte), bo nie ma ich w nowej numeracji, oraz opisy czasów sekcji „N+O, N+P, N+R, N+S”.
