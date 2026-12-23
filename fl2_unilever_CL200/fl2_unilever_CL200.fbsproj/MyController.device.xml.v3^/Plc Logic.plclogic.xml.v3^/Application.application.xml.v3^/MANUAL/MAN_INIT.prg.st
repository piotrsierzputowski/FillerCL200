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
(*
	Purpose     : Runs the machine initialization sequence: resets axes, homes nozzle N1 and push P1 axes, homes centring PSE, positions Burkert valves.
	Called from : POU_Main
*)
VAR
	TON_WaitForRynWys: TON;
	
	g_b_HomeDone: BOOL;
	g_b_HomeErr: BOOL;
	
	TON_WaitForZx_Init: TON;
	g_W_CntRST: WORD;
	TON_Reseting: TON;
	
	TON_WaitForHoming	: TON;
	iInitRun			: INT;
	
	distep_SetOPosP1 : DINT:=0;
	xSet0PosP1: BOOL;
	
	TON_WaitForBrukert: TON;
	xTestMoveHome		: BOOL;
	xTestMoveWork		: BOOL;
	
	TON_WaitForCentrStart : TON;
	TON_CentrStop		: TON;
	TON_WaitForCleanOff	: TON;
	
	inx : INT;
END_VAR
VAR CONSTANT	// FIL-19
	HOMING_OFFSET_DIST		: LREAL := 10.0;		// [0.1 mm] relative move of N1 / P1 after homing
	HOMING_OFFSET_SPEED		: LREAL := 100.0;		// [0.1 mm/s]
	HOMING_INIT_SPEED		: REAL := 500.0;		// [0.1 mm/s] MovePos_Nozzle / MovePos_P1 speed set after homing
	MAX_TRAVERSING_CYCLES	: DINT := 1000000;		// more cycles: xMB_TraversingCycleMax
	CENTR_POS_TOL			: REAL := 1.0;			// [mm] centring in the home / work position
	CENTR_WORK_SKIP_TOL		: REAL := 1.5;			// [mm] centring closer to the work position: no move
	TIM_TRAY_WAIT			: TIME := T#2S;
	TIM_CLEANING_OFF		: TIME := T#20S;
	TIM_CENTR_START			: TIME := T#3S;			// FL1 takes the request of the work position
	TIM_CENTR_WORK			: TIME := T#130S;		// longer than start + move timeout of FB_PSE_x3 (5 s + 120 s)
	TIM_CENTR_STOP			: TIME := T#500MS;		// stop request long enough for FL1 to read it
	TIM_N1_HOMING			: TIME := T#120S;
	TIM_P1_HOMING			: TIME := T#240S;
	TIM_BURKERT_POS			: TIME := T#10S;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
xMBRun_INIT:= 		wMBRun_Manual.15;
xMBStop_INIT:= 		wMBStop_Manual.15;

xMBRun_CenterPseDown_Confirm:= 		wMBRun_Confirm.2;
xMBRun_CenterPseDown_Skip	:= 		wMBRun_Confirm.3;

machine.state.centerPseSafetyPos:= ETH_FL1ToFL2_CenterPseSafetyPos;

IF (NOT machine.state.emergencyDelayed) THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;	
END_IF


(* ############################################################################################################## *)
IF xMBRun_CenterPseDown_Skip AND (NOT machine.state.initializationRunning) THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	wMBRun_Confirm.3 := FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF xTestMoveHome THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
	xTestMoveHome:= FALSE;
END_IF
IF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= CENTR_POS_TOL THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
END_IF

IF xTestMoveWork THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= TRUE;
	xTestMoveWork:= FALSE;
END_IF

IF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= CENTR_POS_TOL THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
END_IF



(* ############################################################################################################## *)
(* ############################################################################################################## *)
// stop request to FL1: long enough to be read, then released so that FL1 can move the centring
TON_CentrStop(IN:= ETH_FL2ToFL1_CentrPSE_Stop, PT:= TIM_CENTR_STOP, Q=> , ET=> );
IF TON_CentrStop.Q THEN
	ETH_FL2ToFL1_CentrPSE_Stop:= FALSE;
END_IF

xMB_Vent_Stop:= TRUE;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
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
IF ((xMBRun_INIT OR machine.cmd.init) AND (NOT machine.state.initializationStatus) AND machine.io.in.PowerOn) THEN
	xMBRun_INIT:= FALSE;
	wMBRun_Manual.15 := FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CLEAR;
ELSIF machine.cmd.init AND machine.io.in.PowerOn THEN
	wMBRun_Manual.15 := FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CLEAR;	
END_IF
IF (xMBRun_INIT OR machine.cmd.init) AND (NOT machine.state.initializationStatus) AND (NOT machine.io.in.PowerOn) THEN
	xMBRun_INIT:= FALSE;
	CLR_INIT ();
	machine.state.manualMode:= FALSE;
	machine.io.out.FlexStart:= FALSE;
	machine.io.out.FlexFastStart:= FALSE;
	machine.cmd.init:= FALSE;
	wMBRun_Manual.15 := FALSE;
END_IF

IF xMBStop_INIT THEN
	xMBStop_INIT:= FALSE;
	CLR_INIT ();
	machine.io.out.FlexStart:= FALSE;
	machine.io.out.FlexFastStart:= FALSE;
	machine.cmd.init:= FALSE;
	wMBStop_Manual.15 := FALSE;
END_IF

(* ################################################### *)
(* ###################################### *)
E_ManInitStep.CLEAR:
CLR_INIT ();
machine.sealingCleanValve.fastStop();
machine.state.manualMode:= FALSE;
machine.io.out.FlexStart:= FALSE;
machine.io.out.FlexFastStart:= FALSE;

machine.state.capper_CycleStart:= FALSE;
machine.state.capper_CycleEnd:= FALSE;

(* Check whether the pumps are vented *)
machine.state.initializationRunning:= TRUE;
machine.state.convSlowModeForCleaning:= FALSE;
machine.state.startDosing:= FALSE;
fillerMachine.dosingModule.drive.init ();
fillerMachine.fillerModule.drive.init ();

machine.sealingCleanValve.fastStop();
machine.state.endProductionTankCancel:= FALSE;
xMB_Vent_Stop:= TRUE;
machine.cmd.init:= FALSE;
iInitRun:= iInitRun + 1;
distep_Work_MAN_INIT:= E_ManInitStep.TRAY_WAIT;

(* ###################################### *)
E_ManInitStep.TRAY_WAIT:
TON_WaitForRynWys(IN:=TRUE,PT:= TIM_TRAY_WAIT);
IF TON_WaitForRynWys.Q THEN
	TON_WaitForRynWys(IN:=FALSE);
	distep_Work_MAN_INIT:= E_ManInitStep.RESET_AXES_ERRORS;
END_IF

(* ###################################### *)
E_ManInitStep.RESET_AXES_ERRORS:
IF (N1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_N1) THEN
	xReset_N1:= TRUE;
END_IF
IF (P1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_P1) THEN
	xReset_P1:= TRUE;
END_IF
distep_Work_MAN_INIT:= E_ManInitStep.WAIT_AXES_RESET;

(* ###################################### *)
E_ManInitStep.WAIT_AXES_RESET:
IF (NOT xReset_N1) AND (NOT xReset_P1) THEN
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
TON_WaitForCleanOff(IN:= TRUE, PT:= TIM_CLEANING_OFF, Q=> , ET=> );

IF (NOT xMB_EmptyingTankAutoClean) AND (NOT xMB_AutoCleaning) AND (NOT xMB_AutoVentingStart) AND
	(NOT machine.nozzlePosCleaning.state.runing) AND (NOT machine.tankEmptying.state.running) THEN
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
E_ManInitStep.CLEAR_HMI_REGISTERS:
wMBRun_NozzleValves:= wMBRun_NozzleValves AND ( 2#1111_0000_0000_0000);
wMBStop_NozzleValves:= wMBStop_NozzleValves AND ( 2#1111_0000_0000_0000);
wMBRun_Valves:= wMBRun_Valves AND ( 2#1111_1111_1110_0001);
wMBStop_Valves:= wMBStop_Valves AND ( 2#1111_1111_1110_0001);
machine.tray.init ();
distep_Work_MAN_INIT:= E_ManInitStep.CHECK_TRAY;

(* ###################################### *)
E_ManInitStep.CHECK_TRAY:
IF machine.tray.state.inOK OR machine.io.in.TrayInSens OR (NOT machine.config.trayCheckEn) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.N1_HOMING_SELECT;
ELSIF machine.tray.state.inErr AND machine.config.trayCheckEn THEN
	xMBErr_DripTray:= TRUE;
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

TON_WaitForHoming(IN:= TRUE, PT:= TIM_N1_HOMING, Q=> , ET=> );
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
machine.MovePos_Nozzle.param.speed:= HOMING_INIT_SPEED;
machine.MovePos_Nozzle.param.target:= 0;
MC_MoveRel_N1.Execute:= FALSE;
MC_MoveRel_N1.Distance:= HOMING_OFFSET_DIST;
MC_MoveRel_N1.Velocity:= HOMING_OFFSET_SPEED;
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
machine.MovePos_Nozzle.param.speed:= N1_HOME_SPEED;
machine.MovePos_Nozzle.param.target:= N1_HOME_POS;
distep_Work_MAN_INIT:= E_ManInitStep.N1_MOVE_HOME_POS;

(* ###################################### *)
E_ManInitStep.N1_MOVE_HOME_POS:
IF machine.tray.state.inOK OR machine.io.in.TrayInSens OR (NOT machine.config.trayCheckEn) THEN
	machine.MovePos_Nozzle.drive.startMove ();
ELSE
	xMBErr_DripTray:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_Work_MAN_INIT:= E_ManInitStep.N1_AT_HOME_POS;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.tray.state.inOK) AND (NOT machine.io.in.TrayInSens) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xMBErr_DripTray:= TRUE;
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
machine.MovePos_Nozzle.param.speed:= N1_HOME_SPEED/2;
machine.MovePos_Nozzle.param.target:= N1_P1_SAFETY_POS;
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
	wMBRun_Confirm.2 := FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_MOVE_HOME;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	wMBRun_Confirm.3 := FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_MOVE_HOME:
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_HOME;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= CENTR_POS_TOL THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_HOME;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_HOME:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_HOME_DONE;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= CENTR_POS_TOL THEN 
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
TON_WaitForHoming(IN:= TRUE, PT:= TIM_P1_HOMING, Q=> , ET=> );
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
machine.MovePos_P1.param.speed:= HOMING_INIT_SPEED;
machine.MovePos_P1.param.target:= 0;
MC_MoveRel_P1.Execute:= FALSE;
MC_MoveRel_P1.Distance:= HOMING_OFFSET_DIST;
MC_MoveRel_P1.Velocity:= HOMING_OFFSET_SPEED;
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


(* ###################################################################### *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_3_WAIT_CONFIRM:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	wMBRun_Confirm.2 := FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_MOVE_HOME;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	wMBRun_Confirm.3 := FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_3_MOVE_HOME:
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_WAIT_HOME;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= CENTR_POS_TOL THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_WAIT_HOME;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_3_WAIT_HOME:
IF (NOT ETH_FL1ToFL2_CenterPSEDone) AND (ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) > CENTR_POS_TOL) THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;	
END_IF
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_3_HOME_DONE;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= CENTR_POS_TOL THEN 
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


(* ###################################################################### *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_WAIT_CONFIRM:
IF xMBRun_CenterPseDown_Confirm THEN
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMBRun_CenterPseDown_Skip:= FALSE;
	wMBRun_Confirm.2 := FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_MOVE_HOME;
ELSIF xMBRun_CenterPseDown_Skip THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	wMBRun_Confirm.3 := FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	xMBRun_CenterPseDown_Skip:= FALSE;
	xMBRun_CenterPseDown_Confirm:= FALSE;
	xMB_CenterPseMoveConfirm:= FALSE;
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1111_1111_0011);
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_MOVE_HOME:
ETH_FL2ToFL1_CentrPSE_MoveHome:= TRUE;
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_WAIT_HOME;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= CENTR_POS_TOL THEN 
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_WAIT_HOME;
END_IF


(* ###################################### *)
E_ManInitStep.CENTR_PSE_2_WAIT_HOME:
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_2_HOME_DONE;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEHomePos) <= CENTR_POS_TOL THEN 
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
machine.MovePos_Nozzle.param.speed:= N1_HOME_SPEED;
machine.MovePos_Nozzle.param.target:= N1_HOME_POS;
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
ELSIF (NOT machine.tray.state.inOK) AND (NOT machine.io.in.TrayInSens) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	xMBErr_DripTray:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.N1_AT_HOME_POS_2:
distep_Work_MAN_INIT:= E_ManInitStep.CHECK_TRAY_2;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.CHECK_TRAY_2:
IF machine.tray.state.inOK OR machine.io.in.TrayInSens THEN
	distep_Work_MAN_INIT:= E_ManInitStep.TRAY_OUT_CENTR_OPEN;
ELSE
	xMBErr_DripTray:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
E_ManInitStep.TRAY_OUT_CENTR_OPEN:
machine.center.init ();
machine.center.fastStop ();
machine.tray.fastStart ();
IF (traversingCycleCounter > MAX_TRAVERSING_CYCLES) THEN
	xMB_TraversingCycleMax:= TRUE;	
END_IF 
distep_Work_MAN_INIT:= E_ManInitStep.CHECK_PRODUCTION_MODE_2;


(* ###################################### *)
E_ManInitStep.CHECK_PRODUCTION_MODE_2:
IF (NOT machine.param.fl2_production) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_CHECK_WORK_POS;
END_IF


(* ############################################################################################################## *)
(* FL2 only: the centring PSE belongs to FL1, moves are requested over ETH *)
(* ###################################### *)
E_ManInitStep.CENTR_PSE_CHECK_WORK_POS:
TON_WaitForCentrStart(IN:= FALSE, PT:= , Q=> , ET=> );
IF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) < CENTR_WORK_SKIP_TOL THEN
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;
ELSE
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_MOVE_WORK;
END_IF

(* ###################################### *)
// FL1 clears Done of the previous move when it takes the request
E_ManInitStep.CENTR_PSE_MOVE_WORK:
ETH_FL2ToFL1_CentrPSE_MoveWork:= TRUE;
TON_WaitForCentrStart(IN:= TRUE, PT:= TIM_CENTR_START, Q=> , ET=> );
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	distep_Work_MAN_INIT:= E_ManInitStep.CENTR_PSE_WAIT_WORK;
ELSIF TON_WaitForCentrStart.Q THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT OR machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
END_IF

(* ###################################### *)
E_ManInitStep.CENTR_PSE_WAIT_WORK:
TON_WaitForCentrStart(IN:= TRUE, PT:= TIM_CENTR_WORK, Q=> , ET=> );
IF ETH_FL1ToFL2_CenterPSEDone THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;
ELSIF ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= CENTR_POS_TOL THEN 
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.PASS_2100;
ELSIF ETH_FL1ToFL2_CenterPSEError OR TON_WaitForCentrStart.Q THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	xMBErr_PozCentr:= TRUE;
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF xMBStop_INIT OR machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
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
TON_WaitForBrukert(IN:= TRUE, PT:= TIM_BURKERT_POS, Q=> , ET=> );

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
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF machine.state.globalAlarm THEN
	distep_Work_MAN_INIT:= E_ManInitStep.ABORT;
ELSIF (NOT machine.safetyStatus.fillerRDY) OR ETH_PDPToFl2_SafetyOff THEN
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
(* Drip tray extended, pumps vented, nozzles in upper position, centring devices in upper position  -  Initialisation OK *)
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
IF (NOT xMBErr_FAULT) THEN
	machine.MovePos_Nozzle.drive.init ();
	machine.cmd.init:= FALSE;
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_MoveHome:= FALSE;
	distep_Work_MAN_INIT:= E_ManInitStep.IDLE;	
END_IF

END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)






