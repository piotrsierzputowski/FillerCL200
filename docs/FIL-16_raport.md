# FIL-16 – raport z usuwania zakomentowanego kodu

Commity: `95ca35b` (FL1), `c6d5583` (FL2). Aktywny kod jest identyczny jak przed zmianą (porównanie tokenów poza komentarzami w każdym pliku). Numery linii dotyczą wersji **przed** zmianą (commit `c6c2f6f`), a tekst pokazuje linię z usuniętym komentarzem.

| | FL1 | FL2 |
|---|---|---|
| Bloki zakomentowanego kodu | 618 | 589 |
| Fragmenty w aktywnych liniach | 181 | 159 |
| Usunięte linie | ok. 2,8 tys. | ok. 2,5 tys. |
| Pliki | 195 | 178 |

## 1. Do sprawdzenia: wartość na sztywno zamiast parametru

Aktywna linia ma stałą, a usunięty komentarz zawierał wyrażenie z parametrem lub rejestrem HMI. To mogą być wartości testowe, które zostały w kodzie. Kandydaci do FIL-19 (magiczne liczby).

| Projekt | Plik | Linia | Linia przed zmianą |
|---|---|---|---|
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 256 | `iCycleCount:=5;//param.testCycles;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1048 | `iCycleCount:=5;//param.testCycles;` |
| FL1 | `TASK/worker_nozzle_for_clean.prg.st` | 50 | `machine.nozzlePosCleaning.param.NozzlesOutSpeed		:= 500.0;//wMB_ServoPush_SpeedWait;//500.0;` |
| FL1 | `TASK/worker_nozzle_for_clean.prg.st` | 51 | `machine.nozzlePosCleaning.param.NozzlesInSpeed		:= 500.0;//wMB_ServoPush_SpeedWait;//1000.0;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 256 | `iCycleCount:=5;//param.testCycles;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1048 | `iCycleCount:=5;//param.testCycles;` |
| FL2 | `TASK/worker_nozzle_for_clean.prg.st` | 49 | `machine.nozzlePosCleaning.param.NozzlesOutSpeed		:= 500.0;//wMB_ServoPush_SpeedWait;//500.0;` |
| FL2 | `TASK/worker_nozzle_for_clean.prg.st` | 50 | `machine.nozzlePosCleaning.param.NozzlesInSpeed		:= 500.0;//wMB_ServoPush_SpeedWait;//1000.0;` |
| FL1 | `FBs_POU/FB_POS_VALVE/FB_POS_CORRECTION.fb.st` | 41 | `diff_procentage:= 1;//(targetFlow / AvgFlowSpeed[idx]) * 2;` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_NOZZLES/FB_CLEAN_NOZZLES.fb.st` | 60 | `timWaitAfterEmpting			:= T#5s;//REAL_TO_TIME (param.timeAfterEmptying * 1000);` |
| FL1 | `MACHINE_PackOS/worker_PackOS.prg.st` | 74 | `MachinePackTag.Status.CurMachSpeed		:= 0.0;//WORD_TO_REAL (wFillerPerformance);` |
| FL1 | `TASK_ROTATOR/worker_pse_rotator.prg.st` | 53 | `rotatorMachine.pseRotatorCamera.param.negMoveLimit				:= -1000;//:= 0; //setup according TO mode (work, homing` |
| FL2 | `FBs_POU/FB_POS_VALVE/FB_POS_CORRECTION.fb.st` | 43 | `diff_procentage:= 1;//(targetFlow / AvgFlowSpeed[idx]) * 2;` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_NOZZLES/FB_CLEAN_NOZZLES.fb.st` | 60 | `timWaitAfterEmpting			:= T#5s;//REAL_TO_TIME (param.timeAfterEmptying * 1000);` |
| FL2 | `MACHINE_PackOS/worker_PackOS.prg.st` | 74 | `MachinePackTag.Status.CurMachSpeed		:= 0.0;//WORD_TO_REAL (wFillerPerformance);` |

## 2. Wyłączone fragmenty warunków

Fragmenty `AND …` / `OR …` wycięte komentarzem z warunków `IF`/`ELSIF`. Były decyzją projektową, warto potwierdzić, że mają zostać wyłączone.

| Projekt | Plik | Linia | Linia przed zmianą |
|---|---|---|---|
| FL1 | `FBs_POU/FB_FILLER/FB_FILLER.fb.st` | 107 | `IF enable AND (NOT extError) AND xStartFiller (*AND (NOT cycleEnd)*) THEN` |
| FL1 | `FBs_POU/FB_FILLER/FB_FILLER.fb.st` | 157 | `IF param.dosingON AND (tankPressureLevel.state.tankLowLevel (*OR prodEnd*) OR lowlevelIgnore) AND pressureOK A` |
| FL1 | `FBs_POU/FB_NOZZLE_POS_CLEAN/FB_NOZZLE_POS_CLEAN.fb.st` | 53 | `IF enable AND (NOT extError) AND xStartCleanPos (*AND (NOT cycleEnd)*) THEN` |
| FL1 | `FBs_POU/FB_NOZZLE_POS_CLEAN/FB_NOZZLE_POS_CLEAN.fb.st` | 61 | `ELSIF enable AND (NOT extError) AND xStartBack (*AND (NOT cycleEnd)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_BLOW_NOZZLES/FB_BLOW_NOZZLES.fb.st^/workNozzlesBlowing.meth.st` | 33 | `IF CIP_input.CIP_Route_ok AND CIP_input.CIP_BlowReady THEN //AND CIP_input.CIP_Ready THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 82 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 107 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 146 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 165 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 194 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 226 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 243 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 259 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 291 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 308 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 324 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 356 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 374 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 390 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 422 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 440 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 456 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 488 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 77 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 229 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 250 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 276 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 299 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 319 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 359 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 375 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 395 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 435 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 487 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 573 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL1 | `FILLER_CLEANING/FB_TANK_EMPYTING/FB_TANK_EMPTYING.fb.st^/workEmptying.meth.st` | 27 | `IF CIP_input.CIP_Route_ok (*AND CIP_input.CIP_Ready*) AND CIP_input.CIP_Purge_ready THEN` |
| FL1 | `MANUAL/MAN_NOZZLES_CENTR.prg.st` | 22 | `IF xMBRun_Go_Step_NozzlesUp (*AND xIn_TrayInSens*) THEN` |
| FL1 | `MANUAL/MAN_TEST_FILLER.prg.st` | 37 | `IF (NOT machine.state.active) (*AND machine.state.initializationStatus*) AND xDemoWork THEN` |
| FL1 | `MANUAL/MAN_WORK_MFILL.prg.st` | 303 | `IF  g_b_Zn_EN_MAN_WORKS AND xMBRun_CENTR_GD_EN (*AND xIn_TrayInSens*) THEN` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 163 | `IF tankVolume.state.tankLowLevel THEN // IF low level, do NOT open F valve to drop first phase, wait for minim` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 167 | `ELSE  // IF NO low level, drop first mixed phase through valve F, then wait for minimum level - go to 80 - NOT` |
| FL1 | `PRESSURE_TANK/FB_OIL_FLUSH/FB_OIL_FLUSH.fb.st` | 339 | `IF (*NOT CIP_input.CIP_OilFlushStarted AND*) tankVolume.state.tankActlevel < 1 THEN` |
| FL1 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st^/work_down.meth.st` | 74 | `IF (NOT xStart) THEN// OR xMaxPressureExceeded THEN` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1354 | `IF xMBPar_BurkertCorrection_Enable AND xMBPar_DosingON (*AND NOT xMB_AutoVentingStart*) THEN` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_tank_pressure.prg.st` | 27 | `IF xMB_NozzlesAutoClean (*OR  xMB_AutoCleaning*) OR xMB_ConnectionTankAutoClean OR xMB_RefillingTank OR xMB_Pr` |
| FL1 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 115 | `IF xOut_ProductFeedingBuffertank (*OR machine.tankVolume.state.outSprayBall*) THEN` |
| FL1 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_END_CYCLE.prg.st` | 54 | `IF (wMB_MaxDosingRepeatAfterTankEnd < 1) THEN// OR (wMB_MaxDosingRepeatAfterTankEnd > 10) THEN` |
| FL1 | `SAFETY/FB_KeysLampModule.fb.st` | 33 | `IF (NOT xEstopOK) (*AND (NOT xGuardOK)*) AND (NOT es_Active) THEN` |
| FL1 | `SAFETY/worker_safety_hmi.prg.st` | 98 | `IF machine.safetyStatus.estopComplete (*AND machine.safetyStatus.doorsComplete*) THEN` |
| FL1 | `TASK_FLOWMETER/FBs_PLC_DOSING/FB_PLC_NOZZLE_DOSING/FB_PLC_NozzleDosing.fb.st^/work_leakDetection.meth.st` | 67 | `ELSE//ELSIF nozzleValve OR xStartDosing OR disableLeakDetection THEN` |
| FL1 | `TASK_PACKML_FL/worker_Filler_packTagStCtrl.prg.st` | 153 | `IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) (*AND	machine.pack` |
| FL1 | `TASK_PACKML_ROT/worker_Rotator_PML_station_ctrl.prg.st^/States/starting.meth.st` | 15 | `IF rotatorMachine.state.initializationStatus (*AND machine.rotator_packML_u2.state.workState.idle*) THEN` |
| FL2 | `FBs_POU/FB_FILLER/FB_FILLER.fb.st` | 107 | `IF enable AND (NOT extError) AND xStartFiller (*AND (NOT cycleEnd)*) THEN` |
| FL2 | `FBs_POU/FB_FILLER/FB_FILLER.fb.st` | 157 | `IF param.dosingON AND (tankPressureLevel.state.tankLowLevel (*OR prodEnd*) OR lowlevelIgnore) AND pressureOK A` |
| FL2 | `FBs_POU/FB_NOZZLE_POS_CLEAN/FB_NOZZLE_POS_CLEAN.fb.st` | 53 | `IF enable AND (NOT extError) AND xStartCleanPos (*AND (NOT cycleEnd)*) THEN` |
| FL2 | `FBs_POU/FB_NOZZLE_POS_CLEAN/FB_NOZZLE_POS_CLEAN.fb.st` | 61 | `ELSIF enable AND (NOT extError) AND xStartBack (*AND (NOT cycleEnd)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_BLOW_NOZZLES/FB_BLOW_NOZZLES.fb.st^/workNozzlesBlowing.meth.st` | 33 | `IF CIP_input.CIP_Route_ok AND CIP_input.CIP_BlowReady THEN //AND CIP_input.CIP_Ready THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 82 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 107 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 146 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 165 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 194 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 226 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 243 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 259 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 291 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 308 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 324 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 356 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 374 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 390 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 422 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 440 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 456 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 488 | `ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 77 | `ELSIF xAlarm THEN// OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 229 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 250 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 276 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 299 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 319 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 359 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 375 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 395 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 435 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 487 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 573 | `ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN` |
| FL2 | `FILLER_CLEANING/FB_TANK_EMPYTING/FB_TANK_EMPTYING.fb.st^/workEmptying.meth.st` | 27 | `IF CIP_input.CIP_Route_ok (*AND CIP_input.CIP_Ready*) AND CIP_input.CIP_Purge_ready THEN` |
| FL2 | `MANUAL/MAN_TEST_FILLER.prg.st` | 37 | `IF (NOT machine.state.active) (*AND machine.state.initializationStatus*) AND xDemoWork THEN` |
| FL2 | `MODBUS/MB_StartStop.prg.st` | 47 | `IF xMBRun_START_HMI (*OR (ETH_CapperToFiller_StartPulse AND machine.config.startFromCapper)*) THEN` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 163 | `IF tankVolume.state.tankLowLevel THEN // IF low level, do NOT open F valve to drop first phase, wait for minim` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 167 | `ELSE  // IF NO low level, drop first mixed phase through valve F, then wait for minimum level - go to 80 - NOT` |
| FL2 | `PRESSURE_TANK/FB_OIL_FLUSH/FB_OIL_FLUSH.fb.st` | 339 | `IF (*NOT CIP_input.CIP_OilFlushStarted AND*) tankVolume.state.tankActlevel < 1 THEN` |
| FL2 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st^/work_down.meth.st` | 74 | `IF (NOT xStart) THEN// OR xMaxPressureExceeded THEN` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1354 | `IF xMBPar_BurkertCorrection_Enable AND xMBPar_DosingON (*AND NOT xMB_AutoVentingStart*) THEN` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_tank_pressure.prg.st` | 27 | `IF xMB_NozzlesAutoClean (*OR  xMB_AutoCleaning*) OR xMB_ConnectionTankAutoClean OR xMB_RefillingTank OR xMB_Pr` |
| FL2 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 136 | `IF xOut_ProductFeedingBuffertank (*OR machine.tankVolume.state.outSprayBall*) THEN` |
| FL2 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_END_CYCLE.prg.st` | 54 | `IF (wMB_MaxDosingRepeatAfterTankEnd < 1) THEN// OR (wMB_MaxDosingRepeatAfterTankEnd > 10) THEN` |
| FL2 | `SAFETY/FB_KeysLampModule.fb.st` | 33 | `IF (NOT xEstopOK) (*AND (NOT xGuardOK)*) AND (NOT es_Active) THEN` |
| FL2 | `SAFETY/worker_safety_hmi.prg.st` | 102 | `IF machine.safetyStatus.estopComplete (*AND machine.safetyStatus.doorsComplete*) THEN` |
| FL2 | `TASK_FLOWMETER/FBs_PLC_DOSING/FB_PLC_NOZZLE_DOSING/FB_PLC_NozzleDosing.fb.st^/work_leakDetection.meth.st` | 67 | `ELSE//ELSIF nozzleValve OR xStartDosing OR disableLeakDetection THEN` |
| FL2 | `TASK_PACKML_FL/worker_packTagStCtrl.prg.st` | 151 | `IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) (*AND	machine.pack` |
| FL2 | `TASK_PACKML_FL/worker_PML_station_ctrl.prg.st` | 56 | `ELSIF NOT machine.packML_u2.state.stationAborted (*AND machine.packML_u2.state.workMode.auto*) THEN` |

## 3. Pozostałe fragmenty usunięte z aktywnych linii

Głównie stare wartości i numery kroków (np. `distep := 60;//400;`).

| Projekt | Plik | Linia | Linia przed zmianą |
|---|---|---|---|
| FL1 | `ETH_IP_MC_WORK/work_ethIP_mc_in.prg.st` | 69 | `bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW3,8)); //WORD_TO_BYTE (iwEthernetIP_IW3_1 / 16#FF);` |
| FL1 | `ETH_IP_MC_WORK/work_ethIP_mc_out.prg.st` | 61 | `qwEthernetIP_QW5.14:=				machine.filler_station1.state.xFillingInProgress;//fillerMachine.fillerModule.state.r` |
| FL1 | `FBs_POU/FB_EncoderSetPosition_SIII_M262_1v2.fb.st` | 327 | `170:	// return` |
| FL1 | `FBs_POU/FB_POS_VALVE/FB_POS_VALVE.fb.st` | 215 | `setPosTemp.rRealValue:=param.Dosing_phase1_pos;//param.setPosition;` |
| FL1 | `FBs_POU/FB_POS_VALVE/FB_POS_VALVE.fb.st` | 229 | `setPosTemp.rRealValue:=param.Dosing_phase2_pos;//param.setPosition;` |
| FL1 | `FBs_POU/FB_POS_VALVE/FB_POS_VALVE.fb.st` | 243 | `setPosTemp.rRealValue:=param.Dosing_phase3_pos;//param.setPosition;` |
| FL1 | `FBs_POU/FB_ROTATOR_MODULE/FB_ROTATOR_MODULE.fb.st^/moving.meth.st` | 150 | `MC_MoveAbsFB.Position		:= param.rHomePos+param.rTurnPos;//state.actPos+1800.0;//param.rTurnPos;` |
| FL1 | `FBs_POU/FB_ROTATOR_MODULE/FB_ROTATOR_MODULE.fb.st^/moving.meth.st` | 155 | `MC_MoveAbsFB.Position		:= param.rHomePos;//state.actPos-1800.0;//rHomePos;` |
| FL1 | `FBs_POU/FB_UTIL/LIQ_LEVEL_SENS.fb.st` | 25 | `levelValue:= INT_TO_REAL(levelAnalogSignal)/32767*100;//(linearization_a * levelAnalogSignal + linearization_b` |
| FL1 | `FILLER_CLEANING/FB_BLOW_NOZZLES/FB_BLOW_NOZZLES.fb.st` | 70 | `state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;` |
| FL1 | `FILLER_CLEANING/FB_BLOW_NOZZLES/FB_BLOW_NOZZLES.fb.st^/workNozzlesBlowing.meth.st` | 360 | `distep_FB_NozzlesBlowing:= 400;//1000;` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st` | 59 | `state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 50 | `distep_FB_ConnectionClean:= 20;//100;` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 207 | `TON_ConnectionCleaning(IN:= TRUE, PT:=timInletDrainCleaningDuration);//timMainInletValveCleaningDuration);` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 505 | `CIP_output.CIP_open_drain:=FALSE;//TRUE;` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_NOZZLES/FB_CLEAN_NOZZLES.fb.st` | 66 | `state.drain:= vF_TankDrainValve.state.out;// OR machine.vF1_safetyPumpValve.state.out;` |
| FL1 | `FILLER_CLEANING/FB_CLEAN_NOZZLES/FB_CLEAN_NOZZLES.fb.st^/workNozzlesCleaning.meth.st` | 115 | `distep_FB_NozzlesCleaning:= 230;//120;` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st` | 65 | `state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 74 | `distep_FB_TankCleaning:= 300;//200;` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 505 | `CIP_output.CIP_open_drain:=FALSE;//TRUE;` |
| FL1 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 565 | `distep_FB_TankCleaning:= 520;//510;` |
| FL1 | `FILLER_CLEANING/FB_TANK_EMPYTING/FB_TANK_EMPTYING.fb.st` | 70 | `state.drain:= vF_TankDrainValve.state.out;// OR machine.vF1_safetyPumpValve.state.out;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 137 | `distep_AutoCleaning:= 60;//200;//100;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 246 | `distep_AutoCleaning:= 60;//300;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 283 | `distep_AutoCleaning:= 60;//400;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 319 | `distep_AutoCleaning:= 60;//500;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 356 | `ELSIF FillerProcessCom.Command.CurrentFlushStage=5 OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 373 | `distep_AutoCleaning:= 3000;//510;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 377 | `OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.END_PROCESS THEN//OR FillerProcessCom.Co` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 393 | `distep_AutoCleaning:= 60; // distep_AutoCleaning:= 200;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 527 | `distep_AutoCleaning:= 60; //distep_AutoCleaning:= 200;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_blowing.prg.st` | 91 | `distep_NozzleBlowing:= 300;//200;` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 14 | `machine.param.cleaning_param.connectionCleaning_setTankLvlMax					:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffer` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 21 | `machine.param.cleaning_param.tankCleaning_setTankLvlMax							:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 28 | `machine.param.cleaning_param.nozzlesCleaning_setTankLvlMax						:= wMB_SetPointMAX_CLEAN_VolumeMeasureBufferta` |
| FL1 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 29 | `machine.param.cleaning_param.nozzlesCleaning_setTankLvlMin						:= wMB_SetPointMIN_CLEAN_VolumeMeasureBufferta` |
| FL1 | `GV/GVL.gvl` | 21 | `xSercosStat			: BOOL;	// If Sercos bus is running (= state 4) then xSercosStat = TRUE` |
| FL1 | `MACHINE_PackOS/worker_PackOS.prg.st` | 72 | `MachinePackTag.Status.CurMachSpeed		:= rGlobalFillerPerformance;//WORD_TO_REAL (wFillerPerformance);` |
| FL1 | `MACHINE_PackOS/worker_PackOS.prg.st` | 84 | `MachinePackTag.Status.MaterialInterlock[1]	:= TRUE;//(NOT wMBInfoZator_QueOpakMFill);` |
| FL1 | `MACHINE_PackOS/worker_PackOS.prg.st` | 85 | `MachinePackTag.Status.MaterialInterlock[2]	:= TRUE;//(NOT wMBInfoZator_ContainerEmpty);` |
| FL1 | `MACHINE_PackOS/worker_PackOS.prg.st` | 242 | `MachinePackTag.Admin.StopReason.ID:= exceptionData.dExceptionID; //StopReasonIDCalc(wMBErr0, wMBErr1, wMBErr2,` |
| FL1 | `MC12_STATION/FB_StationDataInterface/StationDataInterface_PARAM.struct` | 4 | `xStation 			: BOOL; // Station side := 1, Multicarrier side = 0` |
| FL1 | `MC12_STATION/FB_StationDataInterfaceFiller/StationDataInterfaceFiller_PARAM.struct` | 4 | `xStation 			: BOOL; // Station side := 1, Multicarrier side = 0` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR1.prg.st` | 21 | `rotatorMachine.rotator1Module.param.acc				:= wMB_RotatorAcc*360;// 80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR1.prg.st` | 22 | `rotatorMachine.rotator1Module.param.dcc				:= wMB_RotatorDcc*360;//80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR1.prg.st` | 24 | `rotatorMachine.rotator1Module.param.speed			:= wMB_RotatorSpeed;//5000;//wMB_RotatorSpeed/10;// 1000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR2.prg.st` | 20 | `rotatorMachine.rotator2Module.param.acc					:= wMB_RotatorAcc*360;// 80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR2.prg.st` | 21 | `rotatorMachine.rotator2Module.param.dcc					:= wMB_RotatorDcc*360;//80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR2.prg.st` | 23 | `rotatorMachine.rotator2Module.param.speed				:= wMB_RotatorSpeed;//5000;//wMB_RotatorSpeed/10;// 1000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR3.prg.st` | 20 | `rotatorMachine.rotator3Module.param.acc					:= wMB_RotatorAcc*360;// 80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR3.prg.st` | 21 | `rotatorMachine.rotator3Module.param.dcc					:= wMB_RotatorDcc*360;//80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR3.prg.st` | 23 | `rotatorMachine.rotator3Module.param.speed				:= wMB_RotatorSpeed;//5000;//wMB_RotatorSpeed/10;// 1000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR4.prg.st` | 20 | `rotatorMachine.rotator4Module.param.acc					:= wMB_RotatorAcc*360;// 80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR4.prg.st` | 21 | `rotatorMachine.rotator4Module.param.dcc					:= wMB_RotatorDcc*360;//80000.0;` |
| FL1 | `MOTIONS/MOTIONS_ROTATOR4.prg.st` | 23 | `rotatorMachine.rotator4Module.param.speed				:= wMB_RotatorSpeed;//5000;//wMB_RotatorSpeed/10;// 1000.0;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 124 | `distep_FB_AutoVenting:= 50;//10;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 243 | `distep_FB_AutoVenting:= 120;//300;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 257 | `distep_FB_AutoVenting:= 450;//500;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 268 | `distep_FB_AutoVenting:= 220;//200;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 391 | `ELSE//IF CIP_input.CIP_Purge_ready THEN` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 475 | `ELSE//IF CIP_input.CIP_Purge_ready THEN` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1049 | `distep_FB_AutoVenting:= 450;//500;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1241 | `distep_FB_AutoVenting:= 700;//500;` |
| FL1 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1337 | `distep_FB_AutoVenting:= 850;//810;` |
| FL1 | `PRESSURE_TANK/FB_OIL_FLUSH/FB_OIL_FLUSH.fb.st` | 212 | `distep_FB_OilFlush:= 300;//400;` |
| FL1 | `PRESSURE_TANK/FB_OIL_FLUSH/FB_OIL_FLUSH.fb.st` | 418 | `distep_FB_OilFlush:= 850;//810;` |
| FL1 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st` | 32 | `rDownKp	:REAL:=2000;//20;` |
| FL1 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st` | 33 | `rDownTi 	:REAL:=0.1;//10;` |
| FL1 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st` | 34 | `rDownTd	:REAL:=1;//0.01;` |
| FL1 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st^/work_up.meth.st` | 33 | `timPressureFeedOpen:= param.timAirFeedingValveOpen*30;//*10;` |
| FL1 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st^/work_up.meth.st` | 36 | `timPressureFeedOpen:= param.timAirFeedingValveOpen*15;//*8;` |
| FL1 | `PRESSURE_TANK/FB_TANK_VOLUME/FB_TANK_VOLUME.fb.st^/pumpTimeWork.meth.st` | 33 | `distep_TimeWork:= 0;//20;` |
| FL1 | `PRESSURE_TANK/TANK_AUTO_CLEAN/worker_autoVenting.prg.st` | 40 | `machine.fillerAutoVenting.param.nozzleDelay			:=WORD_TO_REAL(wMB_AutoVentRinseOn)/10;//0.2;` |
| FL1 | `PRESSURE_TANK/TANK_AUTO_CLEAN/worker_autoVenting.prg.st` | 49 | `machine.fillerAutoVenting.param.ventingDose			:= INT_TO_DWORD(20000);//(wMB_VentingDose);` |
| FL1 | `PRESSURE_TANK/TANK_AUTO_CLEAN/worker_autoVenting.prg.st` | 100 | `distep_AutoVenting:= 25;//10;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 37 | `iMax_AdjValvePressureControlBuffertank:= 32767;//15000;// 32000;//11000;//30000;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 38 | `iMin_AdjValvePressureControlBuffertank:= 0;// 4000;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 40 | `iOffset_AdjValvePressureControlBuffertank:= 7500;//22500;//7500;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 42 | `i50_AdjValvePressureControlBuffertank:= 32767;//15000;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 186 | `FL_Pressure	:= wMB_PressureMeasureBuffertank;//%MW3024;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 187 | `FL_Volume	:= wMB_VolumeMeasureBuffertank;//%MW3025;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 188 | `FL_Valves1	:= R403042;//%MW3041;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 189 | `FL_Nozzles1	:= R46009;//%MW6008;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 190 | `FL_Nozzles2	:= R46010;//%MW6009;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 191 | `FL_Valves2	:= R403033;//%MW3032;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 10 | `iMinAnalogInputValue			: INT;		//:= 20;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 11 | `iChangeShapeAnalogInputValue	: INT;		//:= 15780` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 14 | `rACoefficientQuadraticFunLow	: REAL;		//:= 0.0000005795226;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 15 | `rBCoefficientQuadraticFunLow	: REAL;		//:= 0.00275471;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 16 | `rCCoefficientQuadraticFunLow	: REAL;		//:= 5.1;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 17 | `rACoefficientQuadraticFunHigh	: REAL;		//:= -0.0000000160833;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 18 | `rBCoefficientQuadraticFunHigh	: REAL;		//:= 0.004816532;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 19 | `rCCoefficientQuadraticFunHigh	: REAL;		//:= -9;` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 21 | `rMAIN_TANK_CAPACITY_LITER		: REAL;		//:=` |
| FL1 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 34 | `rPressureMeasureBuffertank_Bar:= rPressureMeasureBuffertank_mA/32767*1000;//0.02 * rPressureMeasureBuffertank_` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1387 | `machine.CorrectPositions.param.deadband:=wMB_PosValveCorrDeadband;//10.0;` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1391 | `machine.CorrectPositions.param.dosingTime:=1000.0/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;/` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1394 | `machine.CorrectPositions.param.dosingTime:=1000.0/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;/` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1397 | `machine.CorrectPositions.param.dosingTime:=WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;//dosingtime;` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1401 | `machine.CorrectPositions.param.positionChange:=wMB_PosValveCorrDeltaPos;//0.5;` |
| FL1 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1402 | `machine.CorrectPositions.param.positionChangeProduction:=wMB_PosValveDeltaPosProduction;//0.5;` |
| FL1 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 286 | `machine.connectionCleaning.param.setTankLvlMax					:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;//rSetP` |
| FL1 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 333 | `machine.tankCleaning.param.setTankLvlMin				:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;//rSetPointMIN` |
| FL1 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 378 | `machine.nozzlesCleaning.param.setTankLvlMax			:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;//rSetPointM` |
| FL1 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 379 | `machine.nozzlesCleaning.param.setTankLvlMin			:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;//rSetPointM` |
| FL1 | `TASK/worker_CPX_diagnosis.prg.st` | 23 | `i_xEnable := machine.safetyStatus.fillerRDY,// OR xTestCPX,` |
| FL1 | `TASK/worker_drives.prg.st` | 69 | `machine.center.param.ctrl			:= xMBPar_KontrCentrClose;//TRUE;` |
| FL1 | `TASK/worker_filler.prg.st` | 177 | `fillerMachine.dosingModule.param.maxTimeCylce				:= WORD_TO_REAL(wMB_Plc_DosMaxTimeCycle)/100; //WORD_TO_REAL ` |
| FL1 | `TASK/worker_flow_mfill.prg.st` | 17 | `xQueCondition:= xIn_InputPaxSensor AND xIn_PaxSensor;// AND machine.inputConveyor1.state.runing;` |
| FL1 | `TASK/worker_machine.prg.st` | 165 | `R_TRIG_RstSafetyValve(CLK:= xIn_KeyReset (*OR machine.state.unPackReset*), Q=> );` |
| FL1 | `TASK/worker_machine.prg.st^/worker_stacklight.meth.st` | 16 | `lowMaterial := (NOT tankLowLevel) OR xMB_FirstCycle (*Filler1_Command.MaterialInterlock*) (*AND bunkerSensor*)` |
| FL1 | `TASK_ETHIP/worker_festo_out.prg.st` | 83 | `FL_Out4.9 := xOut_Nozzle[19];//xOut_Nozzle[19];` |
| FL1 | `TASK_ETHIP/worker_festo_out.prg.st` | 85 | `FL_Out4.11 := xOut_Nozzle[20];//xOut_Nozzle[20];` |
| FL1 | `TASK_ETHIP/worker_festo_out.prg.st` | 100 | `FL_Out6.0 := xOut_Nozzle[9];//xOut_Nozzle[9];` |
| FL1 | `TASK_ETHIP/worker_festo_out.prg.st` | 101 | `FL_Out6.1 := xOut_Nozzle[25];//xOut_Nozzle[25];` |
| FL1 | `TASK_FLOWMETER/FBs_PLC_DOSING/FB_PLC_NOZZLE_DOSING/FB_PLC_NozzleDosing.fb.st^/work_nozzleDosing.meth.st` | 248 | `rCalcDose:= rCalcDose + rCorrectionCalc;// + rCorrectionDose;` |
| FL1 | `TASK_PACKML_FL/FB_PackML/FB_PackML_U2/FB_PackML_U2.fb.st^/setStationAborted.meth.st` | 8 | `(*AND NOT state.workState.suspending*) AND NOT state.workState.held` |
| FL1 | `TASK_ROTATOR/worker_pse_rotator.prg.st` | 51 | `rotatorMachine.pseRotatorCamera.param.ratioMillimeters			:= 4026; 	//1964;` |
| FL1 | `TASK_ROTATOR/worker_pse_rotator.prg.st` | 54 | `rotatorMachine.pseRotatorCamera.param.posMoveLimit				:= 1000;//:= 325;//250; //180; //setup according TO mode` |
| FL1 | `TASK_ROTATOR/worker_RotatorPump.prg.st` | 75 | `rotatorMachine.rotator12VacumPump.param.ratio_Hz 		:= 0.6;//0.856021;` |
| FL1 | `TASK_ROTATOR/worker_RotatorPump.prg.st` | 124 | `rotatorMachine.rotator34VacumPump.param.ratio_Hz 		:= 0.6;//0.856021;` |
| FL2 | `ETH_IP_MC_WORK/work_ethIP_mc_in.prg.st` | 65 | `bTempPackMLState:= WORD_TO_BYTE (SHR(iwEthernetIP_IW3,8)); //WORD_TO_BYTE (iwEthernetIP_IW3_1 / 16#FF);` |
| FL2 | `ETH_IP_MC_WORK/work_ethIP_mc_out.prg.st` | 61 | `qwEthernetIP_QW5.14:=				machine.filler_station1.state.xFillingInProgress;//fillerMachine.fillerModule.state.r` |
| FL2 | `ETH_WORK/WORK_ETH_CHG.prg.st` | 62 | `ETH_FL2ToFL1_StartDosingPump:=FALSE;//xOut_ExternalPump;` |
| FL2 | `FBs_POU/FB_EncoderSetPosition_SIII_M262_1v2.fb.st` | 327 | `170:	// return` |
| FL2 | `FBs_POU/FB_POS_VALVE/FB_POS_VALVE.fb.st` | 215 | `setPosTemp.rRealValue:=param.Dosing_phase1_pos;//param.setPosition;` |
| FL2 | `FBs_POU/FB_POS_VALVE/FB_POS_VALVE.fb.st` | 229 | `setPosTemp.rRealValue:=param.Dosing_phase2_pos;//param.setPosition;` |
| FL2 | `FBs_POU/FB_POS_VALVE/FB_POS_VALVE.fb.st` | 243 | `setPosTemp.rRealValue:=param.Dosing_phase3_pos;//param.setPosition;` |
| FL2 | `FBs_POU/FB_UTIL/LIQ_LEVEL_SENS.fb.st` | 25 | `levelValue:= INT_TO_REAL(levelAnalogSignal)/32767*100;//(linearization_a * levelAnalogSignal + linearization_b` |
| FL2 | `FILLER_CLEANING/FB_BLOW_NOZZLES/FB_BLOW_NOZZLES.fb.st` | 70 | `state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;` |
| FL2 | `FILLER_CLEANING/FB_BLOW_NOZZLES/FB_BLOW_NOZZLES.fb.st^/workNozzlesBlowing.meth.st` | 360 | `distep_FB_NozzlesBlowing:= 400;//1000;` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st` | 60 | `state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 50 | `distep_FB_ConnectionClean:= 20;//100;` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 207 | `TON_ConnectionCleaning(IN:= TRUE, PT:=timInletDrainCleaningDuration);//timMainInletValveCleaningDuration);` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_CONNECTION/FB_CLEAN_CONNECTION.fb.st^/workConnectionCleaning.meth.st` | 505 | `CIP_output.CIP_open_drain:=FALSE;//TRUE;` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_NOZZLES/FB_CLEAN_NOZZLES.fb.st` | 66 | `state.drain:= vF_TankDrainValve.state.out;// OR machine.vF1_safetyPumpValve.state.out;` |
| FL2 | `FILLER_CLEANING/FB_CLEAN_NOZZLES/FB_CLEAN_NOZZLES.fb.st^/workNozzlesCleaning.meth.st` | 114 | `distep_FB_NozzlesCleaning:= 230;//120;` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st` | 65 | `state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 74 | `distep_FB_TankCleaning:= 300;//200;` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 505 | `CIP_output.CIP_open_drain:=FALSE;//TRUE;` |
| FL2 | `FILLER_CLEANING/FB_TANK_CLEANING/FB_TANK_CLEANING.fb.st^/workTankCleaning.meth.st` | 565 | `distep_FB_TankCleaning:= 520;//510;` |
| FL2 | `FILLER_CLEANING/FB_TANK_EMPYTING/FB_TANK_EMPTYING.fb.st` | 70 | `state.drain:= vF_TankDrainValve.state.out;// OR machine.vF1_safetyPumpValve.state.out;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 137 | `distep_AutoCleaning:= 60;//200;//100;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 245 | `distep_AutoCleaning:= 60;//300;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 282 | `distep_AutoCleaning:= 60;//400;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 318 | `distep_AutoCleaning:= 60;//500;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 355 | `ELSIF FillerProcessCom.Command.CurrentFlushStage=5 OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 372 | `distep_AutoCleaning:= 3000;//510;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 376 | `OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.END_PROCESS THEN//OR FillerProcessCom.Co` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 392 | `distep_AutoCleaning:= 60; // distep_AutoCleaning:= 200;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_autoCleaning.prg.st` | 526 | `distep_AutoCleaning:= 60; //distep_AutoCleaning:= 200;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_blowing.prg.st` | 91 | `distep_NozzleBlowing:= 300;//200;` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 14 | `machine.param.cleaning_param.connectionCleaning_setTankLvlMax					:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffer` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 21 | `machine.param.cleaning_param.tankCleaning_setTankLvlMax							:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 28 | `machine.param.cleaning_param.nozzlesCleaning_setTankLvlMax						:= wMB_SetPointMAX_CLEAN_VolumeMeasureBufferta` |
| FL2 | `FILLER_CLEANING/TANK_AUTO_CLEAN/worker_cip_param.prg.st` | 29 | `machine.param.cleaning_param.nozzlesCleaning_setTankLvlMin						:= wMB_SetPointMIN_CLEAN_VolumeMeasureBufferta` |
| FL2 | `GV/GVL.gvl` | 21 | `xSercosStat			: BOOL;	// If Sercos bus is running (= state 4) then xSercosStat = TRUE` |
| FL2 | `MACHINE_PackOS/worker_PackOS.prg.st` | 72 | `MachinePackTag.Status.CurMachSpeed		:= rGlobalFillerPerformance;//WORD_TO_REAL (wFillerPerformance);` |
| FL2 | `MACHINE_PackOS/worker_PackOS.prg.st` | 84 | `MachinePackTag.Status.MaterialInterlock[1]	:= TRUE;//(NOT wMBInfoZator_QueOpakMFill);` |
| FL2 | `MACHINE_PackOS/worker_PackOS.prg.st` | 85 | `MachinePackTag.Status.MaterialInterlock[2]	:= TRUE;//(NOT wMBInfoZator_ContainerEmpty);` |
| FL2 | `MACHINE_PackOS/worker_PackOS.prg.st` | 242 | `MachinePackTag.Admin.StopReason.ID:= exceptionData.dExceptionID; //StopReasonIDCalc(wMBErr0, wMBErr1, wMBErr2,` |
| FL2 | `MC12_STATION/FB_StationDataInterface/StationDataInterface_PARAM.struct` | 4 | `xStation 			: BOOL; // Station side := 1, Multicarrier side = 0` |
| FL2 | `MC12_STATION/FB_StationDataInterfaceFiller/StationDataInterfaceFiller_PARAM.struct` | 4 | `xStation 			: BOOL; // Station side := 1, Multicarrier side = 0` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 124 | `distep_FB_AutoVenting:= 50;//10;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 243 | `distep_FB_AutoVenting:= 120;//300;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 257 | `distep_FB_AutoVenting:= 450;//500;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 268 | `distep_FB_AutoVenting:= 220;//200;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 391 | `ELSE//IF CIP_input.CIP_Purge_ready THEN` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 475 | `ELSE//IF CIP_input.CIP_Purge_ready THEN` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1049 | `distep_FB_AutoVenting:= 450;//500;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1241 | `distep_FB_AutoVenting:= 700;//500;` |
| FL2 | `PRESSURE_TANK/FB_AUTO_VENTING/FB_AUTO_VENTING.fb.st` | 1337 | `distep_FB_AutoVenting:= 850;//810;` |
| FL2 | `PRESSURE_TANK/FB_OIL_FLUSH/FB_OIL_FLUSH.fb.st` | 212 | `distep_FB_OilFlush:= 300;//400;` |
| FL2 | `PRESSURE_TANK/FB_OIL_FLUSH/FB_OIL_FLUSH.fb.st` | 418 | `distep_FB_OilFlush:= 850;//810;` |
| FL2 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st` | 32 | `rDownKp	:REAL:=2000;//20;` |
| FL2 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st` | 33 | `rDownTi 	:REAL:=0.1;//10;` |
| FL2 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st` | 34 | `rDownTd	:REAL:=1;//0.01;` |
| FL2 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st^/work_up.meth.st` | 33 | `timPressureFeedOpen:= param.timAirFeedingValveOpen*30;//*10;` |
| FL2 | `PRESSURE_TANK/FB_TANK_PRESSURE/FB_TANK_PRESSURE.fb.st^/work_up.meth.st` | 36 | `timPressureFeedOpen:= param.timAirFeedingValveOpen*15;//*8;` |
| FL2 | `PRESSURE_TANK/FB_TANK_VOLUME/FB_TANK_VOLUME.fb.st^/autoWork.meth.st` | 21 | `distep_FB_TankVolume:= 30;//10;` |
| FL2 | `PRESSURE_TANK/FB_TANK_VOLUME/FB_TANK_VOLUME.fb.st^/pumpTimeWork.meth.st` | 33 | `distep_TimeWork:= 0;//20;` |
| FL2 | `PRESSURE_TANK/TANK_AUTO_CLEAN/worker_autoVenting.prg.st` | 40 | `machine.fillerAutoVenting.param.nozzleDelay			:=WORD_TO_REAL(wMB_AutoVentRinseOn)/10;// 0.2;` |
| FL2 | `PRESSURE_TANK/TANK_AUTO_CLEAN/worker_autoVenting.prg.st` | 49 | `machine.fillerAutoVenting.param.ventingDose			:= INT_TO_DWORD(20000);//(wMB_VentingDose);` |
| FL2 | `PRESSURE_TANK/TANK_AUTO_CLEAN/worker_autoVenting.prg.st` | 100 | `distep_AutoVenting:= 25;//10;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 37 | `iMax_AdjValvePressureControlBuffertank:= 32767;//15000;// 32000;//11000;//30000;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 38 | `iMin_AdjValvePressureControlBuffertank:= 0;// 4000;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 40 | `iOffset_AdjValvePressureControlBuffertank:= 7500;//22500;//7500;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_ParamTank.prg.st` | 42 | `i50_AdjValvePressureControlBuffertank:= 32767;//15000;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 187 | `FL_Pressure	:= wMB_PressureMeasureBuffertank;//%MW3024;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 188 | `FL_Volume	:= wMB_VolumeMeasureBuffertank;//%MW3025;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 189 | `FL_Valves1	:= R403042;//%MW3041;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 190 | `FL_Nozzles1	:= R46009;//%MW6008;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 191 | `FL_Nozzles2	:= R46010;//%MW6009;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_REFRESH_Tank.prg.st` | 192 | `FL_Valves2	:= R403033;//%MW3032;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 10 | `iMinAnalogInputValue			: INT;		//:= 20;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 11 | `iChangeShapeAnalogInputValue	: INT;		//:= 15780` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 14 | `rACoefficientQuadraticFunLow	: REAL;		//:= 0.0000005795226;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 15 | `rBCoefficientQuadraticFunLow	: REAL;		//:= 0.00275471;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 16 | `rCCoefficientQuadraticFunLow	: REAL;		//:= 5.1;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 17 | `rACoefficientQuadraticFunHigh	: REAL;		//:= -0.0000000160833;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 18 | `rBCoefficientQuadraticFunHigh	: REAL;		//:= 0.004816532;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 19 | `rCCoefficientQuadraticFunHigh	: REAL;		//:= -9;` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 21 | `rMAIN_TANK_CAPACITY_LITER		: REAL;		//:=` |
| FL2 | `PRESSURE_TANK/TANK_MODBUS/MB_StateTank.prg.st` | 34 | `rPressureMeasureBuffertank_Bar:= rPressureMeasureBuffertank_mA/32767*1000;//0.02 * rPressureMeasureBuffertank_` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1387 | `machine.CorrectPositions.param.deadband:=wMB_PosValveCorrDeadband;//10.0;` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1391 | `machine.CorrectPositions.param.dosingTime:=1000.0/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;/` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1394 | `machine.CorrectPositions.param.dosingTime:=1000.0/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;/` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1397 | `machine.CorrectPositions.param.dosingTime:=WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;//dosingtime;` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1401 | `machine.CorrectPositions.param.positionChange:=wMB_PosValveCorrDeltaPos;//0.5;` |
| FL2 | `PRESSURE_TANK/WORK_TANK/worker_positioner_valves.prg.st` | 1402 | `machine.CorrectPositions.param.positionChangeProduction:=wMB_PosValveDeltaPosProduction;//0.5;` |
| FL2 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 308 | `machine.connectionCleaning.param.setTankLvlMax					:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;//rSetP` |
| FL2 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 355 | `machine.tankCleaning.param.setTankLvlMin				:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;//rSetPointMIN` |
| FL2 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 399 | `machine.nozzlesCleaning.param.timeManifoldCleaning	:= WORD_TO_REAL(wMB_ManifoldCleaningTime);//10;` |
| FL2 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 400 | `machine.nozzlesCleaning.param.setTankLvlMax			:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;//rSetPointM` |
| FL2 | `PRESSURE_TANK/WORK_TANK/WORK_TANK_DRIVES.prg.st` | 401 | `machine.nozzlesCleaning.param.setTankLvlMin			:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;//rSetPointM` |
| FL2 | `TASK/worker_drives.prg.st` | 56 | `machine.center.param.ctrl			:= TRUE;//xMBPar_KontrCentrClose;` |
| FL2 | `TASK/worker_filler.prg.st` | 228 | `fillerMachine.dosingModule.param.maxTimeCylce				:= WORD_TO_REAL(wMB_Plc_DosMaxTimeCycle)/100; //WORD_TO_REAL ` |
| FL2 | `TASK/worker_flow_mfill.prg.st` | 17 | `xQueCondition:= xIn_InputPaxSensor AND xIn_PaxSensor;// AND machine.inputConveyor1.state.runing;` |
| FL2 | `TASK/worker_machine.prg.st` | 38 | `machine.safetyStatus.estopStatus:= ETH_PDPToFl2_safetyStatus.estopStatus;// OR 2#1111_1111_1100_0000_0000_0000` |
| FL2 | `TASK/worker_machine.prg.st` | 151 | `R_TRIG_RstSafetyValve(CLK:= xIn_KeyReset (*OR machine.state.unPackReset*), Q=> );` |
| FL2 | `TASK_FLOWMETER/FBs_PLC_DOSING/FB_PLC_NOZZLE_DOSING/FB_PLC_NozzleDosing.fb.st^/work_nozzleDosing.meth.st` | 248 | `rCalcDose:= rCalcDose + rCorrectionCalc;// + rCorrectionDose;` |
| FL2 | `TASK_PACKML_FL/FB_PackML/FB_PackML_U2/FB_PackML_U2.fb.st^/setStationAborted.meth.st` | 8 | `(*AND NOT state.workState.suspending*) AND NOT state.workState.held` |

## 4. Zostawione zakomentowane deklaracje w GVL Modbus

Niosą adresy rejestrów HMI (`AT %MW…`/`%MX…`). Zostają jako mapa rejestrów do FIL-20.

| Projekt | Plik | Linia | Linia przed zmianą |
|---|---|---|---|
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 80 | `` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 89 | `wMB_Start_Imp_Azot				AT %MW126 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 90 | `wMB_Stop_Imp_Azot				AT %MW127 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 225 | `xMBPar_Suchobieg_CzMin			AT %MX170.11 : BOOL;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 301 | `wMB_TRN_Speed_Home 						AT %MW186 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 303 | `wMB_TRN_Speed_SLOW 					AT %MW187 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 306 | `wMB_TRN_FirstPos 						AT %MW189 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 308 | `wMB_TRN_Acc 								AT %MW190 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 310 | `wMB_TRN_Dcc 								AT %MW191 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 315 | `wMB_Start_Sil_Pom 						AT %MW192 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 324 | `wMB_Max_Czas_Cykl_Dob 					AT %MW196 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 325 | `wMB_Max_Czas_Cykl_Pom 					AT %MW197 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 326 | `wMB_TRN_Offset_Vmax 						AT %MW198 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1035 | `R40471		AT		%MW470:	WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1105 | `wMB_AutoVentNozlleDelay					AT %MW487 : WORD;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1199 | `` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1224 | `R40910		AT		%MD909:	UDINT;` |
| FL1 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1278 | `R401451		AT 		%MW3300: 	WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 80 | `` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 225 | `xMBPar_Suchobieg_CzMin			AT %MX170.11 : BOOL;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 301 | `wMB_TRN_Speed_Home 						AT %MW186 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 303 | `wMB_TRN_Speed_SLOW 					AT %MW187 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 306 | `wMB_TRN_FirstPos 						AT %MW189 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 308 | `wMB_TRN_Acc 								AT %MW190 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 310 | `wMB_TRN_Dcc 								AT %MW191 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 315 | `wMB_Start_Sil_Pom 						AT %MW192 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 324 | `wMB_Max_Czas_Cykl_Dob 					AT %MW196 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 325 | `wMB_Max_Czas_Cykl_Pom 					AT %MW197 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 326 | `wMB_TRN_Offset_Vmax 						AT %MW198 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1035 | `R40471		AT		%MW470:	WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1105 | `wMB_AutoVentNozlleDelay					AT %MW487 : WORD;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1199 | `` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1224 | `R40910		AT		%MD909:	UDINT;` |
| FL2 | `MODBUS/GV_Filler/GV_MB_Param.gvl` | 1278 | `R401451		AT 		%MW3300: 	WORD;` |
