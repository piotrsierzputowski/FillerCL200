__METADATA__
{
  "v3Meta": {
    "objectGuid": "324bb6f4-f246-4aa8-8bb9-a56f010e1042",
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
PROGRAM MAN_INIT
VAR
	TON_CzasWsuwaniaRyn: TON;
	TON_WaitForInitSilSzuf: TON;
	TON_WaitForRynWys: TON;
	
	g_b_HomeDone: BOOL;
	g_b_HomeErr: BOOL;
	
	TON_WaitForZx_Init: TON;
	g_W_CntRST: WORD;
	rNozzleHomeSpeed: REAL;
	rNozzleHomePos: REAL;
	rNozzleP1Safety: REAL;
	rCentrHomeSpeed: REAL;
	rCentrHomePos: REAL;
	TON_Reseting: TON;
	
	TON_WaitForHoming	: TON;
	iInitRun			: INT;
	
	distep_SetOPosP1 : DINT:=0;
	xSet0PosP1: BOOL;
	
	TON_WaitForBrukert: TON;
	xTestMoveHome		: BOOL;
	xTestMoveWork		: BOOL;
	
	TON_WaitForCentrStart : TON;
	
	inx : INT;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
xMBRun_INIT:= 		R40055.15;
xMBStop_INIT:= 		R40056.15;

xMBRun_CenterPseDown_Confirm:= 		R40061.2;
xMBRun_CenterPseDown_Skip	:= 		R40061.3;

machine.state.centerPseSafetyPos:= ETH_FL1ToFL2_CenterPseSafetyPos;

IF (NOT machine.state.emergencyDelayed) THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;	
END_IF


(* ############################################################################################################## *)
IF xMBRun_CenterPseDown_Skip AND (NOT machine.state.initializationRunning) THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0111);
	xMB_CenterPseMoveConfirm:= FALSE;
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF xTestMoveHome THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
	xTestMoveHome:= FALSE;
END_IF
IF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
END_IF

IF xTestMoveWork THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= TRUE;
	xTestMoveWork:= FALSE;
END_IF

IF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= 1 THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
END_IF



(* ############################################################################################################## *)
(* ############################################################################################################## *)
xMB_Odp_Stop:= TRUE;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
rNozzleHomeSpeed:=	1000;
rNozzleHomePos:= 0;
rNozzleP1Safety:= -100;
rCentrHomeSpeed:= 1000;
rCentrHomePos:= 0;

IF machine.state.globalAlarm AND machine.state.initializationRunning THEN
	machine.state.initializationRunning:= FALSE;
	machine.state.initializationStatus:= FALSE;
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)

(* ############################################################################################################## *)
(* ############################################################################################################## *)
CASE distep_Work_MAN_INIT OF
(* ###################################### *)
0:
IF ((xMBRun_INIT OR machine.cmd.init) AND (NOT machine.state.initializationStatus) AND xIn_PowerOn) THEN
	xMBRun_INIT:= FALSE;
	R40055:= R40055 AND ( 2#0111_1111_1111_1111);
	distep_Work_MAN_INIT:= 10;
ELSIF machine.cmd.init AND xIn_PowerOn THEN
	R40055:= R40055 AND ( 2#0111_1111_1111_1111);
	distep_Work_MAN_INIT:= 10;	
END_IF
IF (xMBRun_INIT OR machine.cmd.init) AND (NOT machine.state.initializationStatus) AND (NOT xIn_PowerOn) THEN
	xMBRun_INIT:= FALSE;
	CLR_INIT ();
	//machine.center.fastStop ();
	machine.state.manualMode:= FALSE;
	xOut_FlexStart:= FALSE;
	xOut_FlexFastStart:= FALSE;
	machine.cmd.init:= FALSE;
	R40055:= R40055 AND ( 2#0111_1111_1111_1111);
END_IF

IF xMBStop_INIT THEN
	xMBStop_INIT:= FALSE;
	CLR_INIT ();
	//machine.center.fastStop ();
	xOut_FlexStart:= FALSE;
	xOut_FlexFastStart:= FALSE;
	machine.cmd.init:= FALSE;
	R40056:= R40056 AND ( 2#0111_1111_1111_1111);
END_IF

(* ################################################### *)
(* ###################################### *)
10:
CLR_INIT ();
machine.sealingCleanValve.fastStop();
//machine.center.fastStop ();
machine.state.manualMode:= FALSE;
xOut_FlexStart:= FALSE;
xOut_FlexFastStart:= FALSE;

machine.state.capper_CycleStart:= FALSE;
machine.state.capper_CycleEnd:= FALSE;

(* Sprawdzenie czy pompy odpowietrzone *)
machine.state.initializationRunning:= TRUE;
machine.state.convSlowModeForCleaning:= FALSE;
machine.state.startDosing:= FALSE;
fillerMachine.dosingModule.drive.init ();
fillerMachine.fillerModule.drive.init ();

machine.sealingCleanValve.fastStop();
machine.state.endProductionTankCancel:= FALSE;
xMB_Odp_Stop:= TRUE;
machine.cmd.init:= FALSE;
iInitRun:= iInitRun + 1;
distep_Work_MAN_INIT:= 20;

(* ###################################### *)
20:
IF (C1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_C1) THEN
	xReset_C1:= TRUE;
END_IF
IF (N1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_N1) THEN
	xReset_N1:= TRUE;
END_IF
IF (P1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_P1) THEN
	xReset_P1:= TRUE;
END_IF
distep_Work_MAN_INIT:= 30;

(* ###################################### *)
30:
IF (NOT xReset_C1) AND (NOT xReset_N1) AND (NOT xReset_P1) THEN
	distep_Work_MAN_INIT:= 100;
ELSIF machine.state.globalAlarm THEN
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ################################################### *)
(* ###################################### *)
50:
machine.state.capper_CycleStart:= FALSE;
machine.state.capper_CycleEnd:= FALSE;
machine.state.initializationRunning:= TRUE;
machine.state.convSlowModeForCleaning:= FALSE;
machine.state.startDosing:= FALSE;
fillerMachine.dosingModule.drive.init ();
fillerMachine.fillerModule.drive.init ();
TON_Reseting(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_Reseting.Q) THEN
	distep_Work_MAN_INIT:= 60;	
END_IF

(* ###################################### *)
60:
TON_Reseting(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_Reseting.Q THEN
	distep_Work_MAN_INIT:= 4000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	distep_Work_MAN_INIT:= 5000;
END_IF


(* ################################################### *)
(* ###################################### *)
100:
R40063:= R40063 AND ( 2#1111_0000_0000_0000);
R40064:= R40064 AND ( 2#1111_0000_0000_0000);
R40068:= R40068 AND ( 2#1111_1111_1110_0001);
R40069:= R40069 AND ( 2#1111_1111_1110_0001);
machine.tray.init ();
distep_Work_MAN_INIT:= 110;

(* ###################################### *)
110:
IF machine.tray.state.inOK OR xIn_TrayInSens OR (NOT machine.config.trayCheckEn) THEN
	distep_Work_MAN_INIT:= 200;
ELSIF machine.tray.state.inErr AND machine.config.trayCheckEn THEN
	xMBErr_Rynienka:= TRUE;
	machine.tray.init ();
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
200:
IF machine.config.axisN1Home THEN
	distep_Work_MAN_INIT:= 210;	
ELSE
	distep_Work_MAN_INIT:= 300;
END_IF

(* ############################################################################################################## *)
(* ###################################### *)
210:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_P1.drive.init ();

MC_Home_N1.Execute:= FALSE;
MC_SetPos_N1.Execute:= FALSE;
TON_WaitForHoming(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForHoming.Q) AND (NOT MC_Home_N1.Done) AND (NOT MC_SetPos_N1.Done)  THEN
	distep_Work_MAN_INIT:= 220;	
END_IF

(* ###################################### *)
220:
MC_SetPos_N1.Execute:= TRUE;
IF MC_SetPos_N1.Done THEN
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 230;
ELSIF MC_SetPos_N1.Error THEN
	xStop_N1:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	xStop_N1:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_N1:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
END_IF


(* ###################################### *)
230:
MC_Home_N1.Execute:= TRUE;

TON_WaitForHoming(IN:= TRUE, PT:= T#60S, Q=> , ET=> );
IF MC_Home_N1.Done THEN
	distep_Work_MAN_INIT:= 240;
ELSIF MC_Home_N1.Error THEN
	machine.MovePos_Nozzle.drive.stopMove ();	
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF MC_Home_N1.CommandAborted THEN
	machine.MovePos_Nozzle.drive.stopMove ();	
	MC_Home_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 200;
ELSIF TON_WaitForHoming.Q THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
240:
MC_Home_N1.Execute:= FALSE;
distep_Work_MAN_INIT:= 250;

(* ###################################### *)
250:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= 500;
//machine.MovePos_Y1.param.target:= 50;
machine.MovePos_Nozzle.param.target:= 0;
MC_MoveRel_N1.Execute:= FALSE;
MC_MoveRel_N1.Distance:= 10.0;
MC_MoveRel_N1.Velocity:= 100;
distep_Work_MAN_INIT:= 260;

(* ###################################### *)
260:
MC_MoveRel_N1.Execute:= TRUE;
IF MC_MoveRel_N1.Done  THEN
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 270;
ELSIF MC_MoveRel_N1.Error THEN
	xMBErr_NozzlePositioning:= TRUE;
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF MC_MoveRel_N1.CommandAborted THEN
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 240;	
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF  xMBStop_INIT THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;	
END_IF

(* ###################################### *)
270:
MC_MoveRel_N1.Execute:= FALSE;
MC_SetPos_N1.Execute:= FALSE;
distep_Work_MAN_INIT:= 280;

(* ###################################### *)
280:
MC_SetPos_N1.Execute:= TRUE;
IF MC_SetPos_N1.Done THEN
	MC_SetPos_N1.Execute:= FALSE;
	//wErrInitCnt:= 0;
	machine.state.axisYhomed:= TRUE;
	distep_Work_MAN_INIT:= 290;
ELSIF MC_SetPos_N1.Error THEN
	xMBErr_NozzlePositioning:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF  xMBStop_INIT THEN
	MC_SetPos_N1.Execute:= FALSE;
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;	
END_IF

(* ###################################### *)
290:
distep_Work_MAN_INIT:= 400;

(* ############################################################################################################## *)
(* ###################################### *)
300:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= rNozzleHomeSpeed;
machine.MovePos_Nozzle.param.target:= rNozzleHomePos;
distep_Work_MAN_INIT:= 310;

(* ###################################### *)
310:
IF machine.tray.state.inOK OR xIn_TrayInSens OR (NOT machine.config.trayCheckEn) THEN
	machine.MovePos_Nozzle.drive.startMove ();
ELSE
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= 320;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.tray.state.inOK) AND (NOT xIn_TrayInSens) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
320:
IF (NOT machine.param.fl2_production) THEN
distep_Work_MAN_INIT:= 400;
ELSE
	distep_Work_MAN_INIT:= 1700;
END_IF



(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
400:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= rNozzleHomeSpeed/2;
machine.MovePos_Nozzle.param.target:= rNozzleP1Safety;
distep_Work_MAN_INIT:= 410;

(* ###################################### *)
410:
machine.MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= 420;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
420:
IF machine.config.axisP1Home AND (NOT xPushAxisHomed) THEN
	distep_Work_MAN_INIT:= 430;	
ELSE
	distep_Work_MAN_INIT:= 600;
END_IF

(* ###################################### *)
430:
IF machine.config.centerDownDuringHMove	THEN
	// check center device postion
	IF machine.state.centerPseSafetyPos THEN
		distep_Work_MAN_INIT:= 500;	
	ELSE
		xMB_CenterPseMoveConfirm:= TRUE;
		distep_Work_MAN_INIT:= 440;
	END_IF
ELSE
	distep_Work_MAN_INIT:= 500;	
END_IF



(* ###################################################################### *)
(* ###################################### *)
440:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_1011);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= 450;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0111);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= 5000;
END_IF


(* ###################################### *)
450:
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= 460;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	distep_Work_MAN_INIT:= 460;
END_IF


(* ###################################### *)
460:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= 470;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= 470;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF 

(* ###################################### *)
470:
distep_Work_MAN_INIT:= 500;

(* ###################################################################### *)
(* ###################################### *)
500:
MC_Home_P1.Execute:= FALSE;
MC_SetPos_P1.Execute:= FALSE;
TON_WaitForHoming(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForHoming.Q) AND (NOT MC_Home_P1.Done) AND (NOT MC_SetPos_P1.Done)  THEN
	distep_Work_MAN_INIT:= 510;	
END_IF

(* ###################################### *)
510:
MC_SetPos_P1.Execute:= TRUE;
IF MC_SetPos_P1.Done THEN
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 520;
ELSIF MC_SetPos_P1.Error THEN
	xStop_P1:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	xStop_P1:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_P1:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
520:
IF machine.state.nozzleSafetyPos THEN
	MC_Home_P1.Execute:= TRUE;
END_IF
TON_WaitForHoming(IN:= TRUE, PT:= T#240S, Q=> , ET=> );
IF MC_Home_P1.Done THEN
	distep_Work_MAN_INIT:= 530;
ELSIF MC_Home_P1.Error THEN
	machine.MovePos_P1.drive.stopMove ();	
	xMBErr_HNozzleDriveAxis:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF MC_Home_P1.CommandAborted THEN
	machine.MovePos_P1.drive.stopMove ();	
	MC_Home_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 400;
ELSIF TON_WaitForHoming.Q AND machine.state.nozzleSafetyPos THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveTimeOut:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
530:
MC_Home_P1.Execute:= FALSE;
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:= 500;
machine.MovePos_P1.param.target:= 0;
MC_MoveRel_P1.Execute:= FALSE;
MC_MoveRel_P1.Distance:= 10.0;
MC_MoveRel_P1.Velocity:= 100;
distep_Work_MAN_INIT:= 540;

(* ###################################### *)
540:
MC_MoveRel_P1.Execute:= TRUE;
IF MC_MoveRel_P1.Done  THEN
	MC_MoveRel_P1.Execute:= FALSE;
	machine.state.axisPhomed:= TRUE;	
	distep_Work_MAN_INIT:= 550;
ELSIF MC_MoveRel_P1.Error THEN
	xMBErr_HNozzleDriveAxis:= TRUE;
	MC_MoveRel_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF MC_MoveRel_P1.CommandAborted THEN
	MC_MoveRel_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 530;	
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF  xMBStop_INIT THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	MC_MoveRel_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;	
END_IF

(* ###################################### *)
550:
MC_MoveRel_P1.Execute:= FALSE;
MC_SetPos_P1.Execute:= FALSE;
distep_Work_MAN_INIT:= 560;

(* ###################################### *)
560:
MC_SetPos_P1.Execute:= TRUE;
IF MC_SetPos_P1.Done THEN
	MC_SetPos_P1.Execute:= FALSE;
	//wErrInitCnt:= 0;
	distep_Work_MAN_INIT:= 570;
ELSIF MC_SetPos_P1.Error THEN
	xMBErr_HNozzleDriveAxis:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF  xMBStop_INIT THEN
	MC_SetPos_P1.Execute:= FALSE;
	machine.MovePos_P1.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;	
END_IF

(* ###################################### *)
570:
xPushAxisHomed:= TRUE;
distep_Work_MAN_INIT:= 600;



(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
600:
// check if filler  production mode
IF (NOT machine.param.fl2_production) THEN
	distep_Work_MAN_INIT:= 610;	
ELSE
	distep_Work_MAN_INIT:= 1000;
END_IF

(* ###################################### *)
610:
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:=  WORD_TO_REAL (wMB_ServoPush_SpeedWait);
machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosWait);
IF machine.state.nozzleH_CleaningPos THEN
	distep_Work_MAN_INIT:= 1500;
ELSE
	IF machine.config.centerDownDuringHMove THEN
		// check center device postion
		IF machine.state.centerPseSafetyPos THEN
			distep_Work_MAN_INIT:= 700;	
		ELSE
			xMB_CenterPseMoveConfirm:= TRUE;
			distep_Work_MAN_INIT:= 620;
		END_IF
	ELSE
		distep_Work_MAN_INIT:= 700;	
	END_IF	
END_IF


(* ###################################################################### *)
(* ###################################### *)
620:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_1011);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= 630;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0111);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= 5000;
END_IF


(* ###################################### *)
630:
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= 640;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	distep_Work_MAN_INIT:= 640;
END_IF


(* ###################################### *)
640:
IF (NOT ETH_FL1ToFL2_CenterPSEDone) AND (ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos)> 1) THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;	
END_IF
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= 650;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= 650;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF 


(* ###################################### *)
650:
distep_Work_MAN_INIT:= 700;

(* ###################################################################### *)
(* ###################################### *)
700:
IF machine.state.nozzleSafetyPos THEN
	machine.MovePos_P1.drive.startMove ();
END_IF
IF machine.MovePos_P1.state.done THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= 710;
ELSIF machine.MovePos_P1.state.error THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	machine.MovePos_P1.drive.init ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
710:
distep_Work_MAN_INIT:= 1500;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
1000:
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:=  WORD_TO_REAL (wMB_ServoPush_SpeedFilling);
machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosFilling);
IF ETH_FL1ToFL2_NozzleH_FillingPos THEN
	xMBErr_OtherFillerInWrongPos:= TRUE;
	distep_Work_MAN_INIT:= 5000;	
ELSE
	distep_Work_MAN_INIT:= 1010;	
END_IF

(* ###################################### *)
1010:
IF machine.state.nozzleH_FillingPos THEN
	distep_Work_MAN_INIT:= 1500;
ELSE
	IF machine.config.centerDownDuringHMove THEN
		// check center device postion
		IF machine.state.centerPseSafetyPos THEN
			distep_Work_MAN_INIT:= 1100;	
		ELSE
			xMB_CenterPseMoveConfirm:= TRUE;
			distep_Work_MAN_INIT:= 1020;
		END_IF
	ELSE
		distep_Work_MAN_INIT:= 1100;	
	END_IF
END_IF


(* ###################################################################### *)
(* ###################################### *)
1020:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_1011);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= 1030;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0111);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= 5000;
END_IF


(* ###################################### *)
1030:
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= 1040;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	distep_Work_MAN_INIT:= 1040;
END_IF


(* ###################################### *)
1040:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= 1050;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= 1050;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF 


(* ###################################### *)
1050:
distep_Work_MAN_INIT:= 1100;


(* ###################################################################### *)
(* ###################################### *)
1100:
IF machine.state.nozzleSafetyPos THEN
	machine.MovePos_P1.drive.startMove ();
END_IF
IF machine.MovePos_P1.state.done THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= 1110;
ELSIF machine.MovePos_P1.state.error THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	machine.MovePos_P1.drive.init ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
1110:
distep_Work_MAN_INIT:= 1500;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
1500:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= rNozzleHomeSpeed;
machine.MovePos_Nozzle.param.target:= rNozzleHomePos;
distep_Work_MAN_INIT:= 1510;	

(* ###################################### *)
1510:
machine.MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= 1520;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.tray.state.inOK) AND (NOT xIn_TrayInSens) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
1520:
distep_Work_MAN_INIT:= 1600;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
1600:
machine.MovePos_C1.drive.init ();
machine.MovePos_C1.param.speed:= rCentrHomeSpeed;
machine.MovePos_C1.param.target:= WORD_TO_REAL (wMB_CENTR_Poz_Oczekiwania);
distep_Work_MAN_INIT:= 1610;

(* ###################################### *)
1610:
IF machine.tray.state.inOK OR xIn_TrayInSens THEN
	machine.MovePos_C1.drive.startMove ();
ELSE
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF
IF machine.MovePos_C1.state.done THEN
	machine.MovePos_C1.drive.init ();
	distep_Work_MAN_INIT:= 1620;
ELSIF machine.MovePos_C1.state.error THEN
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.tray.state.inOK) AND (NOT xIn_TrayInSens) THEN
	machine.MovePos_C1.drive.stopMove ();
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_C1.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
END_IF

(* ###################################### *)
1620:
TON_WaitForCentrStart(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForCentrStart.Q) THEN
	distep_Work_MAN_INIT:= 1800;
	(*
	IF (NOT machine.param.fl2_production) THEN
		distep_Work_MAN_INIT:= 1720;
	ELSE
		distep_Work_MAN_INIT:= 1700;
	END_IF
	*)
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
1700:
ETH_FL2ToFL1_CentrPSE_MoveWork:= TRUE;

TON_WaitForCentrStart(IN:= TRUE, PT:= T#3S, Q=> , ET=> );
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= 1710;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= 2 THEN 
	distep_Work_MAN_INIT:= 1710;
ELSIF TON_WaitForCentrStart.Q THEN
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF


(* ###################################### *)
1710:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	distep_Work_MAN_INIT:= 1720;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	distep_Work_MAN_INIT:= 1720;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= 5000;
END_IF 

(* ###################################### *)
1720:
ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
distep_Work_MAN_INIT:= 1800;	


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
1800:
machine.center.fastStop ();
machine.tray.fastStart ();
IF (trawersingCycleCounter > 1000000) THEN
	xMB_TrawersingCycleMax:= TRUE;	
END_IF 
distep_Work_MAN_INIT:= 1820;


(* ###################################### *)
1820:
distep_Work_MAN_INIT:= 2000;





(* ############################################################################################################## *)
(* ###################################### *)
(* ###################################### *)
2000:
distep_Work_MAN_INIT:= 2100;
(*IF ABS (wMB_ActPosFillerCentr_PSE - wMB_FillerCentrPosition) < 10 THEN
	distep_Work_MAN_INIT:= 2100;	
ELSE
	distep_Work_MAN_INIT:= 2010;
END_IF*)

(* ###################################### *)
2010:
machine.pseCentrFiller.drive.moveWorkPostion();
distep_Work_MAN_INIT:= 2020;

(* ###################################### *)
2020:
IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
	machine.pseCentrFiller.drive.moveWorkPostion();
END_IF

IF machine.pseCentrFiller.state.done THEN
	distep_Work_MAN_INIT:= 2100;
ELSIF ABS (wMB_ActPosFillerCentr_PSE - wMB_FillerCentrPosition) < 10 THEN 
	distep_Work_MAN_INIT:= 2100;	
ELSIF machine.pseCentrFiller.state.err THEN
	machine.pseCentrFiller.drive.stopMove ();
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= 5000;	
ELSIF xMBStop_INIT THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
END_IF 

(* ############################################################################################################## *)
(* ###################################### *)
2100:
distep_Work_MAN_INIT:= 2200;	

(* ###################################### *)
2200:
machine.vN_ManifoldValve.faststart();
distep_Work_MAN_INIT:= 2500;


(* ############################################################################################################## *)
(* ###################################### *)
2500:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;
END_FOR	
distep_Work_MAN_INIT:= 4000;
//distep_Work_MAN_INIT:= 3200;



(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
3200:
TON_WaitForBrukert(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForBrukert.Q) THEN
	distep_Work_MAN_INIT:= 3210;	
END_IF
	
(* ###################################### *)
3210:
wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	machine.vBurkPos[inx].setPosition ();	
END_FOR
distep_Work_MAN_INIT:= 3220;
//distep_Work_MAN_INIT:= 4000;

(* ###################################### *)
3220:
TON_WaitForBrukert(IN:= TRUE, PT:= T#10S, Q=> , ET=> );

(*IF machine.vBurkPos[1].state.posOk AND machine.vBurkPos[2].state.posOk AND machine.vBurkPos[3].state.posOk AND machine.vBurkPos[4].state.posOk AND
	 machine.vBurkPos[5].state.posOk AND machine.vBurkPos[6].state.posOk AND machine.vBurkPos[7].state.posOk AND machine.vBurkPos[8].state.posOk AND
	  machine.vBurkPos[9].state.posOk AND machine.vBurkPos[10].state.posOk AND machine.vBurkPos[11].state.posOk AND machine.vBurkPos[12].state.posOk AND
	   machine.vBurkPos[13].state.posOk AND machine.vBurkPos[14].state.posOk AND machine.vBurkPos[15].state.posOk AND machine.vBurkPos[16].state.posOk AND
	machine.vBurkPos[17].state.posOk AND machine.vBurkPos[18].state.posOk AND machine.vBurkPos[19].state.posOk AND machine.vBurkPos[20].state.posOk AND
	 machine.vBurkPos[21].state.posOk AND machine.vBurkPos[22].state.posOk AND machine.vBurkPos[23].state.posOk AND machine.vBurkPos[24].state.posOk AND
	  machine.vBurkPos[25].state.posOk AND machine.vBurkPos[26].state.posOk AND machine.vBurkPos[27].state.posOk AND machine.vBurkPos[28].state.posOk AND
	   machine.vBurkPos[29].state.posOk AND machine.vBurkPos[30].state.posOk AND machine.vBurkPos[31].state.posOk AND machine.vBurkPos[32].state.posOk THEN
	distep_Work_MAN_INIT:= 3230;*)
IF worker_positioner_valves.xAllBurkertPosOk THEN
	distep_Work_MAN_INIT:= 3230;  
ELSIF TON_WaitForBrukert.Q THEN
	xMBErr_BurkerInitFault:= TRUE;
 	distep_Work_MAN_INIT:= 5000;
ELSIF xMBStop_INIT THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
ELSIF (NOT machine.safetyStatus.fillerRDY) OR ETH_PDPToFl2_SafetyOff THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= 5000;
END_IF 

(* ###################################### *)
3230:
distep_Work_MAN_INIT:= 4000;	



(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
(* ###################################### *)
4000:
(* Rynienka wysunieta, pompy odpowietrzone, wylewki w gornej pozycji, centrowniki w górnej pozycji  -  Inicjalizacja OK *)
xMB_INIT_Start:= FALSE;
machine.state.firstCycle:= TRUE;
machine.state.stoping:= FALSE;
machine.state.pushMoveBackDisable:= FALSE;
machine.state.initializationStatus:= TRUE;
xMB_INIT_Stop:= TRUE;
machine.cmd.init:= FALSE;
machine.state.initializationRunning:= FALSE;
ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
ETH_FL2ToFL1_CentrPSE_Stop:= FALSE;

FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= FALSE;
END_FOR	

distep_Work_MAN_INIT:= 0;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
5000:
CLR_INIT ();
MC_Home_N1.Execute:= FALSE;
MC_SetPos_N1.Execute:= FALSE;
machine.state.initializationRunning:= FALSE;
distep_Work_MAN_INIT:= 5010;

(* ###################################### *)
5010:
IF (NOT xMBErr_AWARIA) THEN
	machine.MovePos_C1.drive.init ();
	machine.MovePos_Nozzle.drive.init ();
	machine.cmd.init:= FALSE;
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= FALSE;
	distep_Work_MAN_INIT:= 0;	
END_IF

END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)






