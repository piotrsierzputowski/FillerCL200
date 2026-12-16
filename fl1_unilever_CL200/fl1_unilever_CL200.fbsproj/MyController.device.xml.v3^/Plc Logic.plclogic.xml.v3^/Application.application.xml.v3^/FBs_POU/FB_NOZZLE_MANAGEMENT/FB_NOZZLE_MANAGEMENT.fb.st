__METADATA__
{
  "v3Meta": {
    "objectGuid": "ff23e502-ece5-4417-a735-792934cc3951",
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
FUNCTION_BLOCK FB_NOZZLE_MANAGEMENT
VAR_INPUT
	enable			: BOOL;
	safety			: BOOL;
	homeSens		: BOOL;
	initState		: BOOL;
	alarm			: BOOL;
	param			: NOZZLE_MANAGEMENT_PARAM;
END_VAR
VAR_IN_OUT
	MovePos_Nozzle	: MOVE_POS;
	MovePos_P1		: MOVE_POS;
END_VAR
VAR_OUTPUT
	state			: NOZZLE_MANAGEMENT_STATE;
END_VAR
VAR
	xMoveCleanPosUp		: BOOL;
	xMoveCleanPosDown	: BOOL;
	xMoveFillingPos		: BOOL;
	

	distep_FB_NozzleMng	: DINT:= 0;
	
	
	iCntMoveP1			: INT;
	
	
	TON_MaxTimeMove		: TON;
	timMaxTimeMove		: TIME;
	
	xActuator			: BOOL;
	
	rtrig_InSens		: R_TRIG;
	rtrig_OutSens		: R_TRIG;
	
	xTrigInSens			: BOOL;
	xTrigOutSens		: BOOL;
	TON_WaitForSafety	: TON;
	TON_WaitForHomeSens	: TON;
	
	
	distep_FB_Wr_Ctr_Imax		: DINT:= 0;
	dwActCTRL_I_max				: DWORD;
	dwNewCTRL_I_max				: DWORD;
	TON_Wait_Wr_Ctr_Imax		: TON;
	
	distep_FB_Wr_p_diff			: DINT:= 0;
	dwAct_p_diff				: DWORD;
	dwNew_p_diff				: DWORD;
	TON_Wait_Wr_p_diff			: TON;

	distep_FB_Rd_Ctr_Imax		: DINT:= 0;
	TON_Wait_Rd_Ctr_Imax		: TON;
	dwImaxRd					: DWORD;
	
	distep_FB_Rd_p_diff			: DINT:= 0;
	TON_Wait_Rd_p_diff			: TON;
	dwPdiffRd					: DWORD;
	
	ax1							: INT;
	ax2							: INT;	
	
	maxTorque					: INT;
	TON_MaxTorrque				: TON;
	
	xPwrOnEdge					: BOOL:= TRUE;
	xSendParam					: BOOL;
	R_TRIG_Init					: R_TRIG;
	
	iTrqErr: INT;

	Axis				: DAL.MOIN.IF_Axis;
	xSuccessAxisAccess	: BOOL;
	ifAxisAccess		: DAL.IF_AxisAccess;
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
(* ################################################################################################################# *)
timMaxTimeMove:= REAL_TO_TIME (param.maxMoveTime * 1000);

(* ################################################################################################################# *)
(* ################################################################################################################# *)
state.error:= state.errNozzle OR state.errPush OR state.errTimeout OR state.errSafety;

state.distep		:= distep_FB_NozzleMng;
state.actPosNozzle	:= MovePos_Nozzle.state.actPos;
state.actPosPush	:= MovePos_P1.state.actPos;

(* ################################################################################################################# *)
(* ################################################################################################################# *)
CASE distep_FB_NozzleMng OF

(* ################################################# *)
0: // idle: on clean-up/clean-down/filling request go to 100 if enabled
TON_WaitForSafety(IN:= FALSE, PT:= , Q=> , ET=> );
TON_MaxTimeMove(IN:= FALSE, PT:= , Q=> , ET=> );
IF (xMoveCleanPosUp OR xMoveCleanPosDown OR xMoveFillingPos) THEN
	IF enable THEN
		state.runing:= TRUE;
		distep_FB_NozzleMng:= 100;
	ELSE
		xMoveCleanPosUp:= FALSE;
		xMoveCleanPosDown:= FALSE;
		xMoveFillingPos:= FALSE;
		state.runing:= FALSE;
		state.moveToClean:= FALSE;
		state.moveToFilling:= FALSE;
	END_IF	
END_IF

(* ######################################################################## *)
(* ################################################# *)
100: // set P1 target/speed (wait or filling pos) for requested move, go 110
IF initState AND xMoveCleanPosUp THEN
	MovePos_P1.param.speed:= param.push_SpeedWait;
	MovePos_P1.param.target:= param.push_PosWait;
	state.moveToClean:= TRUE;
	state.moveToFilling:= FALSE;
	distep_FB_NozzleMng:= 110;
ELSIF initState AND xMoveCleanPosDown THEN
	MovePos_P1.param.speed:= param.push_SpeedWait;
	MovePos_P1.param.target:= param.push_PosWait;
	state.moveToClean:= TRUE;
	state.moveToFilling:= FALSE;
	distep_FB_NozzleMng:= 110;
ELSIF initState AND xMoveFillingPos THEN
	MovePos_P1.param.speed:= param.push_SpeedFilling;
	MovePos_P1.param.target:= param.push_PosFilling;
	state.moveToClean:= FALSE;
	state.moveToFilling:= TRUE;
	distep_FB_NozzleMng:= 110;
END_IF

(* ################################################# *)
110: // init nozzle axis, set target to safety-push position
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.nozzle_SpeedHome;
MovePos_Nozzle.param.target:= param.nozzle_PosSafetyPush; 
distep_FB_NozzleMng:= 120;

(* ################################################# *)
120: // move nozzle axis to safety-push pos, wait done then go 130
MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_FB_NozzleMng:= 130;
ELSIF machine.MovePos_Nozzle.state.error THEN
	state.errNozzle:= TRUE;
	distep_FB_NozzleMng:= 5000;
ELSIF alarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
ELSIF (NOT xMoveCleanPosUp) AND (NOT xMoveCleanPosDown) AND (NOT xMoveFillingPos) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
END_IF

(* ################################################# *)
130: // count P1 moves, reset safety wait timer, go 140
iCntMoveP1:= iCntMoveP1 + 1;
TON_WaitForSafety(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForSafety.Q) THEN
	distep_FB_NozzleMng:= 140;
END_IF

(* ################################################# *)
140: // start P1 move if home sensor OK, wait done (2s safety check), go 150
IF homeSens THEN
	MovePos_P1.drive.startMove ();	
END_IF
TON_WaitForSafety(IN:= TRUE, PT:= T#2S, Q=> , ET=> );

IF MovePos_P1.state.done THEN
	MovePos_P1.drive.init ();
	distep_FB_NozzleMng:= 150;
ELSIF MovePos_P1.state.error THEN
	MovePos_P1.drive.init ();
	state.errPush:= TRUE;
	distep_FB_NozzleMng:= 5000;
ELSIF alarm THEN
	MovePos_P1.drive.stopMove ();
	MovePos_P1.drive.init ();
	distep_FB_NozzleMng:= 5000;
ELSIF TON_WaitForSafety.Q AND (NOT homeSens) THEN
	MovePos_P1.drive.stopMove ();
	MovePos_P1.drive.init ();
	state.errSafety:= TRUE;
	distep_FB_NozzleMng:= 5000;
ELSIF (NOT xMoveCleanPosUp) AND (NOT xMoveCleanPosDown) AND (NOT xMoveFillingPos) THEN
	MovePos_P1.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
END_IF

(* ################################################# *)
150: // init nozzle axis, set target to home position
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.nozzle_SpeedHome;
MovePos_Nozzle.param.target:= param.nozzle_PosHome; 
distep_FB_NozzleMng:= 160;

(* ################################################# *)
160: // move nozzle axis to home position, wait done then go 170
MovePos_Nozzle.drive.startMove ();
IF MovePos_Nozzle.state.done THEN
	MovePos_Nozzle.drive.init ();
	distep_FB_NozzleMng:= 170;
ELSIF MovePos_Nozzle.state.error THEN
	state.errNozzle:= TRUE;
	distep_FB_NozzleMng:= 5000;
ELSIF alarm THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
ELSIF (NOT xMoveCleanPosUp) AND (NOT xMoveCleanPosDown) AND (NOT xMoveFillingPos) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
END_IF

(* ################################################# *)
170: // branch: clean-down to 200, filling to 300, else finish (1000)
MovePos_Nozzle.drive.init ();
IF xMoveCleanPosDown THEN
	distep_FB_NozzleMng:= 200;	
ELSIF xMoveFillingPos THEN
	distep_FB_NozzleMng:= 300;
ELSE
	distep_FB_NozzleMng:= 1000;
END_IF


(* ######################################################################## *)
(* ################################################# *)
200: // set nozzle move to cleaning pos
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.nozzle_SpeedCleaning;	// was swapped with the target
MovePos_Nozzle.param.target:= param.nozzle_PosCleaning; 
distep_FB_NozzleMng:= 210;

(* ################################################# *)
210: // move nozzle axis to cleaning position, wait done then go 220
MovePos_Nozzle.drive.startMove ();
IF MovePos_Nozzle.state.done THEN
	MovePos_Nozzle.drive.init ();
	distep_FB_NozzleMng:= 220;
ELSIF MovePos_Nozzle.state.error THEN
	state.errNozzle:= TRUE;
	distep_FB_NozzleMng:= 5000;
ELSIF alarm THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
ELSIF (NOT xMoveCleanPosUp) AND (NOT xMoveCleanPosDown) AND (NOT xMoveFillingPos) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
END_IF

(* ################################################# *)
220: // cleaning position reached, go to finish (1000)
distep_FB_NozzleMng:= 1000;

(* ######################################################################## *)
(* ################################################# *)
300: // set nozzle move to wait pos
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.nozzle_SpeedWait;		// was swapped with the target
MovePos_Nozzle.param.target:= param.nozzle_PosWait; 
distep_FB_NozzleMng:= 310;

(* ################################################# *)
310: // move nozzle axis to wait position, wait done then go 320
MovePos_Nozzle.drive.startMove ();
IF MovePos_Nozzle.state.done THEN
	MovePos_Nozzle.drive.init ();
	distep_FB_NozzleMng:= 320;
ELSIF MovePos_Nozzle.state.error THEN
	state.errNozzle:= TRUE;
	distep_FB_NozzleMng:= 5000;
ELSIF alarm THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
ELSIF (NOT xMoveCleanPosUp) AND (NOT xMoveCleanPosDown) AND (NOT xMoveFillingPos) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleMng:= 5000;
END_IF

(* ################################################# *)
320: // wait position reached, go to finish (1000)
distep_FB_NozzleMng:= 1000;

(* ######################################################################## *)
(* ################################################# *)
1000: // clear move requests, init nozzle and P1 drives, go 1010
clrMove ();
MovePos_Nozzle.drive.init ();
MovePos_P1.drive.init ();
distep_FB_NozzleMng:= 1010;

(* ################################################# *)
1010: // reset running flags, set done; return to 0 if no error
state.runing:= FALSE;
state.moveToClean:= FALSE;
state.moveToFilling:= FALSE;
state.done:= TRUE;
IF (NOT state.error) THEN
	distep_FB_NozzleMng:= 0;	
END_IF

(* ######################################################################## *)
(* ################################################# *)
5000: // error: clear moves, init drives, reset state flags, go 5010
clrMove ();
MovePos_Nozzle.drive.init ();
MovePos_P1.drive.init ();
state.runing:= FALSE;
state.moveToClean:= FALSE;
state.moveToFilling:= FALSE;
state.done:= FALSE;
distep_FB_NozzleMng:= 5010;

(* ################################################# *)
5010: // stop nozzle and P1 axis motion, go 5020
MovePos_Nozzle.drive.stopMove ();
MovePos_P1.drive.stopMove ();
distep_FB_NozzleMng:= 5020;

(* ################################################# *)
5020: // wait until alarm and error cleared, then return to idle 0
IF (NOT alarm) AND (NOT state.error) THEN
	distep_FB_NozzleMng:= 0;
END_IF


END_CASE

(* ################################################################################################################# *)
(* ################################################################################################################# *)
