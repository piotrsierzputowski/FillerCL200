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
xMBParam_FlowFast			:= R403100.0;
xMBParam_Container			:= R403100.1;
xMBParam_WaterForClean		:= R403100.2;
xMBParam_CleanInLoop		:= R403100.3;
xMBParam_CleaningParamLatch := R403100.4;


//xOut_DosingSpeedFast:= xMBParam_FlowFast;
iTankLevelAnalogComm := REAL_TO_INT(machine.tankVolume.state.tankActlevel/100*32767);
xOut_RunPermissive	:= (machine.tankVolume.state.outProductFeeding AND machine.vA_MainInletValve.state.outOK) OR
						CIP_Outputs.CIP_Ready;
(* ###################################################################################################################### *)
(* COUNT TIME PPHASE ALL *)
(*
TON_TimePhaseALL(IN:= g_b_TimePhaseAll_EN, PT:= g_TIME_TimePhase, Q=> , ET=> );
IF TON_TimePhaseALL.Q AND g_b_TimePhaseAll_EN THEN
	g_b_TimePhaseAll_END:= TRUE;
	g_b_TimePhaseAll_EN:= FALSE;
END_IF
*)
g_b_Opak_Tank_OK:= (((NOT xTANK_Send_MFILL_TankMinLevel) OR g_b_EndProdState) AND xTank_Zn_PRACA) OR 
						(NOT xMBPar_FillerON) OR (NOT xMBPar_DosingON);

g_b_Opak_Tank_OK:= TRUE;

xZnPressureOutOfTolerance:= rPressureMeasureBuffertank_Bar < (rSetPointPressureMeasureBuffertank - rMB_PressureTolerance) OR  rPressureMeasureBuffertank_Bar > (rSetPointPressureMeasureBuffertank + rMB_PressureTolerance);
(* ###################################################################################################################### *)
CASE distep_WorkTankAuto OF

(* ####################################################################################### *)
(* ################################################# *)
0:

IF xTank_Zn_PRACA AND machine.safetyStatus.fillerRDY THEN
	wMB_Act_CycleStep:= 0;
	distep_WorkTankAuto:= 10;
ELSIF xTank_Zn_PRACA AND (NOT machine.safetyStatus.fillerRDY) THEN
	xTank_Zn_PRACA:= FALSE;
END_IF


(* ################################################# *)
10:
(*
0 – Mode not active.
1 – Keep pressure & level
2 – Keep level
3 – Keep pressure


0 – Mode not active.
1 – Utrzymuj ciśnienie i poziom/ Keep pressure & level
2 – Utrzymuj poziom.  / Keep level.
3 – Utrzymuj ciśnienie. / Keep pressure
4 – Zakończ po czasie. / End after time.
5 – Zakończ po osiągnięciu poziomu / End after level
6 – Zakończ po osiągnięciu poziomu lub po czasie. / End after level & time
*)
CASE wMB_TankPressure_Mode OF
	0:	distep_WorkTankAuto:= 20;
	1: 	distep_WorkTankAuto:= 100;

	2:  distep_WorkTankAuto:= 100;
	3:	distep_WorkTankAuto:= 2000;
	4:	distep_WorkTankAuto:= 100;
	5:	distep_WorkTankAuto:= 100;
	6:	distep_WorkTankAuto:= 100;
	(*
	2:  distep_WorkTankAuto:= 1000;
	3:	distep_WorkTankAuto:= 3000;
	4:	distep_WorkTankAuto:= 3000;
	5:	distep_WorkTankAuto:= 3000;
	6:	distep_WorkTankAuto:= 3000;
	*)
	ELSE
		distep_WorkTankAuto:= 20;
END_CASE

(* ################################################# *)
20:
VALVE_OFF ();
distep_WorkTankAuto:= 30;

(* ################################################# *)
30:
IF (NOT xTank_Zn_PRACA) THEN
	distep_WorkTankAuto:= 0;	
END_IF


(* ####################################################################################### *)
(* ################################################# *)
100:
(* 1 – Utrzymuj ciśnienie i poziom/ Keep pressure & level *)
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
110:
VALVE_OFF ();
distep_WorkTankAuto:= 120;

(* ################################################# *)
120:
(* Test zamkniecia zaworow *) 
distep_WorkTankAuto:= 130;

(* ################################################# *)
130:
(* Zawory zamkniete - ustawienie zaworow  zgodnie z krokiem 1 *)
distep_WorkTankAuto:= 140;

(* ################################################# *)
140:
(* Sprawdzenie zamkniecia otwarcia zaworów *)
distep_WorkTankAuto:= 150;	

(* ################################################# *)
150:
distep_WorkTankAuto:= 200;


(* ################################################# *)
200:
IF xTank_Zn_PRACA THEN
	distep_WorkTankAuto:= 210;
ELSE
	distep_WorkTankAuto:= 8000;
END_IF

(* ################################################# *)
210:
(* Sprawdzenie czy tryb Mixing station *)
machine.tankPressure.drive.stop();
distep_WorkTankAuto:= 220;

(* ################################################# *)
220:
IF machine.config.factorySim AND machine.packML_u2.state.workMode.auto THEN
	machine.vJ1_colectorDrainValve.fastStart();
	machine.vJ2_colectorDrainValve.fastStart();
END_IF
machine.vN_ManifoldValve.fastStart ();
machine.tankVolume.drive.runWork ();
//WORK_VOLUME_BUFFERTANK.START:= TRUE;
machine.tankPressure.drive.releasePressure();
//distep_WorkTankAuto:= 230;

IF machine.tankVolume.state.tankLowLevel THEN
//WORK_VOLUME_BUFFERTANK.START:= TRUE;
	machine.tankPressure.drive.start();
distep_WorkTankAuto:= 230;
END_IF
IF (NOT xTank_Zn_PRACA) THEN
	distep_WorkTankAuto:= 240;
END_IF

(* ################################################# *)
230:
IF machine.tankVolume.state.tankLowLevel THEN
	IF (NOT machine.tankPressure.state.xStart) OR (NOT machine.tankPressure.state.xPressureValueOk) THEN
		machine.tankPressure.drive.start();
	END_IF	
END_IF
IF xTank_Zn_PRACA AND (NOT  machine.tankVolume.state.running) THEN
	machine.tankVolume.drive.runWork ();
END_IF

IF (NOT xTank_Zn_PRACA) THEN
	distep_WorkTankAuto:= 240;
ELSIF xMBErr_AWARIA THEN
	distep_WorkTankAuto:= 240;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_WorkTankAuto:= 240;
ELSIF machine.packML_u2.state.workState.aborted THEN
	distep_WorkTankAuto:= 240;
END_IF

(* ################################################# *)
240:
machine.tankPressure.drive.stop();
//WORK_VOLUME_BUFFERTANK.START:= FALSE;
machine.tankVolume.drive.stop ();
distep_WorkTankAuto:= 250;

(* ################################################# *)
250:
distep_WorkTankAuto:= 8000;

(* ####################################################################################### *)
(* ####################################################################################### *)
(* ################################################# *)
1000:
(* 2 – Utrzymuj poziom.  / Keep level.  - prepare production *)


















































































distep_WorkTankAuto:= 20;
(* Sprawdzenie zamkniecia otwarcia zaworów *)

(* ################################################# *)
(* ####################################################################################### *)
(* ################################################# *)




























2000:
(* 3 – Utrzymuj ciśnienie. / Keep pressure *)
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
2010:
VALVE_OFF ();
distep_WorkTankAuto:= 2020;

(* ################################################# *)
2020:
(* Test zamkniecia zaworow *) 
distep_WorkTankAuto:= 2030;

(* ################################################# *)
2030:
(* Zawory zamkniete - ustawienie zaworow  zgodnie z krokiem 1 *)
distep_WorkTankAuto:= 2040;

(* ################################################# *)
2040:
(* Sprawdzenie zamkniecia otwarcia zaworów *)
distep_WorkTankAuto:= 2050;

(* ################################################# *)
2050:
distep_WorkTankAuto:= 2100;


(* ################################################# *)
2100:
IF xTank_Zn_PRACA THEN
	distep_WorkTankAuto:= 2110;
ELSE
	distep_WorkTankAuto:= 8000;
END_IF

(* ################################################# *)
2110:
(* Sprawdzenie czy tryb Mixing station *)
machine.tankPressure.drive.stop();
distep_WorkTankAuto:= 2120;

(* ################################################# *)
2120:
machine.tankPressure.drive.start();
distep_WorkTankAuto:= 2130;

(* ################################################# *)
2130:
IF (NOT xTank_Zn_PRACA) THEN
	distep_WorkTankAuto:= 2140;
ELSIF xMBErr_AWARIA THEN
	distep_WorkTankAuto:= 2140;
END_IF

(* ################################################# *)
2140:
machine.tankPressure.drive.stop();
machine.tankVolume.drive.stop ();
distep_WorkTankAuto:= 2150;

(* ################################################# *)
2150:
distep_WorkTankAuto:= 8000;



(* ####################################################################################### *)
(* ################################################# *)
3000:
distep_WorkTankAuto:= 20;





(* ####################################################################################### *)
(* ################################################# *)
6000:
(* 5 – Zakończ po osiągnięciu poziomu / End after level *)
distep_WorkTankAuto:= 0;

(* ####################################################################################### *)
(* ################################################# *)
7000:
(* 6 – Zakończ po osiągnięciu poziomu lub po czasie. / End after level & time *)
distep_WorkTankAuto:= 0;


(* ####################################################################################### *)
(* ####################################################################################### *)
(* ################################################# *)
8000:
xMB_ConfirmStepWindow:= FALSE;
CALC_TIME_TO_END.START:= FALSE;
CALC_TIME_TO_END_ALL.START:= FALSE;
//WORK_TANK_STEP.START:= FALSE;
VALVE_OFF ();
xTank_Zn_PRACA:= FALSE;
distep_WorkTankAuto:= 8010;

(* ################################################# *)
8010:
IF (NOT xTank_Zn_PRACA) AND (NOT xMBErr_AWARIA) THEN
	distep_WorkTankAuto:= 0;
END_IF



END_CASE

(* ###################################################################################################################### *)

