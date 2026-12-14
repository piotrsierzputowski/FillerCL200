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
	
	TON_WaitForBrukert  : TON;
	
	inx : UINT;
	
	TON_WaitForCleanOff: TON;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
xMBRun_INIT:= 		R40055.15;
xMBStop_INIT:= 		R40056.15;

xMBRun_CenterPseDown_Confirm:= 		R40061.2;
xMBRun_CenterPseDown_Skip	:= 		R40061.3;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
xMB_Odp_Stop:= TRUE;

IF xMB_CenterPseMoveConfirm AND (NOT machine.state.initializationRunning) THEN
	IF xMBRun_CenterPseDown_Confirm THEN
		xMBRun_CenterPseDown_Confirm:= FALSE;
		xMBRun_CenterPseDown_Skip:= FALSE;
		R40061:= R40061 AND ( 2#1111_1111_1111_1011);
		xMB_CenterPseMoveConfirm:= FALSE;
	END_IF
	IF xMBRun_CenterPseDown_Skip THEN
		xMBRun_CenterPseDown_Skip:= FALSE;
		xMBRun_CenterPseDown_Confirm:= FALSE;
		R40061:= R40061 AND ( 2#1111_1111_1111_0111);
		xMB_CenterPseMoveConfirm:= FALSE;
	END_IF	
END_IF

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
E_ManInitStep.IDLE:
IF ((xMBRun_INIT OR machine.cmd.init) AND (NOT machine.state.initializationStatus) AND xIn_PowerOn) THEN
	xMBRun_INIT:= FALSE;
	R40055:= R40055 AND ( 2#0111_1111_1111_1111);
	distep_Work_MAN_INIT:= E_ManInitStep.CLEAR;
ELSIF machine.cmd.init AND xIn_PowerOn THEN
	R40055:= R40055 AND ( 2#0111_1111_1111_1111);
	distep_Work_MAN_INIT:= E_ManInitStep.CLEAR;
END_IF
IF (xMBRun_INIT OR machine.cmd.init) AND (NOT machine.state.initializationStatus) AND (NOT xIn_PowerOn) THEN
	xMBRun_INIT:= FALSE;
	CLR_INIT ();
	machine.state.manualMode:= FALSE;
	xOut_FlexStart:= FALSE;
	xOut_FlexFastStart:= FALSE;
	machine.cmd.init:= FALSE;
	R40055:= R40055 AND ( 2#0111_1111_1111_1111);
END_IF

IF xMBStop_INIT THEN
	xMBStop_INIT:= FALSE;
	CLR_INIT ();
	xOut_FlexStart:= FALSE;
	xOut_FlexFastStart:= FALSE;
	machine.cmd.init:= FALSE;
	R40056:= R40056 AND ( 2#0111_1111_1111_1111);
END_IF

(* ################################################### *)
(* ###################################### *)
E_ManInitStep.CLEAR:
CLR_INIT ();
machine.sealingCleanValve.fastStop();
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
distep_Work_MAN_INIT:= E_ManInitStep.TRAY_WAIT;

(* ###################################### *)
E_ManInitStep.TRAY_WAIT:
TON_WaitForRynWys(IN:=TRUE,PT:=T#2S);
IF TON_WaitForRynWys.Q THEN
	TON_WaitForRynWys(IN:=FALSE);
distep_Work_MAN_INIT:= E_ManInitStep.RESET_AXES_ERRORS;
END_IF

(* ###################################### *)
E_ManInitStep.RESET_AXES_ERRORS:
IF (C1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_C1) THEN
	xReset_C1:= TRUE;
END_IF
IF (N1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_N1) THEN
	xReset_N1:= TRUE;
END_IF
IF (P1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_P1) THEN
	xReset_P1:= TRUE;
END_IF
distep_Work_MAN_INIT:= E_ManInitStep.WAIT_AXES_RESET;

(* ###################################### *)
E_ManInitStep.WAIT_AXES_RESET:
IF (NOT xReset_C1) AND (NOT xReset_N1) AND (NOT xReset_P1) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CLEANING_OFF_INIT;
ELSIF machine.state.globalAlarm THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ################################################### *)
(* ###################################### *)
E_ManInitStep.CLEANING_OFF_INIT:
TON_WaitForCleanOff(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForCleanOff.Q) THEN
	xMB_EmptyingTankAutoClean:= FALSE;
	xMB_AutoCleaning:= FALSE;
	xMB_AutoVentingStart:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.WAIT_CLEANING_OFF;	
END_IF

(* ###################################### *)
E_ManInitStep.WAIT_CLEANING_OFF:
TON_WaitForCleanOff(IN:= TRUE, PT:= T#20S, Q=> , ET=> );

IF (NOT xMB_EmptyingTankAutoClean) AND (NOT xMB_AutoCleaning) AND (NOT xMB_AutoVentingStart) AND
	(NOT machine.nozzlePosCleaning.state.runing) AND (NOT machine.tankEmpting.state.running) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CLEAR_HMI_REGISTERS;
ELSIF TON_WaitForCleanOff.Q THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF


(* ################################################### *)
(* ###################################### *)
(* ###################################### *)
E_ManInitStep.CLEAR_HMI_REGISTERS:
R40063:= R40063 AND ( 2#1111_0000_0000_0000);
R40064:= R40064 AND ( 2#1111_0000_0000_0000);
R40068:= R40068 AND ( 2#1111_1111_1110_0001);
R40069:= R40069 AND ( 2#1111_1111_1110_0001);
machine.tray.init ();
distep_Work_MAN_INIT:= E_ManInitStep.CHECK_TRAY;

(* ###################################### *)
E_ManInitStep.CHECK_TRAY:
IF machine.tray.state.inOK OR xIn_TrayInSens THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOMING_SELECT;
ELSIF machine.tray.state.inErr THEN
	xMBErr_Rynienka:= TRUE;
	machine.tray.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.N1_HOMING_SELECT:
IF machine.config.axisN1Home THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOME_INIT;	
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS_INIT;
END_IF

(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.N1_HOME_INIT:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_P1.drive.init ();

MC_Home_N1.Execute:= FALSE;
MC_SetPos_N1.Execute:= FALSE;
TON_WaitForHoming(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForHoming.Q) AND (NOT MC_Home_N1.Done) AND (NOT MC_SetPos_N1.Done)  THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_SET_POS;	
END_IF

(* ###################################### *)
E_ManInitStep.N1_SET_POS:
MC_SetPos_N1.Execute:= TRUE;
IF MC_SetPos_N1.Done THEN
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOME;
ELSIF MC_SetPos_N1.Error THEN
	xStop_N1:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xStop_N1:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_N1:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF


(* ###################################### *)
E_ManInitStep.N1_HOME:
MC_Home_N1.Execute:= TRUE;

TON_WaitForHoming(IN:= TRUE, PT:= T#120S, Q=> , ET=> );
IF MC_Home_N1.Done THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOME_DONE;
ELSIF MC_Home_N1.Error THEN
	machine.MovePos_Nozzle.drive.stopMove ();	
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF MC_Home_N1.CommandAborted THEN
	machine.MovePos_Nozzle.drive.stopMove ();	
	MC_Home_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOMING_SELECT;
ELSIF TON_WaitForHoming.Q THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.N1_HOME_DONE:
MC_Home_N1.Execute:= FALSE;
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_REL_INIT;

(* ###################################### *)
E_ManInitStep.N1_MOVE_REL_INIT:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= 500;
machine.MovePos_Nozzle.param.target:= 0;
MC_MoveRel_N1.Execute:= FALSE;
MC_MoveRel_N1.Distance:= 10.0;
MC_MoveRel_N1.Velocity:= 100;
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_REL;

(* ###################################### *)
E_ManInitStep.N1_MOVE_REL:
MC_MoveRel_N1.Execute:= TRUE;
IF MC_MoveRel_N1.Done  THEN
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_REL_DONE;
ELSIF MC_MoveRel_N1.Error THEN
	xMBErr_NozzlePositioning:= TRUE;
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF MC_MoveRel_N1.CommandAborted THEN
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOME_DONE;	
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF  xMBStop_INIT THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	MC_MoveRel_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
END_IF

(* ###################################### *)
E_ManInitStep.N1_MOVE_REL_DONE:
MC_MoveRel_N1.Execute:= FALSE;
MC_SetPos_N1.Execute:= FALSE;
distep_Work_MAN_INIT:= E_ManInitStep.N1_SET_POS_ZERO;

(* ###################################### *)
E_ManInitStep.N1_SET_POS_ZERO:
MC_SetPos_N1.Execute:= TRUE;
IF MC_SetPos_N1.Done THEN
	MC_SetPos_N1.Execute:= FALSE;
	machine.state.axisYhomed:= TRUE;	
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOMED;
ELSIF MC_SetPos_N1.Error THEN
	xMBErr_NozzlePositioning:= TRUE;
	MC_SetPos_N1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xStop_N1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF  xMBStop_INIT THEN
	MC_SetPos_N1.Execute:= FALSE;
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
END_IF

(* ###################################### *)
E_ManInitStep.N1_HOMED:
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_P1_SAFE_INIT;

(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.N1_MOVE_HOME_POS_INIT:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= rNozzleHomeSpeed;
machine.MovePos_Nozzle.param.target:= rNozzleHomePos;
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS;

(* ###################################### *)
E_ManInitStep.N1_MOVE_HOME_POS:
IF machine.tray.state.inOK OR xIn_TrayInSens THEN
	machine.MovePos_Nozzle.drive.startMove ();
ELSE
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.N1_AT_HOME_POS;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.tray.state.inOK) AND (NOT xIn_TrayInSens) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.N1_AT_HOME_POS:
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_P1_SAFE_INIT;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.N1_MOVE_P1_SAFE_INIT:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= rNozzleHomeSpeed/2;
machine.MovePos_Nozzle.param.target:= rNozzleP1Safety;
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_P1_SAFE;

(* ###################################### *)
E_ManInitStep.N1_MOVE_P1_SAFE:
machine.MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.P1_HOMING_SELECT;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_HOMING_SELECT:
IF machine.config.axisP1Home AND (NOT xPushAxisHomed) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_CHECK;	
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CHECK_PRODUCTION_MODE;
END_IF

(* ###################################### *)
E_ManInitStep.CENTR_PSE_CHECK:
distep_Work_MAN_INIT:= E_ManInitStep.P1_HOME_INIT;	
(* ###################################################################### *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_CONFIRM:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_1011);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_MOVE_HOME;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0111);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.CENTR_PSE_MOVE_HOME:
xMBErr_pseFillerCentr_MissingPwr:= FALSE;
machine.pseCentrFiller.drive.init ();
machine.pseCentrFiller.drive.moveHomePosition();
distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_HOME;

(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_HOME:
IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveHomePosition();
END_IF

IF machine.pseCentrFiller.state.done THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_HOME_DONE;
ELSIF ABS (machine.pseCentrFiller.state.actualPos_mm - machine.pseCentrFiller.param.homePos) < 10 THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_HOME_DONE;
ELSIF machine.pseCentrFiller.state.err THEN
	machine.pseCentrFiller.drive.stopMove ();
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
ELSIF xMBStop_INIT THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF 

(* ###################################### *)
E_ManInitStep.CENTR_PSE_HOME_DONE:
distep_Work_MAN_INIT:= E_ManInitStep.P1_HOME_INIT;

(* ###################################################################### *)
(* ###################################### *)
E_ManInitStep.P1_HOME_INIT:
MC_Home_P1.Execute:= FALSE;
MC_SetPos_P1.Execute:= FALSE;
TON_WaitForHoming(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForHoming.Q) AND (NOT MC_Home_P1.Done) AND (NOT MC_SetPos_P1.Done)  THEN
	distep_Work_MAN_INIT:= E_ManInitStep.P1_SET_POS;	
END_IF

(* ###################################### *)
E_ManInitStep.P1_SET_POS:
MC_SetPos_P1.Execute:= TRUE;
IF MC_SetPos_P1.Done THEN
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.P1_HOME;
ELSIF MC_SetPos_P1.Error THEN
	xStop_P1:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xStop_P1:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_P1:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_HOME:
IF machine.state.nozzleSafetyPos THEN
	MC_Home_P1.Execute:= TRUE;
END_IF
TON_WaitForHoming(IN:= TRUE, PT:= T#240S, Q=> , ET=> );
IF MC_Home_P1.Done THEN
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_REL_INIT;
ELSIF MC_Home_P1.Error THEN
	machine.MovePos_P1.drive.stopMove ();	
	xMBErr_HNozzleDriveAxis:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF MC_Home_P1.CommandAborted THEN
	machine.MovePos_P1.drive.stopMove ();	
	MC_Home_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_P1_SAFE_INIT;
ELSIF TON_WaitForHoming.Q AND machine.state.nozzleSafetyPos THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveTimeOut:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_MOVE_REL_INIT:
MC_Home_P1.Execute:= FALSE;
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:= 500;
machine.MovePos_P1.param.target:= 0;
MC_MoveRel_P1.Execute:= FALSE;
MC_MoveRel_P1.Distance:= 10.0;
MC_MoveRel_P1.Velocity:= 100;
distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_REL;

(* ###################################### *)
E_ManInitStep.P1_MOVE_REL:
MC_MoveRel_P1.Execute:= TRUE;
IF MC_MoveRel_P1.Done  THEN
	MC_MoveRel_P1.Execute:= FALSE;
	machine.state.axisPhomed:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_REL_DONE;
ELSIF MC_MoveRel_P1.Error THEN
	xMBErr_HNozzleDriveAxis:= TRUE;
	MC_MoveRel_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF MC_MoveRel_P1.CommandAborted THEN
	MC_MoveRel_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_REL_INIT;	
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF  xMBStop_INIT THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	MC_MoveRel_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
END_IF

(* ###################################### *)
E_ManInitStep.P1_MOVE_REL_DONE:
MC_MoveRel_P1.Execute:= FALSE;
MC_SetPos_P1.Execute:= FALSE;
distep_Work_MAN_INIT:= E_ManInitStep.P1_SET_POS_ZERO;

(* ###################################### *)
E_ManInitStep.P1_SET_POS_ZERO:
MC_SetPos_P1.Execute:= TRUE;
IF MC_SetPos_P1.Done THEN
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.P1_HOMED;
ELSIF MC_SetPos_P1.Error THEN
	xMBErr_HNozzleDriveAxis:= TRUE;
	MC_SetPos_P1.Execute:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF  xMBStop_INIT THEN
	MC_SetPos_P1.Execute:= FALSE;
	machine.MovePos_P1.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
END_IF

(* ###################################### *)
E_ManInitStep.P1_HOMED:
xPushAxisHomed:= TRUE;
distep_Work_MAN_INIT:= E_ManInitStep.CHECK_PRODUCTION_MODE;



(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.CHECK_PRODUCTION_MODE:
// check if filler  production mode
IF (NOT machine.param.fl1_production) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_WAIT_INIT;	
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING_INIT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_MOVE_WAIT_INIT:
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:=  WORD_TO_REAL (wMB_ServoPush_SpeedWait);
machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosWait);
distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_WAIT;	

(* ###################################### *)
E_ManInitStep.P1_MOVE_WAIT:
IF machine.state.nozzleSafetyPos THEN
	machine.MovePos_P1.drive.startMove ();
END_IF
IF machine.MovePos_P1.state.done THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.P1_AT_WAIT;
ELSIF machine.MovePos_P1.state.error THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	machine.MovePos_P1.drive.init ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_AT_WAIT:
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS_2_INIT;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.P1_MOVE_FILLING_INIT:
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:=  WORD_TO_REAL (wMB_ServoPush_SpeedFilling);
machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosFilling);
IF ETH_FL2ToFL1_NozzleH_FillingPos THEN
	xMBErr_OtherFillerInWrongPos:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CHECK_NOZZLE_FILLING_POS;	
END_IF

	
(* ###################################### *)
E_ManInitStep.CHECK_NOZZLE_FILLING_POS:
IF machine.state.nozzleH_FillingPos THEN
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING;
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING;
END_IF


(* ###################################################################### *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_WAIT_CONFIRM:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_1011);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_MOVE_HOME;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0111);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_MOVE_HOME:
machine.pseCentrFiller.drive.init ();
machine.pseCentrFiller.drive.clrError ();
xMBErr_pseFillerCentr_MissingPwr:= FALSE;
machine.pseCentrFiller.drive.init ();
machine.pseCentrFiller.drive.moveHomePosition();
distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_WAIT_HOME;

(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_WAIT_HOME:
IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveHomePosition();
END_IF

IF machine.pseCentrFiller.state.done THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_HOME_DONE;
ELSIF ABS (machine.pseCentrFiller.state.actualPos_mm - machine.pseCentrFiller.param.homePos) < 10 THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_HOME_DONE;
ELSIF machine.pseCentrFiller.state.err THEN
	machine.pseCentrFiller.drive.stopMove ();
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
ELSIF xMBStop_INIT THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF 

(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_HOME_DONE:
distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING;


(* ###################################################################### *)
(* ###################################### *)
E_ManInitStep.P1_MOVE_FILLING:
IF machine.state.nozzleSafetyPos THEN
	machine.MovePos_P1.drive.startMove ();
END_IF
IF machine.MovePos_P1.state.done THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.P1_AT_FILLING;
ELSIF machine.MovePos_P1.state.error THEN
	machine.MovePos_P1.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	machine.MovePos_P1.drive.init ();
	xStop_P1:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.state.nozzleSafetyPos) THEN
	machine.MovePos_P1.drive.stopMove ();
	xStop_P1:= TRUE;
	xMBErr_HNozzleDriveSafetySensor:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_AT_FILLING:
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS_2_INIT;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.N1_MOVE_HOME_POS_2_INIT:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= rNozzleHomeSpeed;
machine.MovePos_Nozzle.param.target:= rNozzleHomePos;
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS_2;	

(* ###################################### *)
E_ManInitStep.N1_MOVE_HOME_POS_2:
machine.MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.N1_AT_HOME_POS_2;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.tray.state.inOK) AND (NOT xIn_TrayInSens) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.N1_AT_HOME_POS_2:
distep_Work_MAN_INIT:= E_ManInitStep.C1_MOVE_WAIT_INIT;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.C1_MOVE_WAIT_INIT:
machine.MovePos_C1.drive.init ();
machine.MovePos_C1.param.speed:= rCentrHomeSpeed;
machine.MovePos_C1.param.target:= WORD_TO_REAL (wMB_CENTR_Poz_Oczekiwania);
distep_Work_MAN_INIT:= E_ManInitStep.C1_MOVE_WAIT;

(* ###################################### *)
E_ManInitStep.C1_MOVE_WAIT:
IF machine.tray.state.inOK OR xIn_TrayInSens THEN
	machine.MovePos_C1.drive.startMove ();
ELSE
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF
IF machine.MovePos_C1.state.done THEN
	machine.MovePos_C1.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.C1_AT_WAIT;
ELSIF machine.MovePos_C1.state.error THEN
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.tray.state.inOK) AND (NOT xIn_TrayInSens) THEN
	machine.MovePos_C1.drive.stopMove ();
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_C1.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.C1_AT_WAIT:
distep_Work_MAN_INIT:= E_ManInitStep.PASS_1700;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.PASS_1700:
distep_Work_MAN_INIT:= E_ManInitStep.TRAY_OUT_CENTR_OPEN;	


(* ###################################### *)
E_ManInitStep.P1_MOVE_FILLING_2_INIT:
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:= WORD_TO_REAL (wMB_ServoPush_SpeedFilling);
machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosFilling);
distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING_2;

(* ###################################### *)
E_ManInitStep.P1_MOVE_FILLING_2:
machine.MovePos_P1.drive.startMove ();
IF machine.MovePos_P1.state.done THEN
	machine.MovePos_C1.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.P1_AT_FILLING_2;
ELSIF machine.MovePos_P1.state.error THEN
	xMBErr_PushMotorTimeout:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF ETH_FL2ToFL1_PushRuning THEN
	machine.MovePos_P1.drive.stopMove ();
	xMBErr_PushMotorSafety:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (ETH_FL2ToFL1_PushActPos > 250) THEN
	machine.MovePos_P1.drive.stopMove ();
	xMBErr_PushMotorSafety:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_AT_FILLING_2:
distep_Work_MAN_INIT:= E_ManInitStep.TRAY_OUT_CENTR_OPEN;

(* ###################################### *)

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.TRAY_OUT_CENTR_OPEN:
machine.center.init();
machine.center.fastStop ();
machine.tray.fastStart ();
IF (trawersingCycleCounter > 1000000) THEN
	xMB_TrawersingCycleMax:= TRUE;	
END_IF 
distep_Work_MAN_INIT:= E_ManInitStep.CHECK_PRODUCTION_MODE_2;


(* ###################################### *)
E_ManInitStep.CHECK_PRODUCTION_MODE_2:
IF (NOT machine.param.fl1_production) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_CHECK_WORK_POS;
END_IF


(* ############################################################################################################## *)
(* ###################################### *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_CHECK_WORK_POS:
IF ABS (wMB_ActPosFillerCentr_PSE - wMB_FillerCentrPosition) < 15 THEN
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;	
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_MOVE_WORK;
END_IF

(* ###################################### *)
E_ManInitStep.CENTR_PSE_MOVE_WORK:
xMBErr_pseFillerCentr_MissingPwr:= FALSE;
machine.pseCentrFiller.drive.init ();
machine.pseCentrFiller.drive.moveWorkPostion();
distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_WORK;

(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_WORK:
IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveWorkPostion();
END_IF

IF machine.pseCentrFiller.state.done THEN
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;
ELSIF ABS (wMB_ActPosFillerCentr_PSE - wMB_FillerCentrPosition) < 10 THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;	
ELSIF machine.pseCentrFiller.state.err THEN
	machine.pseCentrFiller.drive.stopMove ();
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF 

(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.PASS_2100:
distep_Work_MAN_INIT:= E_ManInitStep.MANIFOLD_VALVE_START;

(* ###################################### *)
E_ManInitStep.MANIFOLD_VALVE_START:
machine.vN_ManifoldValve.faststart();
distep_Work_MAN_INIT:= E_ManInitStep.PASS_2500;


(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.PASS_2500:
distep_Work_MAN_INIT:= E_ManInitStep.INIT_DONE;




(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.BURKERT_TIMER_RESET:
TON_WaitForBrukert(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForBrukert.Q) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.BURKERT_SET_POS;	
END_IF
	
(* ###################################### *)
E_ManInitStep.BURKERT_SET_POS:
TON_WaitForBrukert(IN:= TRUE, PT:= T#10S, Q=> , ET=> );

FOR inx:= 1 TO MAX_NR_NOZZLES DO
	IF machine.packML_u2.state.workMode.cleaning THEN
		machine.vBurkPos[inx].openValve();
		wMB_BurkertAllActPos:=1000;
	ELSE 
		wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
		machine.vBurkPos[inx].setPosition ();	
	END_IF		
END_FOR

IF machine.vBurkPos[1].state.posOk AND machine.vBurkPos[2].state.posOk AND machine.vBurkPos[3].state.posOk AND machine.vBurkPos[4].state.posOk AND
	 machine.vBurkPos[5].state.posOk AND machine.vBurkPos[6].state.posOk AND machine.vBurkPos[7].state.posOk AND machine.vBurkPos[8].state.posOk AND
	  machine.vBurkPos[9].state.posOk AND machine.vBurkPos[10].state.posOk AND machine.vBurkPos[11].state.posOk AND machine.vBurkPos[12].state.posOk AND
	   machine.vBurkPos[13].state.posOk AND machine.vBurkPos[14].state.posOk AND machine.vBurkPos[15].state.posOk AND machine.vBurkPos[16].state.posOk AND
	machine.vBurkPos[17].state.posOk AND machine.vBurkPos[18].state.posOk AND machine.vBurkPos[19].state.posOk AND machine.vBurkPos[20].state.posOk AND
	 machine.vBurkPos[21].state.posOk AND machine.vBurkPos[22].state.posOk AND machine.vBurkPos[23].state.posOk AND machine.vBurkPos[24].state.posOk AND
	  machine.vBurkPos[25].state.posOk AND machine.vBurkPos[26].state.posOk AND machine.vBurkPos[27].state.posOk AND machine.vBurkPos[28].state.posOk AND
	   machine.vBurkPos[29].state.posOk AND machine.vBurkPos[30].state.posOk AND machine.vBurkPos[31].state.posOk AND machine.vBurkPos[32].state.posOk THEN
	distep_Work_MAN_INIT:= E_ManInitStep.BURKERT_WAIT_POS;  
ELSIF TON_WaitForBrukert.Q THEN
	xMBErr_BurkerInitFault:= TRUE;
 	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF 

(* ###################################### *)
E_ManInitStep.BURKERT_WAIT_POS:
distep_Work_MAN_INIT:= E_ManInitStep.INIT_DONE;	



(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
(* ###################################### *)
E_ManInitStep.INIT_DONE:
(* Rynienka wysunieta, pompy odpowietrzone, wylewki w gornej pozycji, centrowniki w górnej pozycji  -  Inicjalizacja OK *)
xMB_INIT_Start:= FALSE;
machine.state.firstCycle:= TRUE;
machine.state.stoping:= FALSE;
machine.state.pushMoveBackDisable:= FALSE;
machine.state.initializationStatus:= TRUE;
xMB_INIT_Stop:= TRUE;
machine.cmd.init:= FALSE;
machine.state.initializationRunning:= FALSE;
xMB_CenterPseMoveConfirm:= FALSE;
distep_Work_MAN_INIT:= E_ManInitStep.IDLE;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.ABORT:
CLR_INIT ();
xMB_CenterPseMoveConfirm:= FALSE;
MC_Home_N1.Execute:= FALSE;
MC_SetPos_N1.Execute:= FALSE;
machine.state.initializationRunning:= FALSE;
distep_Work_MAN_INIT:= E_ManInitStep.ABORT_WAIT_RESET;

(* ###################################### *)
E_ManInitStep.ABORT_WAIT_RESET:
IF (NOT xMBErr_AWARIA) THEN
	machine.MovePos_C1.drive.init ();
	machine.MovePos_Nozzle.drive.init ();
	machine.cmd.init:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.IDLE;	
END_IF

END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)


