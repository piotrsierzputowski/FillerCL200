# FIL-51 – sterowanie zaworem A w produkcji: analiza

Kod w FL1 i FL2 jest identyczny we wszystkich opisanych miejscach (porównanie tokenów). Jedyna różnica jest w `POU_Tank_Main`: FL2 dodatkowo wywołuje `worker_ethip_params()`, co z zaworem A nie ma związku.

## 1. Ścieżka sygnału w produkcji

Programy z `POU_Tank_Main` wywoływane są w kolejności: `WORK_TANK_DRIVES` → `worker_tank_valves_AL_OP_RST` → `WORK_TANK_AUTO`.

```
WORK_TANK_AUTO (kroki 220/230)
   │  machine.tankVolume.drive.runWork()          (+ vN_ManifoldValve.fastStart co cykl)
   ▼
FB_TANK_VOLUME.autoWork  (histereza MIN/MAX poziomu)
   │  prodFeeding.fastStart() / fastStop()
   ▼
machine.productFeedingValve  (FB_ACTUATOR bez wyjścia fizycznego: ctrl = FALSE, czujniki krańcowe = TRUE)
   │  state.out ──► tankVolume.state.outProductFeeding
   ▼
POU_Tank_Main, distep_FeedingTank2
   │  xOut_ProductFeedingBuffertank = productFeedingValve.state.out z opóźnieniem wyłączenia 1 s (flaga, nie wyjście)
   ▼
WORK_TANK_DRIVES, distep_InletValveStering (kroki 0 / 2000–2030)
   │  IF xOut_ProductFeedingBuffertank THEN vA.fastStart (+ vN.fastStart) ELSE vA.fastStop
   ▼
worker_tank_valves_AL_OP_RST
   │  machine.vA_MainInletValve(...)  → xOut_A_MainInletValve (wyjście)
```

Zawór A w produkcji ma więc **dwa poziomy pośrednie**: wirtualny aktuator `productFeedingValve`, opóźniona flaga `xOut_ProductFeedingBuffertank` i osobną maszynę stanów w `WORK_TANK_DRIVES`. Sam `WORK_TANK_AUTO` zaworem A nie steruje. Uruchamia tylko `FB_TANK_VOLUME` (`runWork` / `stop`) i zamyka wszystko przez `VALVE_OFF` (kroki 20, 110, 8000).

### 1.1 `FB_TANK_VOLUME.autoWork` (tryb auto)

| Krok | Działanie |
|---|---|
| 0 | `tankON` i aktywny któryś tryb (auto, mycie, odpowietrzanie, płukanie, refill w pętli): przejście do 30. |
| 10 | Czeka. Poziom poniżej `setPointMIN` (albo `zeroLevel`) i brak `xEndCycleMode`: przejście do 20. Poziom powyżej `HIGHHIGH` (99 %): błąd. |
| 20–30 | `prodFeeding.fastStart()` (lub zraszacz przy myciu). Poziom powyżej `setPointMAX`: `fastStop()`, ale tylko gdy `valveA_prod_mode`, i przejście do 40. To samo dla 6 innych trybów i `xEndCycleMode`: 7 prawie identycznych gałęzi. |
| 40–50 | Opóźnienie `delayValveOff` (1 s). |
| 60 | `prodFeeding.fastStop()` (zawsze), przejście do 10. |
| 1000–1030 | Błąd lub stop: po 0,5 s zamyka, czeka na brak alarmu i wraca do 0. |

### 1.2 `WORK_TANK_DRIVES`, `distep_InletValveStering`

| Krok | Działanie |
|---|---|
| 0 | Start, gdy jednocześnie: brak mycia, opróżniania, odpowietrzania i płukania olejem (7 flag `xMB_*`), `tankVolume.state.tankRunWork` oraz `emergencyDelayed`. `xMBParam_Container` → 1000, w przeciwnym razie → 2000. |
| 1000–1020 | Tryb „Container”: zawór A jest **zawsze zamknięty** (obie gałęzie IF w 1010 wywołują `fastStop`). |
| 2000 | `tankRefillProductionMode:= TRUE`. Czeka na `xOut_ProductFeedingBuffertank` (→ 2010) albo na warunek wyjścia (→ 2030). |
| 2010–2020 | A i N otwarte, gdy `xOut_ProductFeedingBuffertank`, w przeciwnym razie A zamknięty. Wyjście: mycie lub olej, alarm, koniec `tankRunWork`, brak `emergencyDelayed`. |
| 2030 | A zamknięty, `tankRefillProductionMode:= FALSE`, powrót do 0. |

## 2. Problemy

| # | Miejsce | Problem |
|---|---|---|
| A | `WORK_TANK_DRIVES` | Cała sekwencja 0/1000/2000 sprowadza się do jednego warunku: „w produkcji A = `xOut_ProductFeedingBuffertank`”. Kroki 1000–1020 i 2000–2030 robią to w 7 stanach, a warunki wyjścia są skopiowane 3 razy, w tym `globalAlarm` dwa razy w 2020. |
| B | `WORK_TANK_DRIVES` 1010 | `IF xOut_ProductFeedingBuffertank OR outSprayBall THEN fastStop ELSE fastStop`: obie gałęzie są takie same. |
| C | `WORK_TANK_DRIVES` 2010/2020 | `vN_ManifoldValve.fastStart` dubluje `WORK_TANK_AUTO` krok 220, który otwiera N w każdym cyklu. |
| D | `POU_Tank_Main` | `xOut_ProductFeedingBuffertank` to `productFeedingValve.state.out` z opóźnieniem wyłączenia 1 s, zrealizowane 4-krokową maszyną stanów (do zastąpienia jednym `TOF`). Flagę czytają też `FB_FILLER` (`liquidRefilling`, wstrzymanie dozowania podczas napełniania) i ślady (trace). |
| E | `FB_TANK_VOLUME` 30 | `valveA_prod_mode` w praktyce zmienia tylko to, czy zawór zamknie się od razu po MAX, czy 1 s później (krok 60 i tak wywołuje `fastStop`). Opis w `LINE_CONFIG` („0 – zawór A otwarty przez całą produkcję”) nie odpowiada działaniu. W obu liniach parametr ma wartość `TRUE`. |
| F | `FB_TANK_VOLUME` 30 | 7 gałęzi `IF … THEN IF valveA_prod_mode THEN fastStop … done … 40` różni się tylko warunkiem poziomu. |
| G | `FB_TANK_VOLUME.pumpTimeWork` | Kontrola maksymalnego czasu pracy pompy nie działa. Krok 20 (`errMaxTimePump`) jest nieosiągalny, a `outProductFeeding:= FALSE` zostaje nadpisane w następnym cyklu. |
| I | `machine.state.tankRefillProductionMode` | Ustawiane w `WORK_TANK_DRIVES`, ale nigdzie nieczytane (FL1 i FL2). Do usunięcia razem z sekwencją. |
| H | `WORK_TANK_AUTO` | Kroki 1000–1xxx, 3000, 6000 i 7000 są nieosiągalne: tryby 2, 4, 5 i 6 prowadzą do 100. Kroki 120–150 i 2020–2050 są puste. |

## 3. Propozycja uproszczenia

Zgodnie z opisem FIL-51: **w trybie auto zawór A wynika tylko z `prodFeeding`**, a mycie, tryb ręczny i `VALVE_OFF` zostają bez zmian.

### 3.1 `WORK_TANK_DRIVES`: zamiast `distep_InletValveStering` (~90 linii)

```
// FIL-51: valve A in production follows FB_TANK_VOLUME (prodFeeding)
xTankProdRefill:= machine.tankVolume.state.tankRunWork AND machine.state.emergencyDelayed AND (NOT machine.state.globalAlarm) AND
	NOT (xMB_EmptyingTankAutoClean OR xMB_PressureTankAutoClean OR xMB_NozzlesAutoClean OR xMB_BlowingAutoClean OR
		 xMB_AutoCleaning OR xMB_ConnectionTankAutoClean OR xMB_OilFlush);

F_TRIG_ProdRefill(CLK:= xTankProdRefill);
IF xTankProdRefill THEN
	IF machine.tankVolume.state.outProductFeeding AND (NOT xMBParam_Container) THEN
		machine.vA_MainInletValve.fastStart();
	ELSE
		machine.vA_MainInletValve.fastStop();
	END_IF
ELSIF F_TRIG_ProdRefill.Q THEN
	machine.vA_MainInletValve.fastStop();	// once, when production refill ends (as steps 1020/2030 today)
END_IF
```

Poza produkcją zawór jest zamykany tylko raz, na zboczu (tak jak dziś kroki 1020/2030). Dzięki temu nie nadpisuje poleceń mycia, trybu ręcznego ani odpowietrzania.

### 3.2 Pozostałe porządki (do decyzji)

1. **`POU_Tank_Main`**: maszyna `distep_FeedingTank2` zastąpiona przez `TOF_FeedingTank(IN:= productFeedingValve.state.out, PT:= T#1S); xOut_ProductFeedingBuffertank:= TOF_FeedingTank.Q;` (D). Zachowanie bez zmian.
2. **`FB_TANK_VOLUME` krok 30**: jedna zmienna `xLevelReached` (warunek poziomu dla aktywnego trybu albo `xEndCycleMode`) zamiast 7 gałęzi (F).
3. **`valveA_prod_mode`** (E): usunąć z `LINE_CONFIG`, `TANK_VOLUME_PARAM` i `simulation_config`, a w FB zawsze zamykać po MAX. Wynik jest taki sam jak dziś (oba projekty mają `TRUE`).
4. **Kontrola czasu pompy** (G): naprawić albo usunąć. To osobny temat, bo zmienia zachowanie (nowy alarm).
5. **`WORK_TANK_AUTO`**: usunąć nieosiągalne i puste kroki (H).

### 3.3 Zmiany zachowania

| | Dziś | Po zmianie 3.1 |
|---|---|---|
| Zamknięcie A po osiągnięciu MAX | 1 s po zamknięciu `prodFeeding` (`xOut_ProductFeedingBuffertank`) | razem z `prodFeeding` (`outProductFeeding`, wg opisu FIL-51) |
| N przy napełnianiu | otwierany też w `WORK_TANK_DRIVES` | tylko przez `WORK_TANK_AUTO` (krok 220, co cykl) |
| Tryb „Container” | A zamknięty | A zamknięty |
| Start | od kroku 0 z warunkami | te same warunki, bez kroków |

Jeśli zamknięcie A ma zostać opóźnione o 1 s, w 3.1 wystarczy użyć `xOut_ProductFeedingBuffertank` zamiast `outProductFeeding`.

Test (według FIL-51): regulacja poziomu w produkcji (MIN/MAX), niski i wysoki poziom, stop i alarm w trakcie napełniania, tryb „Container”, mycie i tryb ręczny bez zmian.
