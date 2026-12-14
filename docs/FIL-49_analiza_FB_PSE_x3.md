# FIL-49 – analiza `FB_PSE_x3`

Stan kodu: FL1 po FIL-48 (commit `48f953d`, nowy bloczek `FB_PSE325_MOTOR`). Numery linii dotyczą implementacji `FB_PSE_x3.fb.st` (licząc od `__DECLARATION__`).

## 1. Gdzie jest używany

`FB_PSE_x3` koordynuje trzy napędy PSE centrownika: L (98M1), M i R. Ma jedną instancję, `machine.pseCentrFiller.drive`. Napędy L/M/R (`machine.pseFillerCentr_L/M/R`) dostaje przez `VAR_IN_OUT`.

| Miejsce | Co robi |
|---|---|
| `TASK_PSE/worker_pse_motors` (Task_Modbus, 100 ms) | Wywołuje kolejno L, M, R, a na końcu `pseCentrFiller`. Polecenia z x3 trafiają więc do napędów dopiero w następnym cyklu (+100 ms na każdy krok). |
| `pseCentrFiller.act` | Ustawia parametry (`targetPos/L/M/R` z HMI, `homePos:= 79.0`, `margin:= 1.0`, `maxDiff:= 1.0`). Obsługuje polecenia z FL2 (`ETH_FL2ToFL1_CentrPSE_MoveWork/MoveHome/Stop`), przyciski HMI (R40490–R40493), jog i mapowanie alarmów. |
| `MAN_INIT` (MAST) | Trzy sekwencje: `CENTR_PSE_MOVE_HOME`, `CENTR_PSE_2_MOVE_HOME` i `CENTR_PSE_MOVE_WORK`. Każda składa się z `init()`, `moveHome/WorkPosition()` i czekania na `done`. Ruch jest też zaliczany, gdy centrownik jest bliżej niż 10 mm od celu (15 mm przy sprawdzaniu przed ruchem). |
| `MAN_AX_NOZZLES` | Zjazd do pozycji domowej w trybie ręcznym, ta sama logika co w MAN_INIT. |
| `WORK_ETH_CHG` | Wysyła do FL2 pozycję, cel, `runing`, `done`, `err` i `centerPseSafetyPos`. |

**Centrownik nie rusza się w cyklu automatycznym.** Pozycjonowanie odbywa się tylko przy init, zmianie formatu, w trybie ręcznym i na polecenie z HMI lub FL2. `FB_FILLER` nie odwołuje się do `pseCentrFiller`.

## 2. Sekwencja (`distep_PSE325_x3`)

| Krok | Działanie |
|---|---|
| 0 | Czeka na `xStartMoveTarget` lub `xStartMoveHome`. Jeśli `enable` jest aktywne i nie ma `powerMissing`, przechodzi do 10. W przeciwnym razie, gdy było mniej niż 3 próby, idzie do „power missing” (500). Po 3 próbach ustawia `errPowerMissing` i przechodzi do 2000. |
| 10 | Jeśli centrownik już jest w pozycji docelowej lub domowej, przechodzi do 1000, w przeciwnym razie do 20. |
| 20 | Kasuje błędy wszystkich trzech napędów (`clr_Error`). |
| 30 | **Co cykl** (do 5 s) wywołuje `moveWorkPostion` lub `moveHomePosition` na L/M/R i czeka, aż wszystkie trzy będą mieć `moveActive`. Wyjścia: wszystkie wystartowały → 40; różnica pozycji > `maxDiff` → `errDiff`; po 5 s → `errStartCentrL/M/R` dla tych, które nie wystartowały. |
| 40–50 | Czeka do 120 s, aż żaden napęd nie będzie mieć `moveActive`. Pilnuje `maxDiff` w trakcie ruchu. Po upływie czasu ustawia `errStartCentrL/M/R`. |
| 60 | Jeśli centrownik jest w pozycji, przechodzi do 1000, w przeciwnym razie ustawia `errStartCentrL/M/R`. |
| 500–550 | „Power missing”: kasuje błędy, jogiem CCW przez 2 s, `iCntMoveJog += 1`, wraca do 0. |
| 1000 | `done:= TRUE`. |
| 2000 | Błąd: `done:= FALSE`, `runing:= FALSE`. |

`onPosition` i `onHomePosition` są liczone co cykl: wszystkie trzy napędy w odległości `margin` od `targetPos` lub `homePos`. `posDifference` to największa z różnic L–M, L–R i M–R.

## 3. Problemy

### 3.1 Kolizje z nowym bloczkiem `FB_PSE325_MOTOR` (FIL-48)

| # | Problem | Skutek |
|---|---|---|
| A | Krok 20 wywołuje `clr_Error` przed **każdym** ruchem. W nowym bloczku `clr_Error` w stanie IDLE uruchamia sekwencję RESET_ACK → RESET_CHECK (2 × `tSettle`) i zeruje `bConfigDone`. Przed ruchem bloczek ponownie zapisuje limity Par. 36 i 38 przez kanał parametrów. | Każdy ruch grupowy zaczyna się z opóźnieniem, a do napędu idą 2 zapisy parametrów na każdy napęd. Jeśli napęd ma bit błędu 9, kasowanie oznacza restart napędu (`tRebootTime` 15 s), a x3 po 5 s zgłasza `errStartCentr`. |
| B | Krok 30 wywołuje `moveWorkPostion` co cykl. W nowym bloczku `StartMove` w stanach MOVE_* oznacza „zmianę celu w locie” i wraca do MOVE_START. | Dopóki wszystkie trzy napędy nie mają `moveActive`, napęd, który już ruszył, co cykl wraca do MOVE_START. Działa, bo `moveActive` pojawia się szybko, ale polecenie powinno być jednorazowe. |
| C | Gałąź 500–550 wywołuje `clrError()`, a więc `clr_Error` napędów, w każdym cyklu, i jednocześnie próbuje jogować. Nowy bloczek przechodzi do JOG tylko z IDLE, a `clr_Error` co cykl trzyma go w RESET_ACK. | Ta gałąź nic nie robi. Po 3 przebiegach zgłasza `errPowerMissing`, tak jak powinna od razu. Jog przy braku zasilania silnika i tak nie miałby sensu. |
| D | x3 czeka na ruch 120 s, a nowy bloczek ma `tMoveTimeout` 240 s. | Jako pierwszy zadziała timeout x3. Bloczek dalej uważa, że ruch trwa, dopóki x3 nie wywoła `stopMove`. A x3 przy błędzie `stopMove` nie wywołuje: robią to dopiero MAN_INIT i FL2. |

### 3.2 Błędy w samym `FB_PSE_x3`

| # | Linia | Problem |
|---|---|---|
| E | 130 | W spoczynku `M.workPos:= param.targetLPos`; powinno być `targetMPos`. Obecnie bez skutku, bo ruch pojedynczy z HMI ustawia `workPos` tuż przed `moveWorkPostion`. |
| F | 196–198, 236–238 | `L.workPos`, `R.workPos`, `R.workPos`: brak M, R ustawiane dwa razy. Bez skutku, bo linie 133–135 i tak ustawiają wszystkie trzy na `targetPos`. Kod do usunięcia. |
| G | 214, 243 | `maxDiff` (1 mm) jest sprawdzane od kroku 30, czyli zanim napędy ruszą. Jeśli L/M/R stoją dalej niż 1 mm od siebie, np. po pojedynczych ruchach z HMI do `targetL/M/R` albo po jogu, ruch grupowy kończy się od razu błędem `errDiff`. Ruchy pojedyncze z HMI kłócą się z ruchem grupowym, trzeba wybrać jedno z nich. |
| H | 48–49, alarmy | `errStartCentrL/M/R` nie mają własnych alarmów. Alarmy są mapowane z `errCentrL/M/R` (`pseCentrFiller.act`), których x3 nigdy nie ustawia. Błąd startu lub timeoutu widać tylko jako `state.err`: MAN_INIT pokazuje wtedy ogólne `xMBErr_PozCentr`, a z HMI i FL2 nie widać nic. `pseCentrFiller.act` od razu wywołuje `clrError()`, więc `err` trwa tylko jeden cykl Task_Modbus (100 ms). |
| I | 0, `init()` | `iCntMoveJog` zeruje tylko `init()`. Metody `moveWork/HomePosition` go nie zerują. `init()` kasuje błędy tylko L i R (bez M), ale zaraz potem wywołuje `clrError()`, które obejmuje wszystkie trzy, więc w praktyce bez skutku. |
| J | 83–103 | Maksimum z trzech wartości liczone 20 liniami zagnieżdżonych IF. Wystarczy `MAX(MAX(LM, LR), MR)`. |
| K | `pseCentrFiller.act` | Nazwy jogu są zamienione: `Jog_Ccw:= xFillerCentr_Up OR xJogCwFillerCenter`. Działa, ale myli przy serwisie. |
| L | `pseCentrFiller.act`, `pseFillerCentrX.act` | Na sztywno: `homePos 79` (w dwóch miejscach), `margin` i `maxDiff` 1.0, `speedManual/Auto 500`, `centerPSE_SafetyPosition 80`. Kandydaci do FIL-19. |

### 3.3 Nieużywane elementy

| Element | Uwagi |
|---|---|
| Wejścia `Move_Execute`, `Man_Move_Run`, `Man_Move_Stop` | Niepodłączone i nieużywane w kodzie. |
| `param.enable` | Ustawiane z `fillerRDY`, ale x3 go nie czyta. Wejście `enable` jest wywoływane z `TRUE` (`fillerRDY` zakomentowane). |
| `param.changeOverPos`, metoda `moveChangeoverPosition`, `xStartMoveChangeOver` | Brak kroku dla tego ruchu i brak wywołań. |
| `param.targetMPos` | Używane tylko w błędnej linii 130 (E). |
| `state.actPos`, `state.distep` | Nigdy nie są zapisywane. |
| `state.errCentrL/M/R` | Nigdy nie są ustawiane (patrz H). |
| W FL2: `pseFillerCentr_L/M/R`, `pseCentrFiller`, cały `FB_PSE_x3` i `FB_PSE325_MOTOR` | FL2 nie ma napędów PSE centrownika, potrzebne są tylko do kompilacji deklaracji w `MACHINE_GENERAL`. |

## 4. Czas pozycjonowania (wpływ na FIL-05)

- **Brak wpływu na wydajność 200 szt./min.** Centrownik nie jest pozycjonowany w cyklu automatycznym, tylko przy init, zmianie formatu i w trybie ręcznym (rozdz. 1).
- Wpływa natomiast na czas init i zmiany formatu. Narzut sterowania na jeden ruch grupowy po FIL-48, bez samego przejazdu:
  - kroki x3 przy wykonaniu co 100 ms: kroki 10, 20, 30 i 40 dają około 4 cykle, czyli ok. 0,4 s;
  - reset w nowym bloczku (problem A): 2 × `tSettle`, ok. 0,4 s;
  - ponowna konfiguracja: 2 transakcje kanału parametrów na napęd, każda co najmniej kilka cykli po 100 ms.
  
  Szacunkowo ponad 1 s na ruch. Problem A daje około połowy tego narzutu.
- **Pomiar nie został wykonany, wymaga maszyny.** W trace w Task_Modbus trzeba zarejestrować:
  - `pseCentrFiller.drive.distep_PSE325_x3`;
  - `pseFillerCentr_L/M/R.drive.eStep`;
  - `pseFillerCentr_L/M/R.state.moveActive`;
  - `pseCentrFiller.state.actualPosL/M/R_mm`.
  
  Mierzyć od wyjścia z kroku 0 do kroku 1000, osobno dla ruchu do pozycji domowej i do pozycji roboczej, na pełnym skoku (np. z 79 mm do pozycji formatu).

## 5. Decyzja: docelowa struktura PSE

**Zalecenie: zachować `FB_PSE_x3` jako koordynator grupy i uprościć go.** Nie zastępować go nowym bloczkiem. Uzasadnienie:

- `FB_PSE325_MOTOR` obsługuje jeden napęd. Koordynacja trzech napędów (wspólny start, kontrola różnicy pozycji, `done` i `err` dla całej grupy) i tak jest potrzebna.
- Interfejs x3 (`moveWorkPostion`, `moveHomePosition`, `stopMove`, `init`, `clrError`, `state.done/err/runing/onPosition/actualPos_mm`) jest używany w MAN_INIT, MAN_AX_NOZZLES, przez FL2 (ETH) i HMI. Zachowanie go oznacza brak zmian po stronie FL2 i HMI.

Proponowany zakres zmian (osobne zadanie, bo FIL-49 nie przewiduje zmian w kodzie):

1. **Krok 20:** usunąć `clr_Error` przed każdym ruchem. Kasować błędy tylko wtedy, gdy napęd ma błąd (`state.error`) albo na `clrError()` (A).
2. **Krok 30:** wywołać `moveWorkPostion` / `moveHomePosition` raz, a w kolejnym kroku czekać na `moveActive` (B).
3. **Gałąź 500–550 i `iCntMoveJog`:** usunąć. Przy `powerMissing` od razu ustawiać `errPowerMissing` (C).
4. **Błąd lub timeout x3:** wywołać `stopMove` na L/M/R. Ustawić `tMoveTimeout` napędów nie większy niż timeout x3 (D).
5. **Różnice pozycji (G):** zdecydować, czy L/M/R mogą mieć różne pozycje.
   - Jeśli tak: sprawdzać różnicę względem celu każdego napędu.
   - Jeśli nie: usunąć `targetL/M/R`, ruchy pojedyncze z HMI i kod z błędów E/F.
6. **Alarmy (H):** ustawiać `errCentrL/M/R` z błędów startu i timeoutu oraz z `state.error` napędu, tak żeby alarmy L/M/R na HMI i dla FL2 miały konkretną przyczynę.
7. **Porządki:** usunąć nieużywane elementy z rozdz. 3.3, uprościć maksimum różnic (J), poprawić nazwy jogu (K).
8. **FL2:** usunąć z projektu PSE centrownika (rozdz. 3.3, ostatni wiersz).

Test po zmianach:
- init, w tym obie sekwencje zjazdu do pozycji domowej;
- zmiana formatu (ruch roboczy z HMI i z FL2);
- stop w trakcie ruchu;
- odłączenie zasilania silnika jednego PSE;
- utrata komunikacji z jednym PSE;
- pomiar czasu z rozdz. 4 przed zmianami i po nich.

## 6. Wykonane zmiany

Commity: `6e2c9f4` (FL1), `c44374b` (FL2). Zrobione punkty 1–8 z rozdz. 5. Decyzja do punktu 5: L/M/R mogą jeździć pojedynczo, ale przy ruchu razem (`PSE_x3`) sprawdzana jest różnica ich aktualnych pozycji.

| Punkt | Zmiana |
|---|---|
| 1 (A) | Krok 20 i `clrError()` kasują błąd tylko u napędu z `state.error`. |
| 2 (B) | Krok 30 powtarza polecenie tylko dla napędów, które jeszcze nie mają `moveActive`. Napęd może być w trakcie resetu albo konfiguracji, więc pojedyncze polecenie mogłoby się zgubić. |
| 3 (C) | Usunięte kroki 500–550, `iCntMoveJog`, `xIntJog_*` i `TON_JogMove`. `powerMissing` od razu daje `errPowerMissing`. |
| 4 (D) | Krok 2000 wywołuje `stopMove` na L/M/R. `tMoveTimeout:= T#120S` w wywołaniach napędów. `stopMove()` x3 wraca do kroku 0 bez błędu (wcześniej stop w trakcie ruchu kończył się błędem pozycji). |
| 5 (G, E, F) | `maxDiff` jest sprawdzane w kroku 10 (przed startem) oraz w krokach 30 i 50 (w ruchu). Pojedyncze ruchy L/M/R z HMI zostają. W spoczynku M dostaje `targetMPos`. Usunięte zduplikowane przypisania `workPos`. |
| 6 (H) | `errCentrL/M/R` ustawiane dla konkretnego napędu: brak startu (krok 30), timeout ruchu (krok 50), poza pozycją (krok 60). Trafiają do istniejących alarmów PSE L/M/R. `errStartCentrL/M/R` usunięte. |
| 7 (J, K, 3.3) | Maksimum różnic przez `MAX`. Wejścia jogu nazwane `Jog_Up/Down`, `JogX_Up/Down` (Up = `jogCcw` napędu, mapowanie bez zmian). Usunięte: `Move_Execute`, `Man_Move_Run/Stop`, `param.enable`, `changeOverPos`, `moveChangeoverPosition`, `xStartMoveChangeOver`, `state.actPos`. `state.distep` jest wypełniane. |
| 8 | FL2: usunięte `FB_PSE_x3`, `FB_PSE325_MOTOR`, `pseFillerCentr_L/M/R` i `pseCentrFiller`, a z MAN_INIT nieosiągalne kroki 2010/2020. |

Poprawka do rozdz. 3.3: flagi `xMoveHomePos/xMoveWorkPosFillerCentrL/M/R` wywołują ruch pojedynczego napędu. Zostały bez zmian (pierwotnie błędnie wpisane jako nieużywane).

Nie zmieniono: wartości na sztywno z punktu L (FIL-19) i `Visu_PSE_Motors` w FL2. Ta wizualizacja odwołuje się do nieistniejących zmiennych, nie jest kompilowana i jest kandydatem do usunięcia w ME.
