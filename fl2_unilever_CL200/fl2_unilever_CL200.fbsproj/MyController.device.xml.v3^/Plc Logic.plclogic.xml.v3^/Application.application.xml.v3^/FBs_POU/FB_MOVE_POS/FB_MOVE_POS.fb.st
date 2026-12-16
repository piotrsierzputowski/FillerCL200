__METADATA__
{
  "v3Meta": {
    "objectGuid": "0cef91b8-0bcc-4a34-a2e0-84c874559e65",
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
FUNCTION_BLOCK FB_MOVE_POS
VAR_INPUT
	enable			: BOOL;
	actTorque		: INT;
	jogRun			: BOOL;
	safety			: BOOL;
	safetyCtrlDown	: BOOL;
	safetyCtrlUp	: BOOL;
	autorisation	: BOOL;
	param			: MOVE_POS_PARAM;
	ifAxisDevice 	: DAL.IF_DeviceAccess;
END_VAR
(*VAR_IN_OUT
	//Axis			: AXIS_REF_SM3;
	Axis				: 	DAL.MOIN.IF_Axis;
END_VAR*)
VAR_OUTPUT
	state			: MOVE_POS_STATE;
END_VAR
VAR
	Axis						: DAL.MOIN.IF_Axis;
	xSuccessAxisAccess			: BOOL;
	ifAxisAccess				: DAL.IF_AxisAccess;
	
	xStart						: BOOL;
	xRelStart					: BOOL;
	xStop						: BOOL;
	xContinue					: BOOL;
	
	distep_FB_MovePos			: DINT:= 0;
	
	acc							: REAL;
	dcc							: REAL;
	xMoveDown					: BOOL;
	
	MC_MoveABS_MP				: PLCO.MC_MoveAbsolute;
	jrk							: REAL;		// FIL-10: jerk of the current direction
	MC_MoveREL_MP				: PLCO.MC_MoveRelative;
	MC_Stop_MP					: PLCO.MC_Stop;
	MC_Reset_MP					: PLCO.MC_Reset;
	
	xMCStop						: BOOL;
	TON_Stop_MP					: TON;
	xMCReset					: BOOL;
	TON_Reset_MP				: TON;
	
	TON_WaitForMovePos 			: TON;
	timMaxTimeMove				: TIME;
	
	maxTorque					: INT;
	TON_MaxTorrque				: TON;
	iTrqErr						: INT;
	wExitCode					: WORD;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xSuccessAxisAccess	:= __QUERYINTERFACE(ifAxisDevice, ifAxisAccess);// access the Axis structure within the DeviceAccess interface ifAxis
IF xSuccessAxisAccess THEN
	Axis			:= ifAxisAccess.Axis;
END_IF
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
state.error:= state.errAxis OR state.errSafetyDown OR state.errSafetyUp OR state.errStop OR state.errMaxTorque;

(* ###################################################################################################################### *)
IF (param.target > Axis.lrPosition) THEN
	acc:= param.accDown;
	dcc:= param.dccDown;
	jrk:= SEL(param.jerkDown > 0, param.jerk, param.jerkDown);
	xMoveDown:= TRUE;
ELSE
	acc:= param.accUp;
	dcc:= param.dccUp;
	jrk:= SEL(param.jerkUp > 0, param.jerk, param.jerkUp);
	xMoveDown:= FALSE;
END_IF

(* ###################################################################################################################### *)
timMaxTimeMove:= REAL_TO_TIME (param.maxTimeMove * 1000);

(* ###################################################################################################################### *)
IF enable THEN
	MC_MoveABS_MP(Execute:= , Axis:= Axis,	Acceleration:= acc,	Deceleration:= dcc,	Jerk:= jrk);
	MC_MoveREL_MP(Execute:= , Axis:= Axis,	Acceleration:= acc,	Deceleration:= dcc,	Jerk:= jrk);	 


	MC_Stop_MP (Execute:= xMCStop,	Deceleration:= 500000, 	Axis:= Axis , 	Done=> , 	Error=> , 	ErrorID=> );
	TON_Stop_MP(IN:= xMCStop, PT:= T#200MS, Q=> , ET=> );
	IF TON_Stop_MP.Q THEN		xMCStop:= FALSE;	END_IF
	
	MC_Reset_MP (Execute:= xMCReset, 	Axis:= Axis, 	Done=> , 	Error=> , 	ErrorID=> );
	TON_Reset_MP(IN:= xMCReset, PT:= T#200MS, Q=> , ET=> );
	IF TON_Reset_MP.Q THEN		xMCReset:= FALSE;	END_IF
	
	state.actPos:= LREAL_TO_REAL (Axis.lrPosition);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
state.distep:= distep_FB_MovePos;

(* ################################################################################################################# *)
(* ################################################################################################################# *)
maxTorque:= ABS (actTorque);
IF (param.maxTorque > 0) THEN
	TON_MaxTorrque(IN:= (state.runing OR jogRun) AND (maxTorque > param.maxTorque), PT:= T#20MS, Q=> , ET=> );
	IF TON_MaxTorrque.Q THEN
		stopMove ();
		iTrqErr:= iTrqErr + 1;
		state.errMaxTorque:= TRUE;
	END_IF
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ################################################# *)
CASE distep_FB_MovePos OF

(* ################################################# *)
0: // Idle: on start with safety and no error go to 10 (or 250 if disabled)
IF enable AND safety AND (xStart OR xRelStart) AND (NOT xStop) AND (NOT state.error) AND param.enable THEN
	state.done:= FALSE;
	clrError ();
	xMCReset:= FALSE;
	xMCStop:= FALSE;
	MC_MoveABS_MP.Execute:= FALSE;
	IF autorisation THEN
	distep_FB_MovePos:= 10;
	ELSE
		xStart:= FALSE;
		xRelStart:= FALSE;
	END_IF
ELSIF enable AND safety AND (xStart OR xRelStart) AND (NOT xStop) AND (NOT state.error) AND (NOT param.enable) THEN
	state.done:= FALSE;
	state.runing:= TRUE;
	clrError ();
	xMCReset:= FALSE;
	xMCStop:= FALSE;
	MC_MoveABS_MP.Execute:= FALSE;
	IF autorisation THEN
	distep_FB_MovePos:= 250;
	ELSE
		xStart:= FALSE;
		xRelStart:= FALSE;
	END_IF
ELSIF enable AND safety AND (xStart OR xRelStart) AND xStop THEN
	distep_FB_MovePos:= 1000;
ELSIF enable AND xStop THEN
	distep_FB_MovePos:= 1000;	
END_IF


(* ################################################# *)
10: // Clear move execute, wait for MC blocks idle, go to 20
MC_MoveABS_MP.Execute:= FALSE;
MC_MoveREL_MP.Execute:= FALSE;
IF (NOT MC_MoveABS_MP.Done) AND (NOT MC_MoveABS_MP.Error) AND (NOT xMCStop) AND (NOT xMCReset) THEN
	distep_FB_MovePos:= 20;
END_IF

(* ################################################# *)
20: // Axis standstill -> 200; error stop -> 50; else go to 30 (stop)
distep_FB_MovePos:= 200;

IF Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill THEN
	distep_FB_MovePos:= 200;
ELSE
	IF Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop THEN
		distep_FB_MovePos:= 50;
	ELSE
		distep_FB_MovePos:= 30;
	END_IF
END_IF


(* ################################################# *)
30: // Issue MC_Stop on axis, go to 40
xMCStop:= TRUE;
distep_FB_MovePos:= 40;

(* ################################################# *)
40: // Wait for MC_Stop pulse to finish, go to 50
IF (NOT xMCStop) THEN
	distep_FB_MovePos:= 50;	
END_IF

(* ################################################# *)
50: // Axis standstill -> 200, else issue MC_Reset and go to 60
distep_FB_MovePos:= 200;

IF Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill THEN
	distep_FB_MovePos:= 200;
ELSE
	xMCReset:= TRUE;
	distep_FB_MovePos:= 60;
END_IF


(* ################################################# *)
60: // Wait for reset pulse to end and timer cleared, go to 70
TON_WaitForMovePos (IN:= FALSE , PT:= , Q=> , ET=> );
IF (NOT xMCReset) AND (NOT TON_WaitForMovePos.Q) THEN
	distep_FB_MovePos:= 70;
END_IF


(* ################################################# *)
70: // Wait 200 ms, then go to 80
TON_WaitForMovePos (IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_WaitForMovePos.Q THEN
	distep_FB_MovePos:= 80;
END_IF

(* ################################################# *)
80: // Axis standstill -> 200, else axis error -> 300
distep_FB_MovePos:= 200;

IF Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill THEN
	distep_FB_MovePos:= 200;
ELSE
	distep_FB_MovePos:= 300;
END_IF


(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
200: // Load absolute target and speed, go to 210; relative start -> 700
IF xStart THEN
	MC_MoveABS_MP.Position:= param.target;
	MC_MoveABS_MP.Velocity:= param.speed;
	MC_MoveABS_MP.Execute:= FALSE;
	TON_WaitForMovePos (IN:= FALSE);
	IF (NOT TON_WaitForMovePos.Q) AND (NOT MC_MoveABS_MP.Done) AND (NOT MC_MoveABS_MP.Error) THEN
		distep_FB_MovePos:= 210;
	END_IF
ELSIF xRelStart THEN
	distep_FB_MovePos:= 700;
END_IF


(* ################################################# *)
210: // Start absolute move, set running, go to 220; if stop request -> 500
IF (NOT xStop) THEN
	MC_MoveABS_MP.Execute:= TRUE;
	state.runing:= TRUE;
	wExitCode:= 0;
	distep_FB_MovePos:= 220;
ELSE
	xStart:= FALSE;
	distep_FB_MovePos:= 500;
END_IF

(* ################################################# *)
220: // Wait move done->250; continue->230; error/timeout->300; safety->600
MC_MoveABS_MP.Execute:= TRUE;
TON_WaitForMovePos (IN:=TRUE  , PT:= timMaxTimeMove , Q=> , ET=> );
IF MC_MoveABS_MP.Done THEN
	MC_MoveABS_MP.Execute:= FALSE;
	distep_FB_MovePos:= 250;
ELSIF xContinue THEN
	MC_MoveABS_MP.Execute:= FALSE;
	distep_FB_MovePos:= 230;
ELSIF (MC_MoveABS_MP.Error OR MC_MoveABS_MP.CommandAborted) AND (NOT xStop) THEN
	MC_MoveABS_MP.Execute:= FALSE;
	wExitCode:= 10;
	distep_FB_MovePos:= 300;
ELSIF (Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xStop) THEN
	MC_MoveABS_MP.Execute:= FALSE;
	wExitCode:= 20;
	distep_FB_MovePos:= 300;
ELSIF TON_WaitForMovePos.Q THEN
	MC_MoveABS_MP.Execute:= FALSE;
	wExitCode:= 30;
	distep_FB_MovePos:= 300;
ELSIF (NOT safety) AND safetyCtrlDown AND xMoveDown THEN
	MC_MoveABS_MP.Execute:= FALSE;
	xMCStop:= TRUE;
	state.errSafetyDown:= TRUE;
	distep_FB_MovePos:= 600;
ELSIF (NOT safety) AND safetyCtrlUp AND (NOT xMoveDown) THEN
	MC_MoveABS_MP.Execute:= FALSE;
	xMCStop:= TRUE;
	state.errSafetyUp:= TRUE;
	distep_FB_MovePos:= 600;
ELSIF xStop  THEN
	MC_MoveABS_MP.Execute:= FALSE;
	distep_FB_MovePos:= 500;
ELSIF (NOT xStart) AND (NOT xStop) THEN
	MC_MoveABS_MP.Execute:= FALSE;
	distep_FB_MovePos:= 500;
ELSIF (NOT autorisation) THEN
	MC_MoveABS_MP.Execute:= FALSE;
	xMCStop:= TRUE;
	state.errSafetyUp:= TRUE;
	distep_FB_MovePos:= 600;
END_IF

(* ################################################# *)
230: // Reload target and speed for continued move, go back to 210
MC_MoveABS_MP.Position:= param.target;
MC_MoveABS_MP.Velocity:= param.speed;
MC_MoveABS_MP.Execute:= FALSE;
xContinue:= FALSE;
distep_FB_MovePos:= 210;

(* ################################################# *)
250: // Move done: clear errors, set done, go to 1000
clrError ();
state.done:= TRUE;
distep_FB_MovePos:= 1000;

(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
300: // Axis error: set error flag, clear done, go to 1000
state.done:= FALSE;
state.errAxis:= TRUE;
distep_FB_MovePos:= 1000;


(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
500: // Issue MC_Stop on axis, go to 510
xMCStop:= TRUE;
distep_FB_MovePos:= 510;

(* ################################################# *)
510: // Wait for MC_Stop pulse to finish, go to 520
IF (NOT xMCStop) THEN
	distep_FB_MovePos:= 520;	
END_IF

(* ################################################# *)
520: // Stopped: clear done and stop request, go to 1000
state.done:= FALSE;
xStop:= FALSE;
distep_FB_MovePos:= 1000;


(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
600: // Safety stop: wait for MC_Stop pulse to finish, go to 610
IF (NOT xMCStop) THEN
	distep_FB_MovePos:= 610;	
END_IF

(* ################################################# *)
610: // Clear done and stop request, go to 1000
state.done:= FALSE;
xStop:= FALSE;
distep_FB_MovePos:= 1000;



(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
700: // Load relative distance and speed, wait MC idle, go to 710
MC_MoveREL_MP.Distance:= param.target;
MC_MoveREL_MP.Velocity:= param.speed;
MC_MoveREL_MP.Execute:= FALSE;
TON_WaitForMovePos (IN:= FALSE);
IF (NOT TON_WaitForMovePos.Q) AND (NOT MC_MoveREL_MP.Done) AND (NOT MC_MoveREL_MP.Error) THEN
	distep_FB_MovePos:= 710;
END_IF

(* ################################################# *)
710: // Start relative move, set running, go to 720; if stop request -> 500
IF (NOT xStop) THEN
	MC_MoveREL_MP.Execute:= TRUE;
	state.runing:= TRUE;
	distep_FB_MovePos:= 720;
ELSE
	xRelStart:= FALSE;
	distep_FB_MovePos:= 500;
END_IF

(* ################################################# *)
720: // Wait rel. move done->750; error/timeout->300; safety->600; stop->500
MC_MoveREL_MP.Execute:= TRUE;
TON_WaitForMovePos (IN:=TRUE  , PT:= timMaxTimeMove , Q=> , ET=> );
IF MC_MoveREL_MP.Done THEN
	MC_MoveREL_MP.Execute:= FALSE;
	distep_FB_MovePos:= 750;
ELSIF (MC_MoveREL_MP.Error OR MC_MoveREL_MP.CommandAborted) AND (NOT xStop) THEN
	MC_MoveREL_MP.Execute:= FALSE;
	distep_FB_MovePos:= 300;
ELSIF (Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xStop) THEN
	MC_MoveREL_MP.Execute:= FALSE;
	distep_FB_MovePos:= 300;
ELSIF TON_WaitForMovePos.Q THEN
	MC_MoveREL_MP.Execute:= FALSE;
	distep_FB_MovePos:= 300;
ELSIF (NOT safety) AND safetyCtrlDown AND xMoveDown THEN
	MC_MoveREL_MP.Execute:= FALSE;
	xMCStop:= TRUE;
	state.errSafetyDown:= TRUE;
	xRelStart:= FALSE;
	distep_FB_MovePos:= 600;
ELSIF (NOT safety) AND safetyCtrlUp AND (NOT xMoveDown) THEN
	MC_MoveREL_MP.Execute:= FALSE;
	xMCStop:= TRUE;
	state.errSafetyUp:= TRUE;
	xRelStart:= FALSE;
	distep_FB_MovePos:= 600;
ELSIF xStop  THEN
	MC_MoveREL_MP.Execute:= FALSE;
	xRelStart:= FALSE;
	distep_FB_MovePos:= 500;
ELSIF (NOT xRelStart) AND (NOT xStop) THEN
	MC_MoveREL_MP.Execute:= FALSE;
	distep_FB_MovePos:= 500;
ELSIF (NOT autorisation) THEN
	MC_MoveABS_MP.Execute:= FALSE;
	xMCStop:= TRUE;
	state.errSafetyUp:= TRUE;
	distep_FB_MovePos:= 600;
END_IF

(* ################################################# *)
750: // Relative move done: clear errors, set done, go to 1000
clrError ();
state.done:= TRUE;
distep_FB_MovePos:= 1000;





(* ################################################# *)
(* ################################################# *)
1000: // End: clear start/stop requests and running flag, return to 0
xStart:= FALSE;
xRelStart:= FALSE;
xStop:= FALSE;
state.runing:= FALSE;
distep_FB_MovePos:= 0;

END_CASE





(* ###################################################################################################################### *)
