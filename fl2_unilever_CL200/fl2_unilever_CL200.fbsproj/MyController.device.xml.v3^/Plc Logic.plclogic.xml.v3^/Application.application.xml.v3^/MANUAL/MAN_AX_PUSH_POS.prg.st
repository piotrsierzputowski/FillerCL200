__METADATA__
{
  "v3Meta": {
    "objectGuid": "48fbb3c5-92aa-47dd-b00e-e58ce9c6e4ed",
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
PROGRAM MAN_AX_PUSH_POS
(*
	Purpose     : Manually moves the push servo P1 between wait and filling positions on HMI command, after lifting nozzles to safety.
	Called from : MAN_WORK
*)
VAR
	distep_ManMovePush 	: DINT:= 0;
	iCntMoveP1:  INT;
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
xMBRun_PushPosOut			:= wMBRun_Cleaning.10;
xMBRun_PushPosIn			:= wMBRun_Cleaning.11;

xMBStop_PushPosOut			:= wMBStop_Cleaning.10;
xMBStop_PushPosIn			:= wMBStop_Cleaning.11;

(* ################################################################################################################################ *)
CASE distep_ManMovePush OF

(* ################### *)
0:
IF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_PushPosIn THEN
	CLR_MAN_GO_POS ();
	machine.MovePos_P1.param.speed:=  WORD_TO_REAL (wMB_ServoPush_SpeedWait);
	machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosWait);
	distep_ManMovePush:= 10;
ELSIF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_PushPosOut THEN
	CLR_MAN_GO_POS ();	
	machine.MovePos_P1.param.speed:=  WORD_TO_REAL (wMB_ServoPush_SpeedFilling);
	machine.MovePos_P1.param.target:= WORD_TO_REAL (wMB_ServoPush_PosFilling);
	distep_ManMovePush:= 10;
ELSIF machine.state.active OR (NOT machine.state.initializationStatus) THEN
	IF xMBRun_PushPosIn OR xMBRun_PushPosOut THEN
		distep_ManMovePush:= 1000;	
	END_IF
END_IF

(* ################### *)
10:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= N1_HOME_SPEED/2;
machine.MovePos_Nozzle.param.target:= N1_P1_SAFETY_POS;
IF MOTIONS_P1_GUARD.xMoveDenied THEN	// FIL-74: refused before the nozzles are lifted
	xMBErr_OtherFillerInWrongPos:= TRUE;
	distep_ManMovePush:= 1000;
ELSE
	distep_ManMovePush:= 20;
END_IF

(* ################### *)
20:
machine.MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_ManMovePush:= 30;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_ManMovePush:= 1000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_ManMovePush:= 1000;
END_IF

(* ################### *)
30:
iCntMoveP1:= iCntMoveP1 + 1;
distep_ManMovePush:= 40;

(* ################### *)
40:
IF iuDRV_Y_DigInput.0 AND (NOT MOTIONS_P1_GUARD.xMoveDenied) THEN
	machine.MovePos_P1.drive.startMove ();
END_IF
IF machine.MovePos_P1.state.done THEN
	machine.MovePos_P1.drive.init ();
	distep_ManMovePush:= 50;
ELSIF machine.MovePos_P1.state.error THEN
	machine.MovePos_P1.drive.init ();
	distep_ManMovePush:= 1000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_P1.drive.stopMove ();
	machine.MovePos_P1.drive.init ();
	distep_ManMovePush:= 1000;
ELSIF MOTIONS_P1_GUARD.xMoveDenied AND (NOT MOTIONS_P1_GUARD.xMoveActive) THEN	// FIL-74: start refused
	IF (NOT xMBErr_HNozzleDriveCollision) THEN
		xMBErr_OtherFillerInWrongPos:= TRUE;
	END_IF
	distep_ManMovePush:= 1000;
ELSIF xMBStop_PushPosIn OR xMBStop_PushPosOut THEN
	distep_ManMovePush:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
	distep_ManMovePush:= 1000;
END_IF

(* ################### *)
50:
machine.MovePos_Nozzle.drive.init ();
machine.MovePos_Nozzle.param.speed:= N1_HOME_SPEED/2;
machine.MovePos_Nozzle.param.target:= N1_HOME_POS;
distep_ManMovePush:= 60;

(* ################### *)
60:
machine.MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_ManMovePush:= 70;
ELSIF machine.MovePos_Nozzle.state.error THEN
	xMBErr_NozzlePositioning:= TRUE;
	distep_ManMovePush:= 1000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_ManMovePush:= 1000;
END_IF

(* ################### *)
70:
machine.MovePos_Nozzle.drive.init ();
distep_ManMovePush:= 1000;

(* ################### *)
1000:
CLR_MAN_GO_POS ();
distep_ManMovePush:= 0;

END_CASE

(* ################################################################################################################################ *)
xMBRun_Go_Step_In			:= wMBRun_Cleaning.12;
xMBRun_Go_Step_Out			:= wMBRun_Cleaning.13;

xMBStop_Go_Step_In			:= wMBStop_Cleaning.12;
xMBStop_Go_Step_Out			:= wMBStop_Cleaning.13;

(* ###################################################################################################################### *)
IF xMBRun_Go_Step_In THEN
	xMBRun_Go_Step_In:= FALSE;
	xCw_Push:= TRUE;
	wMBRun_Cleaning.12 := FALSE;
END_IF
IF xMBStop_Go_Step_In THEN
	xMBStop_Go_Step_In:= FALSE;
	xCw_Push:= FALSE;
	wMBStop_Cleaning.12 := FALSE;
END_IF

IF xMBRun_Go_Step_Out THEN
	xMBRun_Go_Step_Out:= FALSE;
	xCcw_Push:= TRUE;
	wMBRun_Cleaning.13 := FALSE;
END_IF
IF xMBStop_Go_Step_Out THEN
	xMBStop_Go_Step_Out:= FALSE;
	xCcw_Push:= FALSE;
	wMBStop_Cleaning.13 := FALSE;
END_IF

(* ################################################################################################################################ *)
