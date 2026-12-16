# FIL-47a: redukcja parametrów – klasyfikacja

Stan na 2026-12-16. Źródła: `def.sqlite` (receptury), `config/menu.xml` (menu parametrów HMI, adresy Modbus), `config/comm.xml` (offsety PTANK +3000, DOS +6000), deklaracje `AT %MW` i odwołania w kodzie FL1/FL2.
Wartości w tabelach: 5 rzeczywistych receptur (bez „copy of 5…” i „test kart HMI”), strona FL2 (na niej jest produkcja).

## 1. Skąd 1122 kolumny fillera w bazie

| Grupa | Kolumn | Propozycja |
|---|---|---|
| Parametry z adresem w PLC fillera (FL1 + FL2, z duplikatami) | 354 | klasyfikacja poniżej: **193 parametry logiczne** po złączeniu par FL1/FL2 |
| Liczniki, statusy, I/O z adresem PLC (`Specials` COUNTER / STATUS / MECH.IO) | 190 | to nie są parametry – usunąć z tabeli receptur (HMI czyta je na żywo) |
| Pozycje menu „Test I/O” bez adresu | 285 | usunąć z tabeli receptur |
| Kolumny, których nie ma w menu HMI (np. `FL1.DOS1.PARAM.*`, `DOS1.STS.NOZZLE.*`, `FL1..PARAM.*`, `DOS1.PARAM.CAP.*`) | 280 | martwe – usunąć |
| Inne (PackML, INFO, gęstość/lepkość) | 13 | poza zakresem fillera |

## 2. Wynik klasyfikacji 193 parametrów logicznych

| Grupa | Liczba |
|---|---|
| Receptura (produkt) | 26 |
| Receptura lub globalny per filler – do decyzji (K1) | 32 |
| Globalny maszyny (wspólny FL1/FL2, poza recepturą) | 50 |
| Tryb pracy (komenda/stan HMI, poza recepturą) | 4 |
| Stała w PLC (usunąć z HMI i bazy, wartość w kodzie) | 42 |
| Do usunięcia (HMI, baza i PLC) | 39 |

Receptura fillera: **26 parametrów** (+32 korekt dysz, jeśli zostaną w recepturze = 58). Kryterium ≤ ok. 60 spełnione w obu wariantach.
Wszystkie grupy są wspólne dla FL1 i FL2 (jedna nazwa, bez prefiksu FL1/FL2). Wyjątki per filler – patrz K1, K2.

## 3. Do decyzji

- **K1. Korekty dysz `PARAM.NOZZLE.01–32.CORR`** – zależą od produktu (lepkość, przepływ), ale też od fillera (każda dysza inna). Propozycja: receptura, osobno dla FL1 i FL2 (64 wartości w bazie, 32 w PLC). Alternatywa: globalne per filler, a w recepturze tylko korekta ogólna `DOSING.CORR`.
- **K2. Korekty pozycji Burkertów** (`machine.correctionValves`, uczone automatycznie) – dziś nie są w recepturze. Propozycja: zostawić w PLC (retain) per filler, bez HMI.
- **K3. Parametry zbiornika ciśnieniowego** (`PRESS.TANK.PRESSURE.VAL`, `HIGH/LOW.LEVEL`) – różne w recepturach, więc w recepturze. `MAXIMUM/MINIMUM.LEVEL` i histerezy jako globalne (bezpieczeństwo zbiornika).
- **K4. Parametry mycia i odpowietrzania** – dziś w recepturze, różne wartości w 2–3 recepturach. Propozycja: odpowietrzanie (`AUTOVENTING.NOZZLE.TIME`, `CYCLE.REPEAT`, `TEST.CYCLES`) w recepturze (zależą od produktu), mycie jako globalne – do przejrzenia razem z FIL-50a/b/c.
- **K5. Tryby pracy** (`WORK.MODE`, `PRESS.TANK.OP.MODE`, `DOSING.ON`, `AUTOVENTING.ONLY.TEST.CYCLES`; `AUTO.PURGE.WAY` jest nieużywany w PLC) – są dziś zapisywane w recepturze, więc załadowanie receptury przełącza tryb maszyny. Propozycja: wyjąć z receptury.
- **K6. Prędkości/przyspieszenia N1** – prędkości opuszczania/podnoszenia w recepturze (zależą od opakowania), przyspieszenia globalne z limitami (FIL-10).
- **K7. Kolizje adresów w HMI** – ten sam rejestr opisany dwoma Id, np. `PARAM.NOZZLES.NUMBER.BEFORE.CPU` (ukryty, 0) i `PARAM.1ST.CYCLE.DOSE.DEFF` (10) piszą do `DOS 400155`. Przy ładowaniu receptury wartość może zostać nadpisana. Ukryte duplikaty są w grupie „Do usunięcia”. Do sprawdzenia na HMI, czy wysyła także pozycje nieaktywne.

## 4. Tabele

### Receptura (produkt) (26)

| Id (bez FL1/FL2) | Sekcja HMI | Nazwa | Zmienna PLC | FL | Aktywny w HMI | Wartości w recepturach | Uzasadnienie |
|---|---|---|---|---|---|---|---|
| `PARAM.CENTR.DEV.NOZZLES.START.DELAY.mm` | Centering device | Nozzles start delay relative to positioner [mm] | `wMB_Delay_NOZZLE_CENTR_mm` | FL1+FL2 | tak | 0.5 | zależy od produktu/opakowania |
| `PARAM.CENTR.DEV.NOZZLES.START.DELAY.s` | Centering device | Nozzles start delay relative to positioner [sec.] | `wMB_Delay_NOZZLE_CENTR` | FL1+FL2 | tak | 0.2 | zależy od produktu/opakowania |
| `PARAM.CENTR.DEV.POSITIONER.ON.DELAY` | Centering device | Centering device on delay [sec.] | `wMB_CentringStartDelay` | FL1+FL2 | tak | 0.20 | zależy od produktu/opakowania |
| `PARAM.1ST.CYCLE.DOSE.DEFF` | Dosing | First cycle dose deficiency [ml] | `wMBDos_DeficiencyDose` | FL1+FL2 | tak | 10 | zależy od produktu/opakowania; rejestr współdzielony z ukrytym duplikatem (usuwany) |
| `PARAM.TOTAL.DOSE` | Dosing | Total dose Filler 1 [ml] | `wMBDos_TotalDoseL` | FL1+FL2 | tak | 100.0, 348.8, 350.0, 400.0 | zależy od produktu/opakowania; różne w 4 wartościach |
| `PARAM.TOTAL.MAX.DOSE` | Dosing | Total dose maximum Filler 1 [ml] | `wMBDos_TotalDoseMax_L` | FL1+FL2 | tak | 369.9, 400.0, 450.0 | zależy od produktu/opakowania; różne w 3 wartościach |
| `PARAM.TOTAL.MIN.DOSE` | Dosing | Total dose minimum Filler 1 [ml] | `wMBDos_TotalDoseMin_L` | FL1+FL2 | tak | 300.0, 333.8, 350.0 | zależy od produktu/opakowania; różne w 3 wartościach |
| `MECH.NOZZLE.POS.BOTTLE.BOTTOM` | Nozzles | Filling pipes position at the bottom of bottle [mm] | `wMB_NozzleMaxPos` | FL1+FL2 | tak | 310.0, 330.0, 350.0 | zależy od produktu/opakowania; różne w 3 wartościach |
| `MECH.NOZZLE.POS.COMPLETE.TOTAL.DOSE` | Nozzles | Filling pipes position to complete total dose [mm] | `wMB_NozzleMiddlePos2` | FL1+FL2 | tak | 280.0, 285.0, 315.0 | zależy od produktu/opakowania; różne w 3 wartościach |
| `MECH.NOZZLE.POS.DOSING.START.LOWERING` | Nozzles | Filling pipes position to start dosing (during lowering) [mm] | `wMB_NozzleDosingTriggerPos` | FL1+FL2 | tak |  | zależy od produktu/opakowania |
| `MECH.NOZZLE.POS.FIFTY.PERCENT.TOTAL.DOSE` | Nozzles | Filling pipes position at the 50% of the total dose [mm] | `wMB_NozzleMiddlePos1` | FL1+FL2 | tak | 280.0, 300.0, 320.0 | zależy od produktu/opakowania; różne w 3 wartościach |
| `MECH.NOZZLE.POS.NEW.CYCLE` | Nozzles | Filling pipes position waiting for a new cycle [mm] | `wMB_NozzleMinPos` | FL1+FL2 | tak | 100.0, 150.0 | zależy od produktu/opakowania; różne w 2 wartościach |
| `MECH.NOZZLE.POS.RELEASE.CARRIER` | Nozzles | Filling pipes position to release the carrier (going up) [mm] | `wMB_NozzleReleaseCarrierPos` | FL1+FL2 | tak |  | zależy od produktu/opakowania |
| `MECH.NOZZLE.POS.SAFE.BEFORE.CENTRING` | Nozzles | Filling pipes safe position before centring is closed [mm] | `wMB_NozzleSafeDownPos` | FL1+FL2 | tak |  | zależy od produktu/opakowania |
| `PARAM.FIL.NOZZLES.SPEED.RETURNING.TO.0` | Nozzles | Filling nozzles speed during returning to zero position [mm/s] | `wMB_NozzleSpeed_Up` | FL1+FL2 | tak | 1000.0 | zależy od produktu/opakowania |
| `PARAM.FILL.SPEED.BASIC` | Nozzles | Filling nozzles speed during basic dose pouring (2/2) [mm/s] | `wMB_NozzleSpeedMainDose2` | FL1+FL2 | tak | 30.0, 70.0 | zależy od produktu/opakowania; różne w 2 wartościach |
| `PARAM.FILL.SPEED.IN` | Nozzles | Filling nozzles speed during initial dose pouring (1/2) [mm/s] | `wMB_NozzleSpeedMainDose1` | FL1+FL2 | tak | 20.0, 70.0 | zależy od produktu/opakowania; różne w 2 wartościach |
| `PARAM.NOZZ.LOWERING.SPEED` | Nozzles | Filling nozzles lowering speed [mm/s] | `wMB_NozzleSpeed_Down` | FL1+FL2 | tak | 1000.0 | zależy od produktu/opakowania |
| `PARAM.NOZZLES.RAISING.DELAY.IN` | Nozzles | Nozzles raising delay after initial dose [sec.] | `wMB_DelayNozzleLiftBeforeCycle` | FL1+FL2 | tak | 0.00, 0.20, 0.50 | zależy od produktu/opakowania; różne w 3 wartościach |
| `MECH.BURKERT.DOSING.TIME` | Nozzles-position valves | Dosing time [s] | `wMB_PosValveCorrDosingTime` | FL1+FL2 | tak | 3.0 | zależy od produktu/opakowania |
| `PARAM.PRESS.TANK.HIGH.LEVEL` | Pressure tank | High level of medium in tank [%] | `wMB_SetPointMAX_VolumeMeasureBuffertank` | FL1+FL2 | tak | 25.0, 40.0, 50.0, 65.0 | zależy od produktu/opakowania; różne w 4 wartościach |
| `PARAM.PRESS.TANK.LOW.LEVEL` | Pressure tank | Low level of medium in tank [%] | `wMB_SetPointMIN_VolumeMeasureBuffertank` | FL1+FL2 | tak | 8.0, 10.0, 15.0 | zależy od produktu/opakowania; różne w 3 wartościach |
| `PARAM.PRESS.TANK.PRESSURE.VAL` | Pressure tank | Set value of pressure in tank [bar] | `wMB_SetPointPressureMeasureBuffertank` | FL1+FL2 | tak | 0.50, 1.00, 2.50, 3.00 | zależy od produktu/opakowania; różne w 4 wartościach |
| `MECH.AUTOVENTING.CYCLE.REPEAT` | Venting | Cycle repeat for auto venting  | `wMB_AutoVentCycleRepeat` | FL1+FL2 | tak | 1, 3, 5 | zależy od produktu/opakowania; różne w 3 wartościach |
| `MECH.AUTOVENTING.NOZZLE.TIME` | Venting | Time of venting for each nozzle [s] | `wMB_AutoVentNozlleOpen` | FL1+FL2 | tak | 1.00, 6.00 | zależy od produktu/opakowania; różne w 2 wartościach |
| `MECH.AUTOVENTING.TEST.CYCLES` | Venting | Cycle repeat for test cycles  | `wMB_TestCyclesVenting` | FL1+FL2 | tak | 2, 3 | zależy od produktu/opakowania; różne w 2 wartościach |

### Receptura lub globalny per filler – do decyzji (K1) (32)

| Id (bez FL1/FL2) | Sekcja HMI | Nazwa | Zmienna PLC | FL | Aktywny w HMI | Wartości w recepturach | Uzasadnienie |
|---|---|---|---|---|---|---|---|
| `PARAM.NOZZLE.01.CORR` | Dosing nozzle correction 1-16 | Nozzle  1 correction [ml] | `wMBDos_NozzleCorr01` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.02.CORR` | Dosing nozzle correction 1-16 | Nozzle  2 correction [ml] | `wMBDos_NozzleCorr02` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.03.CORR` | Dosing nozzle correction 1-16 | Nozzle  3 correction [ml] | `wMBDos_NozzleCorr03` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.04.CORR` | Dosing nozzle correction 1-16 | Nozzle  4 correction [ml] | `wMBDos_NozzleCorr04` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.05.CORR` | Dosing nozzle correction 1-16 | Nozzle  5 correction [ml] | `wMBDos_NozzleCorr05` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.06.CORR` | Dosing nozzle correction 1-16 | Nozzle  6 correction [ml] | `wMBDos_NozzleCorr06` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.07.CORR` | Dosing nozzle correction 1-16 | Nozzle  7 correction [ml] | `wMBDos_NozzleCorr07` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.08.CORR` | Dosing nozzle correction 1-16 | Nozzle  8 correction [ml] | `wMBDos_NozzleCorr08` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.09.CORR` | Dosing nozzle correction 1-16 | Nozzle  9 correction [ml] | `wMBDos_NozzleCorr09` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.10.CORR` | Dosing nozzle correction 1-16 | Nozzle 10 correction [ml] | `wMBDos_NozzleCorr10` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.11.CORR` | Dosing nozzle correction 1-16 | Nozzle 11 correction [ml] | `wMBDos_NozzleCorr11` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.12.CORR` | Dosing nozzle correction 1-16 | Nozzle 12 correction [ml] | `wMBDos_NozzleCorr12` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.13.CORR` | Dosing nozzle correction 1-16 | Nozzle 13 correction [ml] | `wMBDos_NozzleCorr13` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.14.CORR` | Dosing nozzle correction 1-16 | Nozzle 14 correction [ml] | `wMBDos_NozzleCorr14` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.15.CORR` | Dosing nozzle correction 1-16 | Nozzle 15 correction [ml] | `wMBDos_NozzleCorr15` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.16.CORR` | Dosing nozzle correction 1-16 | Nozzle 16 correction [ml] | `wMBDos_NozzleCorr16` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.17.CORR` | Dosing nozzle correction 17-32 | Nozzle 17 correction [ml] | `wMBDos_NozzleCorr17` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.18.CORR` | Dosing nozzle correction 17-32 | Nozzle 18 correction [ml] | `wMBDos_NozzleCorr18` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.19.CORR` | Dosing nozzle correction 17-32 | Nozzle 19 correction [ml] | `wMBDos_NozzleCorr19` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.20.CORR` | Dosing nozzle correction 17-32 | Nozzle 20 correction [ml] | `wMBDos_NozzleCorr20` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.21.CORR` | Dosing nozzle correction 17-32 | Nozzle 21 correction [ml] | `wMBDos_NozzleCorr21` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.22.CORR` | Dosing nozzle correction 17-32 | Nozzle 22 correction [ml] | `wMBDos_NozzleCorr22` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.23.CORR` | Dosing nozzle correction 17-32 | Nozzle 23 correction [ml] | `wMBDos_NozzleCorr23` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.24.CORR` | Dosing nozzle correction 17-32 | Nozzle 24 correction [ml] | `wMBDos_NozzleCorr24` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.25.CORR` | Dosing nozzle correction 17-32 | Nozzle 25 correction [ml] | `wMBDos_NozzleCorr25` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.26.CORR` | Dosing nozzle correction 17-32 | Nozzle 26 correction [ml] | `wMBDos_NozzleCorr26` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.27.CORR` | Dosing nozzle correction 17-32 | Nozzle 27 correction [ml] | `wMBDos_NozzleCorr27` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.28.CORR` | Dosing nozzle correction 17-32 | Nozzle 28 correction [ml] | `wMBDos_NozzleCorr28` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.29.CORR` | Dosing nozzle correction 17-32 | Nozzle 29 correction [ml] | `wMBDos_NozzleCorr29` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.30.CORR` | Dosing nozzle correction 17-32 | Nozzle 30 correction [ml] | `wMBDos_NozzleCorr30` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.31.CORR` | Dosing nozzle correction 17-32 | Nozzle 31 correction [ml] | `wMBDos_NozzleCorr31` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |
| `PARAM.NOZZLE.32.CORR` | Dosing nozzle correction 17-32 | Nozzle 32 correction [ml] | `wMBDos_NozzleCorr32` | FL1+FL2 | tak | 0 | korekta dyszy: zależy od produktu i od fillera (Do decyzji K1) |

### Globalny maszyny (wspólny FL1/FL2, poza recepturą) (50)

| Id (bez FL1/FL2) | Sekcja HMI | Nazwa | Zmienna PLC | FL | Aktywny w HMI | Wartości w recepturach | Uzasadnienie |
|---|---|---|---|---|---|---|---|
| `MECH.PARAM.AUTO.CLEAN.BLOW.PRESSURE` | Blowing the system | Set value of pressure in tank during blowing [bar] | `wMB_BlowingPointPressureMeasureBuffertank` | FL1+FL2 | tak | 0.10, 0.30, 1.00 | ustawienie maszyny / procesu mycia (dziś 3 różne wartości w recepturach) |
| `MECH.PARAM.AUTO.CLEAN.BLOWING.MANIFOLD.TIME` | Blowing the system | Time of blowing manifold valves (O,P,R,S) [s] | `wMB_CleaingManifoldBlow` | FL1+FL2 | tak | 3, 5 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach); rejestr współdzielony z ukrytym duplikatem (usuwany) |
| `MECH.PARAM.AUTO.CLEAN.BLOWING.NOZZLE.TIME` | Blowing the system | Time of blowing for each nozzle [s] | `wMB_BlowingTimeOpenNozzle` | FL1+FL2 | tak | 1, 5, 10 | ustawienie maszyny / procesu mycia (dziś 3 różne wartości w recepturach) |
| `MECH.PARAM.AUTO.CLEAN.BLOWING.NUMBER` | Blowing the system | Number of blowing nozzles cycle repeatings  | `wMB_BlowingReapeatCycle` | FL1+FL2 | tak | 1, 2 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `MECH.PARAM.AUTO.CLEAN.BLOWING.TANK.NUMBER` | Blowing the system | Number of blowing tank cycle repeatings  | `wMB_CleaingTankBlowCycles` | FL1+FL2 | tak | 1, 2 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `MECH.PARAM.AUTO.CLEAN.BLOWING.TANK.TIME` | Blowing the system | Time of blowing tank [s] | `wMB_CleaingTankBlowOpen` | FL1+FL2 | tak | 1 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.BREAK.BLOWING.TANK.TIME` | Blowing the system | Time of break in blowing tank [s] | `wMB_CleaingTankBlowClose` | FL1+FL2 | tak | 3 | ustawienie maszyny / procesu mycia; rejestr współdzielony z ukrytym duplikatem (usuwany) |
| `PARAM.CENTR.DEV.CONTROL` | Centering device | Centering device closing control  | `wMBPar_Options3` | FL1+FL2 | tak | 0 | ustawienie maszyny / procesu mycia |
| `PARAM.DOSE.CORR.CALC.DELAY` | Dosing | Delay of dose correction calculation [sec.] | `wMBDos_DosDelayCalcCorr` | FL1+FL2 | tak | 0.5 | ustawienie maszyny / procesu mycia; rejestr współdzielony z ukrytym duplikatem (usuwany) |
| `PARAM.DOSING.CORR` | Dosing | Dosing correction factor  | `wMBDos_DosingCorrFactor` | FL1+FL2 | tak | 0.8 | ustawienie maszyny / procesu mycia; rejestr współdzielony z ukrytym duplikatem (usuwany) |
| `PARAM.LEAK.DETECTION` | Dosing | Leak detection  | `wMBPar_Filler` | FL1+FL2 | tak | 0 | ustawienie maszyny / procesu mycia |
| `PARAM.MAX.CYCLE.TIME` | Dosing | Maximal cycle time [sec.] | `wMBDos_DosMaxTimeCycle` | FL1+FL2 | tak | 30.00 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.DRAIN.CLEANING.TIME` | Inlet valve cleaning | Time of cleaning manifold drains (O,P,R,S) [s] | `wMB_TankDrainTime` | FL1+FL2 | tak | 5 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.INLET.CLEANING.TIME` | Inlet valve cleaning | Time of cleaning drains (D,F) [s] | `wMB_TankClean_InletValveCleaningTime` | FL1+FL2 | tak | 3 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.TANK.EMPTYING.TIME` | Inlet valve cleaning | Time of emptying the tank after no medium detected [s] | `wMB_TankClean_EmptyingTankTime` | FL1+FL2 | tak | 0 | ustawienie maszyny / procesu mycia |
| `PUSHING.SERVO.ACC` | Nozzle horizontal drive | Acceleration of the horizontal drive [mm/sec2] | `wMB_ServoPush_Acc` | FL1+FL2 | tak | 50 | ustawienie maszyny / procesu mycia |
| `PUSHING.SERVO.DCC` | Nozzle horizontal drive | Deceleration of the horizontal drive [mm/sec2] | `wMB_ServoPush_Dcc` | FL1+FL2 | tak | 50 | ustawienie maszyny / procesu mycia |
| `PUSHING.SERVO.SPEEDBACK` | Nozzle horizontal drive | Speed of the horizontal drive back [m/min] | `wMB_ServoPush_SpeedWait` | FL1+FL2 | tak | 250.0 | ustawienie maszyny / procesu mycia |
| `PUSHING.SERVO.SPEEDFWD` | Nozzle horizontal drive | Speed of the horizontal drive forward [m/min] | `wMB_ServoPush_SpeedFilling` | FL1+FL2 | tak | 250.0 | ustawienie maszyny / procesu mycia |
| `PARAM.FILL.NOZZLES.ACC.DOWN` | Nozzles | Filling nozzles acceleration going down [mm/s^2] | `wMB_Nozzle_Acc_Down` | FL1+FL2 | tak | 1000.0 | ustawienie maszyny / procesu mycia |
| `PARAM.FILL.NOZZLES.ACC.UP` | Nozzles | Filling nozzles acceleration going up [mm/s^2] | `wMB_Nozzle_Acc_Up` | FL1+FL2 | tak | 1000.0 | ustawienie maszyny / procesu mycia |
| `PARAM.FILL.NOZZLES.DEC.DOWN` | Nozzles | Filling nozzles deceleration going down [mm/s^2] | `wMB_Nozzle_Dcc_Down` | FL1+FL2 | tak | 1000.0 | ustawienie maszyny / procesu mycia |
| `PARAM.FILL.NOZZLES.DEC.UP` | Nozzles | Filling nozzles deceleration going up [mm/s^2] | `wMB_Nozzle_Dcc_Up` | FL1+FL2 | tak | 1000.0 | ustawienie maszyny / procesu mycia |
| `PARAM.FILLING.NOZZLES.MOVVING.UP.DELAY.ON.COMPLEATING.DOSING` | Nozzles | Filling nozzles moving up delay on completing dosing [sec.] | `wMB_DelayNozzleLift` | FL1+FL2 | tak | 0 | ustawienie maszyny / procesu mycia |
| `PARAM.TIME.LIMIT.OF.NOZZLES.POSITIONING` | Nozzles | Nozzles positioning time limit [sec.] | `wMB_MaxTimeNozzleInit` | FL1+FL2 | tak | 30 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.NOZZLE.MAX.LVL` | Nozzles cleaning | Maximal medium level during cleaning [%] | `wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank` | FL1+FL2 | tak | 10.0 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.NOZZLE.MIN.LVL` | Nozzles cleaning | Minimum medium level during cleaning [%] | `wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank` | FL1+FL2 | tak | 5.0 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.NOZZLES.MANIFOLD.TIME` | Nozzles cleaning | Time of manifold cleaning [s] | `wMB_ManifoldCleaningTime` | FL1+FL2 | tak | 2 | ustawienie maszyny / procesu mycia; rejestr współdzielony z ukrytym duplikatem (usuwany) |
| `MECH.PARAM.AUTO.CLEAN.NOZZLES.NOZZLE.GROUP` | Nozzles cleaning | Nozzles grouping  | `wMB_NozzleCleanGroup` | FL1+FL2 | tak | 0 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.NOZZLES.NOZZLE.TIME` | Nozzles cleaning | Time of cleaning for each nozzle [s] | `wMB_NozzleCleanTime` | FL1+FL2 | tak | 3 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.NOZZLES.PRESSURE` | Nozzles cleaning | Set value of pressure in tank during cleaning [bar] | `wMB_CleanSetPointPressureMeasureBuffertank` | FL1+FL2 | tak | 0.20, 0.30 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `MECH.BURKERT.CHANGE` | Nozzles-position valves | Correction position change [%] | `wMB_PosValveCorrDeltaPos` | FL1+FL2 | tak | 1.0, 10.0 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `MECH.BURKERT.CHANGE.PRODUCTION` | Nozzles-position valves | Correction position change - production [%] | `wMB_PosValveDeltaPosProduction` | FL1+FL2 | tak | 2, 1.0 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `MECH.BURKERT.DEADBAND` | Nozzles-position valves | Flow correction deadband [ml/s] | `wMB_PosValveCorrDeadband` | FL1+FL2 | tak | 2 | ustawienie maszyny / procesu mycia |
| `MECH.PTANK.PRESSURE.DROP.VALVE.OPENING.LEVEL` | Pressure tank | Air pressure dropping valve opening level [%] | `wMB_ContainerAddValue` | FL1+FL2 | tak | 0 | ustawienie maszyny / procesu mycia |
| `PARAM.PRESS.TANK.AIR.FEED.OFF.TIME` | Pressure tank | Pressure feeding valve opened time [s] | `wMB_TimeON_AirpressureFeedingBuffertank_S` | FL1+FL2 | tak | 0.50 | ustawienie maszyny / procesu mycia |
| `PARAM.PRESS.TANK.AIR.FEED.ON.TIME` | Pressure tank | Pressure feeding valve closed time [s] | `wMB_TimeOFF_AirpressureFeedingBuffertank_S` | FL1+FL2 | tak | 0.20 | ustawienie maszyny / procesu mycia |
| `PARAM.PRESS.TANK.MAXIMUM.LEVEL` | Pressure tank | Maximum medium level in tank [%] | `wMB_SetPointHighMAX_VolumeMeasureBuffertank` | FL1+FL2 | tak | 50.0, 90.0 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `PARAM.PRESS.TANK.MINIMUM.LEVEL` | Pressure tank | Minimum medium level in tank [%] | `wMB_SetPointMIN_STOP_VolumeMeasureBuffertank` | FL1+FL2 | tak | 10.0 | ustawienie maszyny / procesu mycia |
| `PARAM.PRESS.TANK.PRESSURE.HYST.HIGH` | Pressure tank | High level hysteresis of the pressure in the tank [bar] | `wMB_PressureMeasureBuffertank_Hist_High` | FL1+FL2 | tak | 0.01, 0.05 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `PARAM.PRESS.TANK.PRESSURE.HYST.LOW` | Pressure tank | Low level hysteresis of the pressure in the tank [bar] | `wMB_PressureMeasureBuffertank_Hist_Low` | FL1+FL2 | tak | 0.01, 0.05 | ustawienie maszyny / procesu mycia (dziś 2 różne wartości w recepturach) |
| `MECH.PARAM.AUTO.CLEAN.SPRAYBALL.IDLE.TIME` | Tank cleaning | Valve K idle time [s] | `wMB_TankClean_SprayballCleanIdleTime` | FL1+FL2 | tak | 60 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.SPRAYBALL.REPEAT` | Tank cleaning | Number of sprayball cleaning cycle repeatings  | `wMB_TankClean_SprayballCleanRepeat` | FL1+FL2 | tak | 3 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.EMPTYING.PRESSURE` | Tank emptying | Set value of pressure in tank [bar] | `wMB_EmptyingPointPressureMeasureBuffertank` | FL1+FL2 | tak | 0.5 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.TANK.EMPTYING.AFTER.TIME` | Tank emptying | Time after emptying [s] | `wMB_TankClean_AfterEmptyingTankTime` | FL2 | tak | 11 | ustawienie maszyny / procesu mycia |
| `MECH.PARAM.AUTO.CLEAN.TANK.EMPTYING.NOZZLES.TIME` | Tank emptying | Time of emptying the tank by nozzles [s] | `wMB_TankClean_EmptyingNozzleTime` | FL1+FL2 | tak | 30 | ustawienie maszyny / procesu mycia |
| `MECH.AUTO.VENTING.NOZZLE.GROUP` | Venting | Nozzles grouping  | `wMB_AutoVentNozzleGroup` | FL1+FL2 | tak | 0 | ustawienie maszyny / procesu mycia |
| `MECH.AUTOVENTING.RINSE.FINAL.TIME` | Venting | Time of final rinsing [s] | `wMB_AutoVentFinalRinse` | FL1+FL2 | tak | 30.0 | ustawienie maszyny / procesu mycia |
| `MECH.AUTOVENTING.RINSE.OFF.TIME` | Venting | Time of pause in rinsing [s] | `wMB_AutoVentRinseOff` | FL1+FL2 | tak | 5 | ustawienie maszyny / procesu mycia |
| `MECH.AUTOVENTING.RINSE.ON.TIME` | Venting | Time of opening O,P,R,S valves [s] | `wMB_AutoVentRinseOn` | FL1+FL2 | tak | 1.0 | ustawienie maszyny / procesu mycia |

### Tryb pracy (komenda/stan HMI, poza recepturą) (4)

| Id (bez FL1/FL2) | Sekcja HMI | Nazwa | Zmienna PLC | FL | Aktywny w HMI | Wartości w recepturach | Uzasadnienie |
|---|---|---|---|---|---|---|---|
| `PARAM.DOSING.ON` | Dosing | Fluid filling with flowmeters  | `wMBPar_Filler` | FL1+FL2 | tak | 0, 1 | wybór trybu/stanu, nie parametr produktu |
| `MECH.AUTOVENTING.ONLY.TEST.CYCLES` | PackML | Test cycles only  | `wMBPar_Venting` | FL1+FL2 | tak | 0, 1 | wybór trybu/stanu, nie parametr produktu |
| `PARAM.WORK.MODE` | PackML | Dosing mode Filler 1  | `wMB_Filler1_Mode` | FL1+FL2 | tak | 0, 1, 2 | wybór trybu/stanu, nie parametr produktu |
| `PARAM.PRESS.TANK.OP.MODE` | Pressure tank | Pressure tank operation mode  | `wMB_TankPressure_Mode` | FL1+FL2 | tak | 0, 1, 2 | wybór trybu/stanu, nie parametr produktu |

### Stała w PLC (usunąć z HMI i bazy, wartość w kodzie) (42)

| Id (bez FL1/FL2) | Sekcja HMI | Nazwa | Zmienna PLC | FL | Aktywny w HMI | Wartości w recepturach | Uzasadnienie |
|---|---|---|---|---|---|---|---|
| `PARAM.MAX.AIR.PRESSURE` | Air pressure | Maximum air pressure [bar] | `wMB_AirPressureMax` | FL1 | nie | 0.0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.MIN.AIR.PRESSURE` | Air pressure | Minimal air pressure [bar] | `wMB_AirPressureMin` | FL1 | nie | 0.0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.CLEANING.INLOOP` | Automatic cleaning procedure | Cleaning in loop  | `wMBPar_Tank` | FL1+FL2 | nie | 0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.CLEANING.SOURCE` | Automatic cleaning procedure | Cleaning source  | `wMBPar_Tank` | FL1+FL2 | nie | 0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.CENTRING.DEVICE.OP.MODE1` | Centering device | Centering device  | `wMBPar_Options1` | FL1+FL2 | tak | 1 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.FILLING.CYCLE.DELAY` | Dosing | Filling cycle delay [sec.] | `wMBDos_DosDelayCycle` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.FILLING.MACH.ON` | Dosing | Machine operation mode  | `wMBPar_Filler` | FL1+FL2 | tak | 1 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.FIRST.DOSE` | Dosing | Initial dose [ml] | `wMBDos_InitialDose` | FL1+FL2 | nie | 10 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.GUTTER.OP.MODE` | Dosing | Dripping tray operation mode  | `wMBPar_Filler` | FL1 | tak | 1 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.LEAK.ERROR` | Dosing | Leak detection error  | `wMBPar_Filler` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.MAIN.DOSE` | Dosing | Main dose [ml] | `wMBDos_MainDose` | FL1+FL2 | nie | 90 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.SPILLWAY` | Dosing | Spillway  | `wMBPar_Options1` | FL1 | nie | 0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.MAX.LVL.SENS.MED.NOT.PRESENT.AFTER` | Level sensors | Tank not full when sensor not active for [sec.] | `wMB_LevelSensMaxOFF` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.MAX.LVL.SENS.MED.PRESENT.AFTER` | Level sensors | Tank full when sensor active for [sec.] | `wMB_LevelSensMaxON` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.MIN.LVL.SENS.MED.NOT.PRESENT.AFTER` | Level sensors | Medium not present when sensor not active for [sec.] | `wMB_LevelSensMinOFF` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.MIN.LVL.SENS.MED.PRESENT.AFTER` | Level sensors | Medium present when sensor active for [sec.] | `wMB_LevelSensMinON` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.DEMO.WITHOUT.PACK.ON.INPUT` | Multicarrier | Demo mode: without packages on input  | `wMBPar_Options2` | FL1 | nie | 0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.NOZZ.CLOSURE.MODE` | Nozzles | Nozzle closure mode  | `wMBPar_Filler` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.NOZZLES.NUMBER` | Nozzles | Nozzles number PLC1  | `wMB_NozzleCount` | FL1+FL2 | nie | 16 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.OPERATION.WITH.OUT.MOTION.B` | Nozzles | Nozzles operation mode  | `wMBPar_Filler` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.SYNCHRO.FILLING.AND.PUMP` | Nozzles | Synchronization of filling nozzles and pump  | `wMBPar_Filler` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.TIME.LIMIT.OF.NOZZLES.OPERATION` | Nozzles | Nozzles time limit [sec.] | `wMB_MaxTimeNozzleCycle` | FL1+FL2 | nie | 30 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `MECH.PARAM.AUTO.CLEAN.NOZZLES.NUMBER` | Nozzles cleaning | Number of cleaning cycle repeatings  | `wMB_CntNozzleCycleClean` | FL1+FL2 | nie | 3 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.CORRECTION.ACTIVE` | Nozzles-position valves | Correction active  | `wMBPar_Options3` | FL1+FL2 | tak | 1 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `MECH.PARAM.OIL.FLUSH.PRESSURE` | Oil flush | Set value of pressure in tank during oil flush [bar] | `wMB_OilFlushingSetPointPressureMeasureBuffertank` | FL1+FL2 | nie | 0.5 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.OIL.FLUSH.HOLD.TIME.VAL` | Oil flush | Oil hold time in tank [min] | `wMB_HoldOilFlushTime` | FL1+FL2 | nie | 30 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.OIL.FLUSH.VOLUME.VAL` | Oil flush | Volume flow through each nozzle [l] | `wMB_OilFlush_Volume` | FL1+FL2 | nie | 2 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.PRESS.TANK.CYCL.NUM.AFTER.EMPT` | Pressure tank | Cycles number atfer emptying the tank  | `wMB_MaxDosingRepeatAfterTankEnd` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.PRESS.TANK.PRESSURE.TOLERANCE` | Pressure tank | Pressure tolerance [bar] | `wMB_PressureTolerance` | FL1+FL2 | nie | 0.1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.PRESS.TANK.PUMP.MAX.TIME.H` | Pressure tank | Maximal working time of the pump - hours [h] | `wMB_MaxTimeWork_AirpressureFeedingWaterpump_H` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.PRESS.TANK.PUMP.MAX.TIME.M` | Pressure tank | Maximal working time of the pump - minutes [min] | `wMB_MaxTimeWork_AirpressureFeedingWaterpump_M` | FL1+FL2 | tak | 1 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.PRESS.TANK.PUMP.MAX.TIME.S` | Pressure tank | Maximal working time of the pump - seconds [s] | `wMB_MaxTimeWork_AirpressureFeedingWaterpump_S` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PARAM.PRESS.TANK.SOURCE` | Pressure tank | Feeding source  | `wMBPar_Tank` | FL1+FL2 | tak | 0 | konfiguracja stała; wartość jednakowa we wszystkich recepturach |
| `PF.PACKAGES.CAGE.TRAYS.NUMBER` | Products flow | Number of trays in cycle  | `xMB_CageConveyorPaxCount` | FL1 | nie | 3 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.DRY.RUN.CONTROL.MEDIUM.PRESENT.AFTER` | Refill pump | Medium present when sensor active for [sec.] | `wMB_DryRunCheckTimeOFF` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.DRY.RUN.CONTROL.REPORT.NO.LIQ.AFTER` | Refill pump | Report no liquid when sensor not active for [sec.] | `wMB_DryRunCheckTimeON` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.DRY.RUN.SENS.REPORT.ERR.MSG` | Refill pump | Report on dry run  | `wMBPar_Options3` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.DRY.RUN.SENS.SEPARATE.OR.MIN.SENS` | Refill pump | Separate dry run sensor/minimum sensor in tank  | `wMBPar_Options3` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PUMP.FOR.REFILL.TIMEOUT.PLC` | Refill pump | Time limit of refill pump [min] | `wMB_RefillmaxTimeWork` | FL1+FL2 | nie | 1800 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.BUFF.TANK.PUMP.OP.TIME.LIMIT` | Tank | Time limit of tank pump [sec.] | `wMB_MaxTimeExtPumpWork` | FL1+FL2 | nie | 60.0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.EXT.PUMP.OP` | Tank | Tank pump  | `wMBPar_Options1` | FL1+FL2 | nie | 1 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |
| `PARAM.MIN.LVL.SENSOR.CONSIDERED` | Tank | Minimum level sensor in tank  | `wMBPar_Options3` | FL1+FL2 | nie | 0 | konfiguracja stała / ukryty w HMI; wartość jednakowa we wszystkich recepturach |

### Do usunięcia (HMI, baza i PLC) (39)

| Id (bez FL1/FL2) | Sekcja HMI | Nazwa | Zmienna PLC | FL | Aktywny w HMI | Wartości w recepturach | Uzasadnienie |
|---|---|---|---|---|---|---|---|
| `MECH.PARAM.AUTO.CLEAN.INLOOP.TIME` | Automatic cleaning procedure | Time of cleaning in loop [s] | `wMB_timeInLoopNozzleClean` | FL1+FL2 | nie | 60 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `MECH.PARAM.AUTO.CLEAN.TIME.FIRSTSTEP` | Automatic cleaning procedure | Cleaning time - first step [s] | `wMB_CleaingManifoldBlow` | FL1 | nie | 60 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
| `MECH.PARAM.AUTO.CLEAN.TIME.NEXTSTEP` | Automatic cleaning procedure | Cleaning time - next step [s] | `wMB_CleaingTankBlowClose` | FL1 | nie | 10 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
| `MECH.PARAM.AUTO.CLEAN.BLOWING.DRAIN.TIME` | Blowing the system | Time of blowing drain valve (F) [s] | `wMB_BlowingTimeOpenDrain` | FL1+FL2 | nie | 10 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `MECH.PARAM.AUTO.CLEAN.BLOWING.PUMP.TIME` | Blowing the system | Time of cleaning pump blowing (D, F1) [s] | `wMB_PumpBlowingTime` | FL1+FL2 | nie | 15 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.CENTR.DEV.LOWERING.ACC` | Centering device | Positioner lowering acceleration [mm/s^2] | `–` | FL1 | nie | 500 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.CENTR.DEV.LOWERING.DEC` | Centering device | Positioner lowering deceleration [mm/s^2] | `–` | FL1 | nie | 500 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.CENTR.DEV.LOWERING.SPEED` | Centering device | Positioner lowering speed [mm/s] | `–` | FL1 | nie | 500 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.CENTR.DEV.RETURN.DELAY` | Centering device | Positioner return delay [sec.] | `–` | FL1 | nie | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.CENTR.DEV.RISING.ACC` | Centering device | Positioner rising acceleration [mm/s^2] | `–` | FL1 | nie | 500 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.CENTR.DEV.RISING.DEC` | Centering device | Positioner rising deceleration [mm/s^2] | `–` | FL1 | nie | 500 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.CENTR.DEV.RISING.SPEED` | Centering device | Positioner rising speed [mm/s] | `–` | FL1 | nie | 500 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PRODUCTION.BIG.BATCH.COUNT` | Counters | All bottles counter to produce [pcs] | `wMB_BottlesMainCounter` | FL2 | nie | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `FLOW.SPEED.COMPENS.FACTOR` | Dosing | Factor of dose compensation with flow speed  | `wMBDos_DosingCorrFactor` | FL1+FL2 | nie | 0 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
| `NUMBER.CALIBR.STEPS` | Dosing | Number of calibration steps  | `wMBDos_DosDelayCalcCorr` | FL1+FL2 | nie | 2 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
| `PARAM.DIRECTION.SEQUENTIAL.NOZZLES.OPENING` | Dosing | Collector 1 - direction of sequential nozzles opening  | `–` | FL1+FL2 | nie | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.FILLING.PLC` | Dosing | Operation of flowmeters by plc  | `–` | FL1+FL2 | tak | 1 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.NOZZLES.NUMBER.AFTER.CPU` | Dosing | Nozzles number after  | `–` | FL1+FL2 | tak | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.NOZZLES.NUMBER.BEFORE.CPU` | Dosing | Nozzles number before  | `wMBDos_DeficiencyDose` | FL1+FL2 | tak | 0 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
| `SEQ.NOZZLES.OPEN` | Dosing | Sequential nozzles opening - time difference [sec.] | `–` | FL1+FL2 | tak | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.NOZZLES.NUMBER.CPU` | Nozzles | Nozzles number CPU1  | `–` | FL1+FL2 | nie | 32 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `MECH.AUTO.PURGE.WAY` | PackML | Purge/emptying way Filler 1  | `wMB_DrainWay` | FL1+FL2 | tak | 0, 1 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.PRESS.TANK.DOSING.SPEED` | Pressure tank | Dosing speed  | `wMB_DosingSpeedEnum` | FL1+FL2 | tak | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PARAM.PRESS.TANK.VALVE.CLOSING.DELAY` | Pressure tank | Delay of closing valves after emptying the tank [s] | `wMB_TimeForEmpty` | FL1+FL2 | tak | 5 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `CONVEYOUR.INPUT1.PARAM.SPEED.PLC` | Products flow | Conveyor speed [m/min] | `wMB_ManifoldCleaningTime` | FL1 | nie | 10.0 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
| `PF.PACKAGES.CAGE.ACCELERATION` | Products flow | drag conveyor acceleration [mm/s2] | `xMB_CageConveyorAcc` | FL1 | nie | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PF.PACKAGES.CAGE.DECELERATION` | Products flow | drag conveyor deceleration [mm/s2] | `xMB_CageConveyorDcc` | FL1 | nie | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PF.PACKAGES.CAGE.SPEED` | Products flow | drag conveyor speed [mm/s] | `xMB_CageConveyorSpeed` | FL1 | nie | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PF.PACKAGES.CAGE.STOP` | Products flow | drag conveyor stopping position [mm] | `xMB_CageConveyorStopPosition` | FL1 | nie | 0 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PUMP.FOR.CLEANING.ACC.PLC` | Pump for cleaning | Acceleration [sec.] | `wMB_CleaningPumpAcc` | FL1 | nie | 0.1 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PUMP.FOR.CLEANING.DCC.PLC` | Pump for cleaning | Deceleration [sec.] | `wMB_CleaningPumpDcc` | FL1 | nie | 0.1 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PUMP.FOR.CLEANING.SPEED.PLC` | Pump for cleaning | Pump speed [Hz] | `wMB_CleaningPumpSpeed` | FL1 | nie | 10 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PUMP.FOR.REFILL.ACC.PLC` | Refill pump | Acceleration [sec.] | `wMB_SlideVacumPumpAcc` | FL1+FL2 | nie | 1 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PUMP.FOR.REFILL.DCC.PLC` | Refill pump | Deceleration [sec.] | `wMB_SlideVacumPumpDcc` | FL1+FL2 | nie | 1 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `PUMP.FOR.REFILL.SPEED.PLC` | Refill pump | Pump speed [Hz] | `wMB_SlideVacumPumpSpeed` | FL1+FL2 | nie | 10 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `MECH.PARAM.AUTO.CLEAN.SPRAYBALL.TIME` | Tank cleaning | Time of cleaning the tank through each sprayball [s] | `wMB_TankClean_SprayballCleanTime` | FL1+FL2 | nie | 5 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
| `MECH.PARAM.AUTO.CLEAN.TANK.CLEANING.VALVE.TIME` | Tank cleaning | Air pressure valve cleaning time [min] | `wMB_PressureValueForCleaning` | FL1+FL2 | nie | 5 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `MECH.PARAM.AUTO.CLEAN.TANK.NUMBER` | Tank cleaning | Number of cleaning cycle repeatings  | `wMB_TankClean_CyclesNumber` | FL1+FL2 | nie | 3 | nieużywany w PLC (brak zmiennej lub odwołań) |
| `MECH.PARAM.AUTO.CLEAN.TANK.SPRAYBALL.TIME` | Tank cleaning | Time of cleaning the tank through sprayball [s] | `wMB_TankClean_SprayballCleanTime` | FL1+FL2 | nie | 10 | duplikat: pisze do tego samego rejestru co aktywny parametr (kolizja przy ładowaniu receptury) |
