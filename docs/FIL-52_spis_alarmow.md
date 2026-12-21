# FIL-52: spis alarmów FL1 / FL2 (Alarm czy Warning)

Stan kodu: 21.12.2026 (main). Źródła: `MB_StateAlarm_MFill` (słowa filler `wMBErr0..9`, HMI `[FLn]401003..401012`), `MB_StateAlarmTank` (`g_W_Tank_MBErr0..4`, HMI `[PTANKn]400003..400007`), teksty z `HMI config/alarms.xml`. Układ bitów w FL1 i FL2 jest identyczny; teksty w tabeli są z węzłów FL1/PTANK1.

## Jak działają alarmy dziś

- Każdy ustawiony bit w słowach alarmowych daje `xMBErr_FAULT` (filler) albo `xTank_MBErr_FAULT` (zbiornik) – `ALARMS` / `ALARMS_TANK`, `ALR_SET`.
- `machine.state.globalAlarm := xMBErr_FAULT OR xTank_MBErr_FAULT` (`worker_machine`). To zatrzymuje produkcję (WORK_ALL, PackML), przerywa sekwencje mycia/odpowietrzania, napędy zbiornika i pompę, a do MC12 i PDP idzie `globalAlarm`.
- Bity zbiorcze (nie są osobnymi alarmami, pominięte w tabelach): `xMBErr_FAULT` (401003.0), `xTank_MBErr_FAULT` (400003.0), `xMBErr_Ext_Err` (401003.15) i `xTank_MBErr_Ext_Err` (400003.15) – ustawiane przez `ALR_SET` z `wErr0_SET.15`.
- Bity są zatrzaskiwane i kasowane przyciskiem Reset / `wErrN_CLR` z HMI.
- Klasa Warning (od 21.12.2026): słowo `wMBWarn0` (%MW1012, HMI 401013), kasowanie `wWarn0_CLR` (%MW9012, HMI 409013). Na HMI `Type="WARN"`. Warning ma taką samą budowę jak alarm (bit statusu + kasowanie, zatrzaskiwany), ale **nie** wchodzi do `xMBErr_FAULT` / `globalAlarm`. Wolne bity: `wMBWarn0.6`–`.15`.

Podsumowanie: 211 bitów alarmowych; **140 ustawianych w kodzie** (FL1 lub FL2), **71 nigdy nieustawianych** (martwe – lista na końcu).

Decyzja 21.12.2026: propozycje Warning przyjęte, poza `xTank_MBErr_TankLevelSensorOFF` i `xTank_MBErr_TankFull`, które zostają alarmami. Pozostałe aktywne alarmy zostają alarmami. Wdrożone: słowo `wMBWarn0` (%MW1012, HMI 401013), szczegóły w `HMI_zmiany.md`.

Legenda propozycji: **W** – proponuję Warning, **W?** – kandydat, do decyzji, A – zostaje alarmem, A? – raczej alarm, do decyzji. Kolumna „Decyzja” – do wypełnienia.

## 1. Kandydaci na Warning (skrót)

| Adres HMI | Zmienna | Tekst HMI | Propozycja | Uzasadnienie | Decyzja |
|---|---|---|---|---|---|
| 401003.6 | `xMBErr_TampTime` | FL1.ALARM.6 Maximal dosing time exceeded | **W** | Błąd cyklu dozowania / zliczania jednej dyszy (`err_DosingCycle`, `err_FlowmeterCount`). Maszyna może pracować dalej, a produkt z tej dyszy oznaczyć jako nie-OK (`ProductOk`, podpunkt FIL-52). | **Warning** |
| 401004.10 | `xMBErr_DosingCycle` | FL1.ALARM.26 Nozzles cycle time exceeded | **W?** | Przekroczony czas cyklu modułu dozującego. Dziś przerywa start dozowania. Jako Warning tylko razem z oznaczeniem produktu jako nie-OK. | **Warning** |
| 401012.3 | `xMBErr_FestoCPX` | FL1.ALARM.147 Festo CPX 380A1 sensors-valves error | **W?** | Diagnostyka modułu Festo CPX (np. zwarcie kanału). Zależy od kodu diagnostyki – część to tylko ostrzeżenia. Do sprawdzenia w `worker_CPX_diagnosis`. | **Warning** |
| 401012.4 | `xMBErr_FestoCPX_Burkert1` | FL1.ALARM.148 Festo CPX 392A1 Burkert 1-16 error | **W?** | Jak wyżej, CPX Bürkertów 1–16. | **Warning** |
| 401012.5 | `xMBErr_FestoCPX_Burkert2` | FL1.ALARM.149 Festo CPX 392A2 Burkert 17-32 error | **W?** | Jak wyżej, CPX Bürkertów 17–32. | **Warning** |
| 400003.2 | `xTank_MBErr_TempOvr` | PTANK1.ALARM.2 Temperature too high | **W** | Temperatura w zbiorniku ≥ 50 °C przez 5 s. Informacja procesowa, nie zagrożenie dla maszyny. | **Warning** |
| 400003.5 | `xTank_MBErr_TankFull` | PTANK1.ALARM.5 Liquid level in the tank exceeded maximum level | A? | Przekroczony maksymalny poziom w zbiorniku. Jeśli reakcją jest tylko zamknięcie zasilania, może być W. | Alarm |
| 400004.0 | `xTank_MBErr_TankLevelSensorOFF` | PTANK1.ALARM.16 Increasing level error - check supply flow or tank level sensor | **W** | Poziom w zbiorniku nie rośnie mimo podawania – sprawdzić zasilanie produktem. Produkcja może trwać, dopóki jest produkt; brak produktu i tak zatrzyma maszynę. | Alarm |

## 1a. Kandydaci na nowe ostrzeżenia (do decyzji, bez zmian w PLC)

Dane są już w PLC, brakuje tylko bitu w `wMBWarn0` (wolne `.6`–`.15`) i wpisu `Type="WARN"` w `alarms.xml`. Stan analizy: 21.12.2026.

| # | Ostrzeżenie (propozycja tekstu) | Źródło w PLC | Co dziś | Propozycja | Decyzja |
|---|---|---|---|---|---|
| 1 | No communication with CIP station | `CIP_CommOk = FALSE` (`worker_CIP_Comm`, FIL-50c: brak heartbeatu stacji CIP) | Sygnały CIP są zerowane, na HMI nic nie widać. Mycie stoi bez komunikatu. | **W**: ostrzeżenie zawsze, gdy brak heartbeatu (także poza myciem). Zatrzaskiwane; kasowanie dopiero po powrocie komunikacji. | |
| 2 | Burkert n: out of specification / warning | `vBurkPos[n].sw.Out_Of_specification` (NAMUR 3), `sw.Warning` (NAMUR 4); od FIL-61 dekodowane poprawnie | Nieużywane. | **W**: jeden bit zbiorczy „Burkert warning” + numer dyszy w tekście dynamicznym (jak `DynamicTextNumber`). | |
| 3 | Burkert n: maintenance required | `sw.Maintenance_required` (NAMUR 2) | Blokuje komendy zaworu (`openValve`, `setPosition`, `startDosing`, `closeValve`) tak jak `sw.Error`, ale bez komunikatu. Dysza po cichu nie dozuje. | **W?** albo alarm: do decyzji, czy NAMUR 2 ma dalej blokować zawór. Jeśli tak, potrzebny komunikat (dziś go nie ma). | |
| 4 | Burkert n: dose correction at limit | `correctionValves[n] = CorrectPositions.param.maxCorr` (`worker_positioner_valves`) | Korekta przestaje rosnąć, dysza nie osiąga czasu docelowego. Bez komunikatu. | **W**: bit zbiorczy + numer dyszy. Wskazuje zużycie / zatkanie dyszy, zanim dojdzie do `Maximal dosing time exceeded`. | |
| 5 | PSE drive warning (centring, camera motor) | `FB_PSE325_MOTOR.sWarningText`: temperatura, brak zasilania, alarm zewnętrzny, komenda poza limitami | Tekst nieużywany. Błędy napędu idą jako alarmy `xMBErr_pseFillerCentr_*`. | **W?**: tylko stany, które nie zatrzymują ruchu (np. „Command rejected - target outside limits”). Pozostałe zostają alarmami. Mała wartość, do decyzji. | |
| 6 | HMI not ready | `xMBErr_HMI_No_RDY` (martwy, sekcja 3); HMI co 2 s zapisuje `wMBStr_ClearAck.4` (fun.xml INTERVAL) | Bit nigdy nie jest ustawiany. | **W?**: ostrzeżenie (na PDP / MC), gdy HMI przestaje odświeżać `ClearAck.4`. Na samym HMI niewidoczne, więc sens tylko z przekazaniem dalej. | |

Uwagi:
- Alarmy z błędami pojedynczych dysz (`wMBDos_Err1/2_Nxx`, ekran dozowania) są osobne i nie wchodzą do `xMBErr_FAULT`, więc już działają jak ostrzeżenia.
- Brak produktu w zbiorniku (`xMBHoldUp_TankLowLevel`) jest pokazywany jako blokada (`FUN.WINDOW.BLOCK`), nie jako alarm. Bez zmian.

## 2. Wszystkie aktywne alarmy

| Adres HMI | Zmienna PLC | Tekst HMI | Ustawiany w | FL2 | Propozycja | Decyzja |
|---|---|---|---|---|---|---|
| 401003.2 | `xMBErr_NozzleAxis` | Filling pipes servodrive 52M1 error | `WORK_ALL`, `worker_filler`, `worker_nozzle_for_clean` | tak | A | |
| 401003.3 | `xMBErr_NozzlePositioning` | Filling pipes servodrive 52M1 error. Initialization not possible. | `MAN_AX_PUSH_POS`, `MAN_INIT` | tak | A | |
| 401003.6 | `xMBErr_TampTime` | Maximal dosing time exceeded | `errorHandling` | tak | **W** | **Warning** |
| 401003.7 | `xMBErr_LightCurtain` | Nozzle raised | `MAN_AX_NOZZLES`, `MAN_WORK_MFILL`, `worker_filler`, `worker_nozzle_for_clean` | tak | A | |
| 401003.9 | `xMBErr_TankFL1_AirPressure` | Tank filler 1 - air pressure out of range | `worker_machine` | nie (tylko FL1) | A | |
| 401003.10 | `xMBErr_AirPressure` | Air pressure out of range | `resetting`, `worker_machine` | tak | A | |
| 401003.11 | `xMBErr_TankFL2_AirPressure` | FTank filler 2 - air pressure out of range | `worker_machine` | nie (tylko FL1) | A | |
| 401003.12 | `xMBErr_EMRG_STOP` | EMERGENCY STOP! Release emergency button and press reset switch | `MOTIONS_INIT`, `WORK_ALL` | tak | A | |
| 401004.1 | `xMBErr_DripTray` | Dripping tray error | `MAN_INIT`, `WORK_TST_DOSING`, `worker_filler`, `worker_nozzle_for_clean` | tak | A | |
| 401004.2 | `xMBErr_TankOverfill` | Buffer tank overflowed | `WORK_TANK_DRIVES` | tak | A | |
| 401004.3 | `xMBErr_ModDoz_NOT_Rdy` | Dosing module not ready | `WORK_TST_DOSING`, `worker_filler` | tak | A | |
| 401004.4 | `xMBErr_ModDoz_Err` | — (wyłączony w HMI) | `WORK_TST_DOSING` | tak | A | |
| 401004.5 | `xMBErr_PozCentr` | Positioner initialization error | `MAN_AX_NOZZLES`, `MAN_INIT` | tak | A | |
| 401004.6 | `xMBErr_Centr` | Positioner drive error | `worker_nozzle_for_clean` | tak | A | |
| 401004.9 | `xMBErr_NoLiquid` | No liquid in infeed pump | `WORK_TST_DOSING`, `worker_filler`, `worker_pump` | tak | A | |
| 401004.10 | `xMBErr_DosingCycle` | Nozzles cycle time exceeded | `worker_filler` | tak | **W?** | **Warning** |
| 401004.12 | `xMBErr_CentrLightCurtain` | Centring device not closed properly | `worker_filler` | tak | A | |
| 401004.13 | `xMBErr_MainAirValveFault` | Main air valve fault. Check valve | `worker_machine` | nie (tylko FL1) | A | |
| 401004.14 | `xMBErr_TankFL1AirValveFault` | Tank filler 1 air valve fault. Check valve | `worker_machine` | nie (tylko FL1) | A | |
| 401004.15 | `xMBErr_TankFL2AirValveFault` | Tank filler 2 air valve fault. Check valve | `worker_machine` | nie (tylko FL1) | A | |
| 401005.2 | `xMBErr_BreakValveAirPressureFL1` | Filler 1 break valve - air pressure out of range | `worker_machine` | nie (tylko FL1) | A | |
| 401005.3 | `xMBErr_BreakValveAirPressureFL2` | Filler 2 break valve - air pressure out of range | `worker_machine` | nie (tylko FL1) | A | |
| 401005.11 | `xMBErr_pseFillerCentr_L` | PSE Filler left centering drive 98M4 error | `pseCentrFiller` | nie (tylko FL1) | A | |
| 401005.12 | `xMBErr_pseFillerCentr_M` | PSE Filler middle centering drive 98M3 error | `pseCentrFiller` | nie (tylko FL1) | A | |
| 401005.13 | `xMBErr_pseFillerCentr_R` | PSE Filler right centering drive 98M2 error | `pseCentrFiller` | nie (tylko FL1) | A | |
| 401005.14 | `xMBErr_pseFillerCentr_MissingPwr` | PSE Filler centering drive missing power | `pseCentrFiller` | nie (tylko FL1) | A | |
| 401005.15 | `xMBErr_pseFillerCentr_PosDifference` | PSE Filler centering drive - motors in diffrent position | `pseCentrFiller` | nie (tylko FL1) | A | |
| 401006.0 | `xMBErr_PushMotorTimeout` | Pushing servodrive 54M1 error during operation - timeout | `MAN_INIT` | nie (tylko FL1) | A | |
| 401006.1 | `xMBErr_PushMotorSafety` | Pushing servodrive 54M1 error. Push move is not safety. | `MAN_INIT` | nie (tylko FL1) | A | |
| 401007.0 … 401008.15 | `xMBErr_Nozzle01_Burkert` … `xMBErr_Nozzle32_Burkert` (32) | Burkert n positioner valve error | `mapOutputs` | tak | A | |
| 401009.0 … 401010.15 | `xMBErr_Nozzle01_Extended` … `xMBErr_Nozzle32_Extended` (32) | Nozzle n raised | `MAN_AX_NOZZLES`, `MAN_WORK_MFILL`, `POU_Tank_Main`, `worker_filler`, `worker_nozzle_for_clean` | tak | A | |
| 401011.0 | `xMBErr_HNozzleDriveAxis` | Horizontal nozzle drive 54M1 axis error | `MAN_INIT`, `MOTIONS_DRIVES` | tak | A | |
| 401011.1 | `xMBErr_HNozzleDriveTimeOut` | Horizontal nozzle drive 54M1 timeout | `MAN_INIT` | tak | A | |
| 401011.2 | `xMBErr_HNozzleDriveTorque` | Horizontal nozzle drive 54M1 overload | `MOTIONS_DRIVES` | tak | A | |
| 401011.3 | `xMBErr_HNozzleDriveSafetySensor` | Horizontal nozzle drive 54M1 stop - no safety sensor signal | `MAN_INIT` | tak | A | |
| 401011.5 | `xMBErr_CommErrorFL1` | Communication error with Filler 2 | `worker_mc_filler` | tak | A | |
| 401011.6 | `xMBErr_CommErrorPDP` | Communication error with PDP | `worker_mc_filler` | tak | A | |
| 401011.7 | `xMBErr_CommErrorMC` | Communication error with MC | `worker_mc_filler` | tak | A | |
| 401011.8 | `xMBErr_DosingTimeVenting` | Venting time exceeded, product flow not achieved | `worker_autoVenting` | tak | A | |
| 401011.9 | `xMBErr_NoFlowDuringVenting` | No flow during venting | `worker_autoVenting` | tak | A | |
| 401011.12 | `xMBErr_OtherFillerInWrongPos` | Filler 2 in collision position - please change position of filler 2 | `MAN_INIT` | tak | A | |
| 401011.13 | `xMBErr_BurkerInitFault` | Burker valve init fault | `MAN_INIT`, `resetting` | tak | A | |
| 401011.14 | `xMBErr_WorkModeSetFault` | Filling mode filler 1 and 2 wrong setting | `resetting` | tak | A | |
| 401011.15 | `xMBErr_PSERotatorCamera` | PSE rotator camera drive 98M1 error | `resetting` | nie (tylko FL1) | A | |
| 401012.0 | `xMBErr_CenterDeviceOpenSensor` | Center device - no signal from open sensors | `worker_actuators` | tak | A | |
| 401012.1 | `xMBErr_CenterDeviceCloseSensor` | Center device - no signal from close sensors | `worker_actuators` | tak | A | |
| 401012.2 | `xMBErr_LeakDetection` | Leak detection - please check all nozzles | `errorHandling` | tak | A | |
| 401012.3 | `xMBErr_FestoCPX` | Festo CPX 380A1 sensors-valves error | `worker_CPX_diagnosis` | tak | **W?** | **Warning** |
| 401012.4 | `xMBErr_FestoCPX_Burkert1` | Festo CPX 392A1 Burkert 1-16 error | `worker_CPX_diagnosis` | tak | **W?** | **Warning** |
| 401012.5 | `xMBErr_FestoCPX_Burkert2` | Festo CPX 392A2 Burkert 17-32 error | `worker_CPX_diagnosis` | tak | **W?** | **Warning** |
| 401012.15 | `xMBErr_Tank_HHLevelSesnor` | Tank overflowed - HH level sensor activated | `POU_Tank_Main` | tak | A | |
| 400003.2 | `xTank_MBErr_TempOvr` | Temperature too high | `MB_StateTank` | tak | **W** | **Warning** |
| 400003.5 | `xTank_MBErr_TankFull` | Liquid level in the tank exceeded maximum level | `WORK_CTRL_LEVEL` | tak | A? | Alarm |
| 400004.0 | `xTank_MBErr_TankLevelSensorOFF` | Increasing level error - check supply flow or tank level sensor | `ALARMS_TANK` | tak | **W** | Alarm |
| 400004.6 | `xTank_MBErr_RinseValveY_O` | Rinse valve Y open error | `worker_tank_valves` | tak | A | |
| 400004.7 | `xTank_MBErr_RinseValveY_C` | Rinse valve Y close error | `worker_tank_valves` | tak | A | |
| 400005.0 | `xTank_MBErr_TankDrainValve_I_O` | Tank drain valve F open error | `worker_tank_valves` | tak | A | |
| 400005.1 | `xTank_MBErr_TankDrainValve_I_C` | Tank drain valve F close error | `worker_tank_valves` | tak | A | |
| 400005.2 | `xTank_MBErr_CIPValve_T_O` | CIP valve T open error | `worker_tank_valves` | tak | A | |
| 400005.3 | `xTank_MBErr_CIPValve_T_C` | CIP valve T close error | `worker_tank_valves` | tak | A | |
| 400005.4 | `xTank_MBErr_CleaningValve_O_O` | Manifold cleaning valve O open error | `worker_tank_valves` | tak | A | |
| 400005.5 | `xTank_MBErr_CleaningValve_O_C` | Manifold cleaning valve O close error | `worker_tank_valves` | tak | A | |
| 400005.6 | `xTank_MBErr_CleaningValve_P_O` | Manifold cleaning valve P open error | `worker_tank_valves` | tak | A | |
| 400005.7 | `xTank_MBErr_CleaningValve_P_C` | Manifold cleaning valve P close error | `worker_tank_valves` | tak | A | |
| 400005.8 | `xTank_MBErr_CleaningValve_R_O` | Manifold cleaning valve R open error | `worker_tank_valves` | tak | A | |
| 400005.9 | `xTank_MBErr_CleaningValve_R_C` | Manifold cleaning valve R close error | `worker_tank_valves` | tak | A | |
| 400005.10 | `xTank_MBErr_CleaningValve_S_O` | Manifold cleaning valve S open error | `worker_tank_valves` | tak | A | |
| 400005.11 | `xTank_MBErr_CleaningValve_S_C` | Manifold cleaning valve S close error | `worker_tank_valves` | tak | A | |
| 400005.12 | `xTank_MBErr_CollectorDrainValve_J_O` | Colector drain valve J1 open error (od FIL-63 zawór J; tekst HMI bez zmian) | `worker_tank_valves` | tak | A | |
| 400005.13 | `xTank_MBErr_CollectorDrainValve_J_C` | Colector drain valve J1 close error | `worker_tank_valves` | tak | A | |
| 400005.14 | `xTank_MBErr_ProductFeedingValve_A_O` | Inlet valve A open error | `worker_tank_valves` | tak | A | |
| 400005.15 | `xTank_MBErr_ProductFeedingValve_A_C` | Inlet valve A close error | `worker_tank_valves` | tak | A | |
| 400006.2 | `xTank_MBErr_InletDrainValve_D_O` | Inlet drain valve D open error | `worker_tank_valves` | tak | A | |
| 400006.3 | `xTank_MBErr_InletDrainValve_D_C` | Inlet drain valve D close error | `worker_tank_valves` | tak | A | |
| 400006.6 | `xTank_MBErr_ManifoldValve_N_O` | Manifold valve N open error | `worker_tank_valves` | tak | A | |
| 400006.7 | `xTank_MBErr_ManifoldValve_N_C` | Manifold valve N close error | `worker_tank_valves` | tak | A | |
| 400006.12 | `xTank_MBErr_RinseValveZ_O` | Rinse valve Z open error | `worker_tank_valves` | tak | A | |
| 400006.13 | `xTank_MBErr_RinseValveZ_C` | Rinse valve Z close error | `worker_tank_valves` | tak | A | |

## 3. Alarmy martwe (bit nigdy nie jest ustawiany w FL1 ani FL2)

Nie trzeba o nich decydować (Alarm/Warning). Do usunięcia z PLC i HMI przy porządkach (FIL-22).

| Adres HMI | Zmienna PLC | Tekst HMI |
|---|---|---|
| 401003.1 | `xMBErr_PLC` | Lack of communication with HMI |
| 401003.4 | `xMBErr_PumpPositioning` | Piston initialization time exceeded |
| 401003.5 | `xMBErr_ExternalPump` | Maximal pumping time exceeded |
| 401003.8 | `xMBErr_FillerDoor` | Front door open during ACTIVE state |
| 401003.13 | `xMBErr_HMI_No_RDY` | HMI not ready |
| 401004.0 | `xMBErr_Fal_Trn` | Frequency conveyor error |
| 401004.7 | `xMBErr_CollCentrNozzle` | Filling pipes and positioner collision. Reduce filling pipes speed or increase positioner speed |
| 401004.8 | `xMBErr_CollCentrNozzle_Pos` | Filling pipes/positioner movement not possible. Check drive final position |
| 401004.11 | `xMBErr_LiquidSpill` | Fluid in the drain dripping tray (under dosing nozzles) |
| 401005.0 | `xMBErr_SlideVacuumPumpFault` | Rotator R12 vacuum pump drive 90M1 error |
| 401005.1 | `xMBErr_RotatorVacuumPumpFault` | Rotator R34 vacuum pump drive 92M1 error |
| 401005.4 | `xMBErr_FestoCPXCommError` | CPX communication error |
| 401005.5 | `xMBErr_RotatorAxisError` | Rotator servodrive axis error. |
| 401005.6 | `xMBErr_RotatorTimeoutError` | Rotator servodrive timeout error. |
| 401005.7 | `xMBErr_RotatorTorqueError` | Rotator servodrive maximum torque error. |
| 401005.8 | `xMBErr_NoCommCPU` | Communication error with CPU |
| 401005.9 | `xMBErr_NoLiquid_AutoClean` | No liquid in auto cleaning system |
| 401005.10 | `xMBErr_PaxApproachSensor` | Pax approach sensor error - check sensor |
| 401006.2 | `xMBErr_AxisPaxFeeder` | Conveyor servodrive axis error |
| 401006.3 | `xMBErr_PushMotorBadPos` | Conveyor servodrive error. Pushing motor in wrong position. |
| 401006.4 | `xMMErr_OverloadPaxFeeder` | Conveyor servodrive error - overload |
| 401006.5 | `xMBErr_OutSensPaxFeeder` | Conveyor servodrive error - output sensor active |
| 401006.6 | `xMBErr_OutfeedOverflow` | Outfeed overflow |
| 401006.7 | `xMBErr_ServoDV2` | Defective product 2 |
| 401006.8 | `xMMErr_SensNotFoundPaxFeeder` | Conveyor servodrive error - no signal from home sensor |
| 401006.9 | `xMBErr_CapperActive` | Capper machine active during filler initialization |
| 401006.10 | `xMBErr_CapperPush` | Pushing motor in capper in wrong position |
| 401006.11 | `xMBErr_ToMatchPaxes` | Too much paxes in pushing area - remove paxes |
| 401006.12 | `xMBErr_BadPosPaxFeeder` | Pax cage conveyor in wrong position |
| 401006.13 | `xMBErr_Vacum` | No sensor signal from the pusher |
| 401006.14 | `xMBErr_TimeoutPaxFeeder` | Conveyor servodrive error - timeout |
| 401006.15 | `xMBErr_PaxBreak` | Input paxes in wrong position. Check paxes. |
| 401011.4 | `xMBErr_HNozzleDriveCollision` | Horizontal nozzle drive 54M1 collision |
| 400003.1 | `xTank_MBErr_PLC` | — (brak w HMI) |
| 400003.3 | `xTank_MBErr_HeatingTime` | — (brak w HMI) |
| 400003.4 | `xTank_MBErr_CycleTime` | — (brak w HMI) |
| 400003.6 | `xTank_MBErr_PressureNoControl` | Pressure in the tank exceeded maximum value. Check if the pressure sensor is working properly |
| 400003.7 | `xTank_MBErr_TimeOut_AirpressurePump` | — (wyłączony w HMI) |
| 400003.8 | `xTank_MBErr_LeakDetectioMinorPumpAL25MG06` | — (wyłączony w HMI) |
| 400003.9 | `xTank_MBErr_Mixing_Failure_BMS_AL25MG01` | — (wyłączony w HMI) |
| 400003.10 | `xTank_MBErr_Mixing_BKC1_AA02_BMS_BKC1_AA02` | — (wyłączony w HMI) |
| 400003.12 | `xTank_MBErr_EMRG_STOP` | — (wyłączony w HMI) |
| 400003.13 | `xTank_MBErr_HMI_No_RDY` | — (wyłączony w HMI) |
| 400004.2 | `xTank_MBErr_MAX_LEVEL_RINSE_WATERTANK` | — (wyłączony w HMI) |
| 400004.3 | `xTank_MBErr_Alcohol_Over` | — (wyłączony w HMI) |
| 400004.8 | `xTank_MBErr_ProductFeedingBuffertank_O` | — (wyłączony w HMI) |
| 400004.9 | `xTank_MBErr_ProductFeedingBuffertank_C` | — (wyłączony w HMI) |
| 400004.10 | `xTank_MBErr_DrainValveBuffertank_O` | — (wyłączony w HMI) |
| 400004.11 | `xTank_MBErr_DrainValveBuffertank_C` | — (wyłączony w HMI) |
| 400004.12 | `xTank_MBErr_SafetyValveCleaning_O` | — (wyłączony w HMI) |
| 400004.13 | `xTank_MBErr_SafetyValveCleaning_C` | — (wyłączony w HMI) |
| 400004.14 | `xTank_MBErr_RinsewaterPressureControlBuffertank_O` | — (wyłączony w HMI) |
| 400004.15 | `xTank_MBErr_RinsewaterPressureControlBuffertank_C` | — (wyłączony w HMI) |
| 400006.0 | `xTank_MBErr_ProductFeedingValve_L_O` | Inlet valve L open error |
| 400006.1 | `xTank_MBErr_ProductFeedingValve_L_C` | Inlet valve L close error |
| 400007.0 | `g_b_Tank_MBErr_Nozzle1_Valve_O` | — (brak w HMI) |
| 400007.1 | `g_b_Tank_MBErr_Nozzle1_Valve_C` | — (brak w HMI) |
| 400007.2 | `g_b_Tank_MBErr_Nozzle2_Valve_O` | — (brak w HMI) |
| 400007.3 | `g_b_Tank_MBErr_Nozzle2_Valve_C` | — (brak w HMI) |
| 400007.4 | `g_b_Tank_MBErr_Nozzle3_Valve_O` | — (brak w HMI) |
| 400007.5 | `g_b_Tank_MBErr_Nozzle3_Valve_C` | — (brak w HMI) |
| 400007.6 | `g_b_Tank_MBErr_Nozzle4_Valve_O` | — (brak w HMI) |
| 400007.7 | `g_b_Tank_MBErr_Nozzle4_Valve_C` | — (brak w HMI) |
| 400007.8 | `g_b_Tank_MBErr_Nozzle5_Valve_O` | — (brak w HMI) |
| 400007.9 | `g_b_Tank_MBErr_Nozzle5_Valve_C` | — (brak w HMI) |
| 400007.10 | `g_b_Tank_MBErr_Nozzle6_Valve_O` | — (brak w HMI) |
| 400007.11 | `g_b_Tank_MBErr_Nozzle6_Valve_C` | — (brak w HMI) |
| 400007.12 | `g_b_Tank_MBErr_Nozzle7_Valve_O` | — (brak w HMI) |
| 400007.13 | `g_b_Tank_MBErr_Nozzle7_Valve_C` | — (brak w HMI) |
| 400007.14 | `g_b_Tank_MBErr_Nozzle8_Valve_O` | — (brak w HMI) |
| 400007.15 | `g_b_Tank_MBErr_Nozzle8_Valve_C` | — (brak w HMI) |

Uwaga: alarmy z błędami pojedynczych dysz (`wMBDos_Err1/2_Nxx`, ekran dozowania) to osobne słowa, poza tym spisem – nie wchodzą do `xMBErr_FAULT`.
