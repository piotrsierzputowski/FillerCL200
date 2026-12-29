__METADATA__
{
  "v3Meta": {
    "objectGuid": "58c8b7d7-99ec-4475-bcce-3734c2462312",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
PROGRAM WORK_TANK_AUTO
(*
	Purpose     : Sequences automatic buffer tank operation per pressure mode: keeps level and pressure, stops on fault or run flag loss.
	Called from : POU_Tank_Main
*)
VAR

	TON_TimePhaseALL: TON;
	TON_WaitForParam: TON;
	TON_WaitForNextStep: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBParam_FlowFast			:= wMBPar_Tank.0;
xMBParam_WaterForClean		:= wMBPar_Tank.2;
xMBParam_CleanInLoop		:= wMBPar_Tank.3;
xMBParam_CleaningParamLatch := wMBPar_Tank.4;


iTankLevelAnalogComm := REAL_TO_INT(machine.tankVolume.state.tankActlevel/100*32767);
machine.io.out.RunPermissive	:= (machine.tankVolume.state.outProductFeeding AND machine.vA_V1_MainInletValve.state.outOK) OR
						CIP_Outputs.CIP_Ready;
(* ###################################################################################################################### *)
(* COUNT TIME PPHASE ALL *)
g_b_Pack_Tank_OK:= (((NOT xTANK_Send_MFILL_TankMinLevel) OR g_b_EndProdState) AND xTank_Flag_RUN) OR 
						(NOT xMBPar_FillerON) OR (NOT xMBPar_DosingON);

g_b_Pack_Tank_OK:= TRUE;

xZnPressureOutOfTolerance:= rPressureMeasureBuffertank_Bar < (rSetPointPressureMeasureBuffertank - rMB_PressureTolerance) OR  rPressureMeasureBuffertank_Bar > (rSetPointPressureMeasureBuffertank + rMB_PressureTolerance);
(* ###################################################################################################################### *)
CASE distep_WorkTankAuto OF

(* ####################################################################################### *)
(* ################################################# *)
0: // Idle: wait for tank RUN flag with filler ready, then go to 10

IF xTank_Flag_RUN AND machine.safetyStatus.fillerRDY THEN
	wMB_Act_CycleStep:= 0;
	distep_WorkTankAuto:= 10;
ELSIF xTank_Flag_RUN AND (NOT machine.safetyStatus.fillerRDY) THEN
	xTank_Flag_RUN:= FALSE;
END_IF


(* ################################################# *)
10: // Select tank mode: off->20, level only->1000, pressure only->2000, others->100
(*
0 – Mode not active.
1 – Keep pressure & level
2 – Keep level
3 – Keep pressure
4 – End after time.
5 – End after level
6 – End after level & time
*)
CASE wMB_TankPressure_Mode OF
	0:	distep_WorkTankAuto:= 20;
	1: 	distep_WorkTankAuto:= 100;

	2:  distep_WorkTankAuto:= 1000;
	3:	distep_WorkTankAuto:= 2000;
	4:	distep_WorkTankAuto:= 100;
	5:	distep_WorkTankAuto:= 100;
	6:	distep_WorkTankAuto:= 100;
	ELSE
		distep_WorkTankAuto:= 20;
END_CASE

(* ################################################# *)
20: // Mode not active: close all tank valves, go to 30
VALVE_OFF ();
distep_WorkTankAuto:= 30;

(* ################################################# *)
30: // Wait for tank RUN flag to drop, then return to 0
IF (NOT xTank_Flag_RUN) THEN
	distep_WorkTankAuto:= 0;	
END_IF


(* ####################################################################################### *)
(* ################################################# *)
100: // Pressure & level mode: set cycle step 1, sum phase times, go to 110
(* 1 – Keep pressure & level *)
(* Step 1 *)
wMB_Act_CycleStep:= 1;

g_TIME_TimePhaseStep0:= g_TIME_TimePhaseStep1;
g_TIME_TimePhaseStepAll:=T#0S;
IF (wMBRar_TankEndWork_Mode_Step1>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep1;
END_IF
IF (wMBRar_TankEndWork_Mode_Step2>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep2;
END_IF
IF (wMBRar_TankEndWork_Mode_Step3>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep3;
END_IF
IF (wMBRar_TankEndWork_Mode_Step4>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep4;
END_IF
distep_WorkTankAuto:= 110;

(* ################################################# *)
110: // Close all tank valves, go to 120
VALVE_OFF ();
distep_WorkTankAuto:= 120;

(* ################################################# *)
120: // Valve closing test placeholder, go to 130
(* Valve closing test *) 
distep_WorkTankAuto:= 130;

(* ################################################# *)
130: // Valves set as in step 1 placeholder, go to 140
(* Valves closed - valves set as in step 1 *)
distep_WorkTankAuto:= 140;

(* ################################################# *)
140: // Valve open/close check placeholder, go to 150
(* Check valve closing / opening *)
distep_WorkTankAuto:= 150;	

(* ################################################# *)
150: // Pass-through, go to 200
distep_WorkTankAuto:= 200;


(* ################################################# *)
200: // If tank RUN flag set go to 210, otherwise to end step 8000
IF xTank_Flag_RUN THEN
	distep_WorkTankAuto:= 210;
ELSE
	distep_WorkTankAuto:= 8000;
END_IF

(* ################################################# *)
210: // Stop tank pressure control, go to 220
(* Check whether Mixing station mode *)
machine.tankPressure.drive.stop();
distep_WorkTankAuto:= 220;

(* ################################################# *)
220: // Open manifold valve, start level control; at low level start pressure; on stop/fault/not ready go to 240
// J1, J2 open only when dosing into the manifold: horizontal drive filling position = wait position
IF machine.config.factorySim AND machine.packML_u2.state.workMode.auto AND (wMB_ServoPush_PosFilling = wMB_ServoPush_PosWait) THEN
	machine.vJ1_V10_collectorDrainValve.fastStart();
	machine.vJ2_V11_collectorDrainValve.fastStart();
END_IF
IF (NOT xMBErr_LeakDetection) THEN	// FIL-68: do not reopen N after a leak
	machine.vN_V25_ManifoldValve.fastStart ();
END_IF
machine.tankVolume.drive.runWork ();
machine.tankPressure.drive.releasePressure();

IF machine.tankVolume.state.tankLowLevel THEN
	machine.tankPressure.drive.start();
distep_WorkTankAuto:= 230;
END_IF
// While waiting for the low level: leave on stop, fault or safety (not on Aborted)
IF (NOT xTank_Flag_RUN) THEN
	distep_WorkTankAuto:= 240;
ELSIF xMBErr_FAULT THEN
	distep_WorkTankAuto:= 240;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_WorkTankAuto:= 240;
END_IF

(* ################################################# *)
230: // Run level and pressure control; on stop/fault/not ready go to 240
IF machine.tankVolume.state.tankLowLevel THEN
	IF (NOT machine.tankPressure.state.xStart) OR (NOT machine.tankPressure.state.xPressureValueOk) THEN
		machine.tankPressure.drive.start();
	END_IF	
END_IF
IF xTank_Flag_RUN AND (NOT  machine.tankVolume.state.running) THEN
	machine.tankVolume.drive.runWork ();
END_IF

IF (NOT xTank_Flag_RUN) THEN
	distep_WorkTankAuto:= 240;
ELSIF xMBErr_FAULT THEN
	distep_WorkTankAuto:= 240;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_WorkTankAuto:= 240;
ELSIF machine.packML_u2.state.workState.aborted THEN
	distep_WorkTankAuto:= 240;
END_IF

(* ################################################# *)
240: // Stop tank pressure and level control, go to 250
machine.tankPressure.drive.stop();
machine.tankVolume.drive.stop ();
distep_WorkTankAuto:= 250;

(* ################################################# *)
250: // Pass-through to end step 8000
distep_WorkTankAuto:= 8000;

(* ####################################################################################### *)
(* ####################################################################################### *)
(* ################################################# *)
1000: // Keep level mode: set cycle step 1, sum phase times, go to 1010
(* 2 – Keep level (level control only, no pressure control) *)
(* Step 1 *)
wMB_Act_CycleStep:= 1;

g_TIME_TimePhaseStep0:= g_TIME_TimePhaseStep1;
g_TIME_TimePhaseStepAll:=T#0S;
IF (wMBRar_TankEndWork_Mode_Step1>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep1;
END_IF
IF (wMBRar_TankEndWork_Mode_Step2>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep2;
END_IF
IF (wMBRar_TankEndWork_Mode_Step3>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep3;
END_IF
IF (wMBRar_TankEndWork_Mode_Step4>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep4;
END_IF
distep_WorkTankAuto:= 1010;

(* ################################################# *)
1010: // Close all tank valves, go to 1020
VALVE_OFF ();
distep_WorkTankAuto:= 1020;

(* ################################################# *)
1020: // Valve closing test placeholder, go to 1030
(* Valve closing test *) 
distep_WorkTankAuto:= 1030;

(* ################################################# *)
1030: // Valves set as in step 1 placeholder, go to 1040
(* Valves closed - valves set as in step 1 *)
distep_WorkTankAuto:= 1040;

(* ################################################# *)
1040: // Valve open/close check placeholder, go to 1050
(* Check valve closing / opening *)
distep_WorkTankAuto:= 1050;

(* ################################################# *)
1050: // Pass-through, go to 1100
distep_WorkTankAuto:= 1100;


(* ################################################# *)
1100: // If tank RUN flag set go to 1110, otherwise to end step 8000
IF xTank_Flag_RUN THEN
	distep_WorkTankAuto:= 1110;
ELSE
	distep_WorkTankAuto:= 8000;
END_IF

(* ################################################# *)
1110: // Stop tank pressure control, go to 1120
machine.tankPressure.drive.stop();
distep_WorkTankAuto:= 1120;

(* ################################################# *)
1120: // Open manifold valve, start level control and release tank pressure (no pressure control), go to 1130
// J1, J2 open only when dosing into the manifold: horizontal drive filling position = wait position
IF machine.config.factorySim AND machine.packML_u2.state.workMode.auto AND (wMB_ServoPush_PosFilling = wMB_ServoPush_PosWait) THEN
	machine.vJ1_V10_collectorDrainValve.fastStart();
	machine.vJ2_V11_collectorDrainValve.fastStart();
END_IF
IF (NOT xMBErr_LeakDetection) THEN	// FIL-68: do not reopen N after a leak
	machine.vN_V25_ManifoldValve.fastStart ();
END_IF
machine.tankVolume.drive.runWork ();
machine.tankPressure.drive.releasePressure();
distep_WorkTankAuto:= 1130;

(* ################################################# *)
1130: // Run level control only; on stop/fault/not ready go to 1140
IF xTank_Flag_RUN AND (NOT  machine.tankVolume.state.running) THEN
	machine.tankVolume.drive.runWork ();
END_IF

IF (NOT xTank_Flag_RUN) THEN
	distep_WorkTankAuto:= 1140;
ELSIF xMBErr_FAULT THEN
	distep_WorkTankAuto:= 1140;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_WorkTankAuto:= 1140;
ELSIF machine.packML_u2.state.workState.aborted THEN
	distep_WorkTankAuto:= 1140;
END_IF

(* ################################################# *)
1140: // Stop tank pressure and level control, go to 1150
machine.tankPressure.drive.stop();
machine.tankVolume.drive.stop ();
distep_WorkTankAuto:= 1150;

(* ################################################# *)
1150: // Pass-through to end step 8000
distep_WorkTankAuto:= 8000;

(* ################################################# *)
(* ####################################################################################### *)
(* ################################################# *)




























2000: // Keep pressure mode: set cycle step 1, sum phase times, go to 2010
(* 3 – Keep pressure *)
(* Step 1 *)
wMB_Act_CycleStep:= 1;

g_TIME_TimePhaseStep0:= g_TIME_TimePhaseStep1;
g_TIME_TimePhaseStepAll:=T#0S;
IF (wMBRar_TankEndWork_Mode_Step1>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep1;
END_IF
IF (wMBRar_TankEndWork_Mode_Step2>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep2;
END_IF
IF (wMBRar_TankEndWork_Mode_Step3>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep3;
END_IF
IF (wMBRar_TankEndWork_Mode_Step4>0) THEN
	g_TIME_TimePhaseStepAll:= g_TIME_TimePhaseStepAll+g_TIME_TimePhaseStep4;
END_IF
distep_WorkTankAuto:= 2010;

(* ################################################# *)
2010: // Close all tank valves, go to 2020
VALVE_OFF ();
distep_WorkTankAuto:= 2020;

(* ################################################# *)
2020: // Valve closing test placeholder, go to 2030
(* Valve closing test *) 
distep_WorkTankAuto:= 2030;

(* ################################################# *)
2030: // Valves set as in step 1 placeholder, go to 2040
(* Valves closed - valves set as in step 1 *)
distep_WorkTankAuto:= 2040;

(* ################################################# *)
2040: // Valve open/close check placeholder, go to 2050
(* Check valve closing / opening *)
distep_WorkTankAuto:= 2050;

(* ################################################# *)
2050: // Pass-through, go to 2100
distep_WorkTankAuto:= 2100;


(* ################################################# *)
2100: // If tank RUN flag set go to 2110, otherwise to end step 8000
IF xTank_Flag_RUN THEN
	distep_WorkTankAuto:= 2110;
ELSE
	distep_WorkTankAuto:= 8000;
END_IF

(* ################################################# *)
2110: // Stop tank pressure control, go to 2120
(* Check whether Mixing station mode *)
machine.tankPressure.drive.stop();
distep_WorkTankAuto:= 2120;

(* ################################################# *)
2120: // Start tank pressure control, go to 2130
machine.tankPressure.drive.start();
distep_WorkTankAuto:= 2130;

(* ################################################# *)
2130: // Keep pressure until RUN flag drops or fault, then go to 2140
IF (NOT xTank_Flag_RUN) THEN
	distep_WorkTankAuto:= 2140;
ELSIF xMBErr_FAULT THEN
	distep_WorkTankAuto:= 2140;
END_IF

(* ################################################# *)
2140: // Stop tank pressure and level control, go to 2150
machine.tankPressure.drive.stop();
machine.tankVolume.drive.stop ();
distep_WorkTankAuto:= 2150;

(* ################################################# *)
2150: // Pass-through to end step 8000
distep_WorkTankAuto:= 8000;



(* ####################################################################################### *)
(* ################################################# *)
3000: // Unused mode step: go back to 20
distep_WorkTankAuto:= 20;





(* ####################################################################################### *)
(* ################################################# *)
6000: // End after level (not implemented): return to 0
(* 5 – End after level *)
distep_WorkTankAuto:= 0;

(* ####################################################################################### *)
(* ################################################# *)
7000: // End after level & time (not implemented): return to 0
(* 6 – End after level & time *)
distep_WorkTankAuto:= 0;


(* ####################################################################################### *)
(* ####################################################################################### *)
(* ################################################# *)
8000: // End: stop time calc, close valves, clear RUN flag, go to 8010
xMB_ConfirmStepWindow:= FALSE;
CALC_TIME_TO_END.START:= FALSE;
CALC_TIME_TO_END_ALL.START:= FALSE;
VALVE_OFF ();
xTank_Flag_RUN:= FALSE;
distep_WorkTankAuto:= 8010;

(* ################################################# *)
8010: // Wait for RUN flag off and no fault, then return to 0
IF (NOT xTank_Flag_RUN) AND (NOT xMBErr_FAULT) THEN
	distep_WorkTankAuto:= 0;
END_IF



END_CASE

(* ###################################################################################################################### *)

