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
distep_Work_MAN_INIT:= E_ManInitStep.RESET_AXES_ERRORS;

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
	distep_Work_MAN_INIT:= E_ManInitStep.CLEAR_HMI_REGISTERS;
ELSIF machine.state.globalAlarm THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ################################################### *)
(* ###################################### *)
E_ManInitStep.RESET_ONLY_START:
machine.state.capper_CycleStart:= FALSE;
machine.state.capper_CycleEnd:= FALSE;
machine.state.initializationRunning:= TRUE;
machine.state.convSlowModeForCleaning:= FALSE;
machine.state.startDosing:= FALSE;
fillerMachine.dosingModule.drive.init ();
fillerMachine.fillerModule.drive.init ();
TON_Reseting(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_Reseting.Q) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.RESET_ONLY_WAIT;	
END_IF

(* ###################################### *)
E_ManInitStep.RESET_ONLY_WAIT:
TON_Reseting(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_Reseting.Q THEN
	distep_Work_MAN_INIT:= E_ManInitStep.INIT_DONE;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF


(* ################################################### *)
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
IF machine.tray.state.inOK OR xIn_TrayInSens OR (NOT machine.config.trayCheckEn) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOMING_SELECT;
ELSIF machine.tray.state.inErr AND machine.config.trayCheckEn THEN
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

TON_WaitForHoming(IN:= TRUE, PT:= T#60S, Q=> , ET=> );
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
IF machine.tray.state.inOK OR xIn_TrayInSens OR (NOT machine.config.trayCheckEn) THEN
	machine.MovePos_Nozzle.drive.startMove ();
ELSE
	xMBErr_Rynienka:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.CHECK_PRODUCTION_MODE_N1;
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
E_ManInitStep.CHECK_PRODUCTION_MODE_N1:
IF (NOT machine.param.fl2_production) THEN
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_P1_SAFE_INIT;
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_MOVE_WORK;
END_IF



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
IF machine.config.centerDownDuringHMove	THEN
	// check center device postion
	IF machine.state.centerPseSafetyPos THEN
		distep_Work_MAN_INIT:= E_ManInitStep.P1_HOME_INIT;	
	ELSE
		xMB_CenterPseMoveConfirm:= TRUE;
		distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_CONFIRM;
	END_IF
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.P1_HOME_INIT;	
END_IF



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
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_HOME;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_HOME;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_HOME:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_HOME_DONE;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_HOME_DONE;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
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
IF (NOT machine.param.fl2_production) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_WAIT_INIT;	
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING_INIT;
END_IF

(* ###################################### *)
E_ManInitStep.P1_MOVE_WAIT_INIT:
machine.MovePos_P1.drive.init ();
machine.MovePos_P1.param.speed:=  WORD_TO_REAL (wMB_ServoPush_SpeedWait);
machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosWait);
IF machine.state.nozzleH_CleaningPos THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS_2_INIT;
ELSE
	IF machine.config.centerDownDuringHMove THEN
		// check center device postion
		IF machine.state.centerPseSafetyPos THEN
			distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_WAIT;	
		ELSE
			xMB_CenterPseMoveConfirm:= TRUE;
			distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_WAIT_CONFIRM;
		END_IF
	ELSE
		distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_WAIT;	
	END_IF	
END_IF


(* ###################################################################### *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_3_WAIT_CONFIRM:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1111_1011);
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_MOVE_HOME;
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
E_ManInitStep.CENTR_PSE_3_MOVE_HOME:
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_WAIT_HOME;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_WAIT_HOME;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_3_WAIT_HOME:
IF (NOT ETH_FL1ToFL2_CenterPSEDone) AND (ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos)> 1) THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;	
END_IF
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_HOME_DONE;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_HOME_DONE;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF 


(* ###################################### *)
E_ManInitStep.CENTR_PSE_3_HOME_DONE:
distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_WAIT;

(* ###################################################################### *)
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
IF ETH_FL1ToFL2_NozzleH_FillingPos THEN
	xMBErr_OtherFillerInWrongPos:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;	
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CHECK_NOZZLE_FILLING_POS;	
END_IF

(* ###################################### *)
E_ManInitStep.CHECK_NOZZLE_FILLING_POS:
IF machine.state.nozzleH_FillingPos THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS_2_INIT;
ELSE
	IF machine.config.centerDownDuringHMove THEN
		// check center device postion
		IF machine.state.centerPseSafetyPos THEN
			distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING;	
		ELSE
			xMB_CenterPseMoveConfirm:= TRUE;
			distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_WAIT_CONFIRM;
		END_IF
	ELSE
		distep_Work_MAN_INIT:= E_ManInitStep.P1_MOVE_FILLING;	
	END_IF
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
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_WAIT_HOME;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_WAIT_HOME;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_WAIT_HOME:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_HOME_DONE;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_HOME_DONE;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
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
TON_WaitForCentrStart(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForCentrStart.Q) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.TRAY_OUT_CENTR_OPEN;
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_MOVE_WORK:
ETH_FL2ToFL1_CentrPSE_MoveWork:= TRUE;

TON_WaitForCentrStart(IN:= TRUE, PT:= T#3S, Q=> , ET=> );
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_WORK;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= 2 THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_WORK;
ELSIF TON_WaitForCentrStart.Q THEN
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_WORK:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WORK_DONE;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= 1 THEN 
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WORK_DONE;
ELSIF ETH_FL1ToFL2_CenterPSEError THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF 

(* ###################################### *)
E_ManInitStep.CENTR_PSE_WORK_DONE:
ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
distep_Work_MAN_INIT:= E_ManInitStep.TRAY_OUT_CENTR_OPEN;	


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.TRAY_OUT_CENTR_OPEN:
machine.center.fastStop ();
machine.tray.fastStart ();
IF (trawersingCycleCounter > 1000000) THEN
	xMB_TrawersingCycleMax:= TRUE;	
END_IF 
distep_Work_MAN_INIT:= E_ManInitStep.PASS_1820;


(* ###################################### *)
E_ManInitStep.PASS_1820:
distep_Work_MAN_INIT:= E_ManInitStep.PASS_2000;





(* ############################################################################################################## *)
(* ###################################### *)
(* ###################################### *)
E_ManInitStep.PASS_2000:
distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;

(* ###################################### *)
E_ManInitStep.CENTR_PSE_MOVE_WORK_2:
machine.pseCentrFiller.drive.moveWorkPostion();
distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_WORK_2;

(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_WORK_2:
IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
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
distep_Work_MAN_INIT:= E_ManInitStep.CLOSE_NOZZLES;


(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.CLOSE_NOZZLES:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;
END_FOR	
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
wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	machine.vBurkPos[inx].setPosition ();	
END_FOR
distep_Work_MAN_INIT:= E_ManInitStep.BURKERT_WAIT_POS;

(* ###################################### *)
E_ManInitStep.BURKERT_WAIT_POS:
TON_WaitForBrukert(IN:= TRUE, PT:= T#10S, Q=> , ET=> );

(*IF machine.vBurkPos[1].state.posOk AND machine.vBurkPos[2].state.posOk AND machine.vBurkPos[3].state.posOk AND machine.vBurkPos[4].state.posOk AND
	 machine.vBurkPos[5].state.posOk AND machine.vBurkPos[6].state.posOk AND machine.vBurkPos[7].state.posOk AND machine.vBurkPos[8].state.posOk AND
	  machine.vBurkPos[9].state.posOk AND machine.vBurkPos[10].state.posOk AND machine.vBurkPos[11].state.posOk AND machine.vBurkPos[12].state.posOk AND
	   machine.vBurkPos[13].state.posOk AND machine.vBurkPos[14].state.posOk AND machine.vBurkPos[15].state.posOk AND machine.vBurkPos[16].state.posOk AND
	machine.vBurkPos[17].state.posOk AND machine.vBurkPos[18].state.posOk AND machine.vBurkPos[19].state.posOk AND machine.vBurkPos[20].state.posOk AND
	 machine.vBurkPos[21].state.posOk AND machine.vBurkPos[22].state.posOk AND machine.vBurkPos[23].state.posOk AND machine.vBurkPos[24].state.posOk AND
	  machine.vBurkPos[25].state.posOk AND machine.vBurkPos[26].state.posOk AND machine.vBurkPos[27].state.posOk AND machine.vBurkPos[28].state.posOk AND
	   machine.vBurkPos[29].state.posOk AND machine.vBurkPos[30].state.posOk AND machine.vBurkPos[31].state.posOk AND machine.vBurkPos[32].state.posOk THEN
	distep_Work_MAN_INIT:= E_ManInitStep.BURKERT_DONE;*)
IF worker_positioner_valves.xAllBurkertPosOk THEN
	distep_Work_MAN_INIT:= E_ManInitStep.BURKERT_DONE;  
ELSIF TON_WaitForBrukert.Q THEN
	xMBErr_BurkerInitFault:= TRUE;
 	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.safetyStatus.fillerRDY) OR ETH_PDPToFl2_SafetyOff THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF 

(* ###################################### *)
E_ManInitStep.BURKERT_DONE:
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
ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
ETH_FL2ToFL1_CentrPSE_Stop:= FALSE;

FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= FALSE;
END_FOR	

distep_Work_MAN_INIT:= E_ManInitStep.IDLE;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.ABORT:
CLR_INIT ();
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
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.IDLE;	
END_IF

END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)






