__METADATA__
{
  "v3Meta": {
    "objectGuid": "3195a69f-dbf3-46ed-a6a8-1c47213a8f52",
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
FUNCTION_BLOCK FB_MOVE_VEL
VAR_INPUT
	enable			: BOOL;
	safety			: BOOL;
	actTorque		: INT;
	param			: MOVE_VEL_PARAM;
	ifAxisDevice 	: DAL.IF_DeviceAccess;
END_VAR
VAR_IN_OUT
	//Axis			: AXIS_REF_SM3;
END_VAR
VAR_OUTPUT
	state			: MOVE_VEL_STATE;
END_VAR
VAR
	Axis				: DAL.MOIN.IF_Axis;
	xSuccessAxisAccess	: BOOL;
	ifAxisAccess		: DAL.IF_AxisAccess;
	
	xStart				: BOOL;
	xStop				: BOOL;
	xContinue			: BOOL;
	
	distep_FB_MoveVel	: DINT:= 0;
	
	acc					: REAL;
	dcc					: REAL;
	xMoveDown			: BOOL;
	
	MC_MoveABS_MP		: PLCO.MC_MoveAbsolute;
	MC_MoveVel_MP		: PLCO.MC_MoveVelocity;
	MC_Stop_MP			: PLCO.MC_Stop;
	MC_Reset_MP			: PLCO.MC_Reset;
		
	xMCStop				: BOOL;
	TON_Stop_MP			: TON;
	xMCReset			: BOOL;
	TON_Reset_MP		: TON;
	
	TON_WaitForMovePos  : TON;
	timMaxTimeMove		: TIME;
	

	xRdEnable			: BOOL;
	RTrigErr			: R_TRIG;
	
	maxTorque			: INT;
	TON_MaxTorrque		: TON;
	
	cycleCounter		: INT:= 0;
	
	setMaxTorque		: REAL;
	setWp_diff			: WORD;
	cntErr				: INT;
	
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xSuccessAxisAccess	:= __QUERYINTERFACE(ifAxisDevice, ifAxisAccess);// access the Axis structure within the DeviceAccess interface ifAxis
IF xSuccessAxisAccess THEN
	Axis			:= ifAxisAccess.Axis;
END_IF

(* ###################################################################################################################### *)
state.error:= state.errAxis OR state.errStop;

IF (cycleCounter < 100) THEN
	state.heaterRun:= TRUE;	
ELSE
	state.heaterRun:= FALSE;
END_IF

(* ################################################################################################################# *)
(* ################################################################################################################# *)
maxTorque:= ABS (actTorque);
IF state.heaterRun THEN
	setMaxTorque:= param.maxTorque * 1.4;
	setWp_diff:= REAL_TO_WORD (WORD_TO_REAL (param.wp_diff) * 1.4);
ELSE
	setMaxTorque:= param.maxTorque * 1.2;
	setWp_diff:= REAL_TO_WORD (WORD_TO_REAL (param.wp_diff) * 1.2);	
END_IF
 
(* ################################################################################################################# *)
IF state.running THEN
	TON_MaxTorrque(IN:= state.running AND (maxTorque > param.maxTorque), PT:= T#100MS, Q=> , ET=> );
	IF TON_MaxTorrque.Q THEN
		state.errMaxTorque:= TRUE;
	END_IF
END_IF

(* ################################################################################################################# *)
state.setImax		:= param.wCTRL_I_max;
state.setFollowErr	:= setWp_diff;	


(* ###################################################################################################################### *)
state.distep		:= distep_FB_MoveVel;
state.start			:= xStart;

IF (Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill) 	THEN state.standstill:= TRUE;	ELSE state.standstill:= FALSE; END_IF
IF (Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) 	THEN state.driveError:= TRUE;	ELSE state.driveError:= FALSE; END_IF	

state.drvRst		:= xMCReset;
state.drvStop		:= xMCStop;

(* ###################################################################################################################### *)
IF (param.target > Axis.lrPosition) THEN
	acc:= param.accDown;
	dcc:= param.dccDown;
	xMoveDown:= TRUE;
ELSE
	acc:= param.accUp;
	dcc:= param.dccUp;
	xMoveDown:= FALSE;
END_IF

(* ###################################################################################################################### *)
timMaxTimeMove:= REAL_TO_TIME (param.maxTimeMove * 1000);

(* ###################################################################################################################### *)
IF enable THEN
	MC_MoveABS_MP (Execute:= , Acceleration:= acc, 	Deceleration:= dcc ,	Axis:= Axis);
	
	MC_MoveVel_MP(
	Axis:= Axis, 
	Execute:= , 
	Velocity:= , 
	Acceleration:= acc, 
	Jerk:= 1, 
	Direction:= PLCO.MC_Direction.PositiveDirection, 
	BufferMode:= , 
	OperationMode:= , 
	InVelocity=> , 
	Busy=> , 
	Active=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorId=> );	
	
	//MC_ReadStatus_MP (Enable:= TRUE,Axis:= Axis,	Error=>  ,ErrorID=> ,	FBErrorOccured=> );

	MC_Stop_MP (Execute:= xMCStop,	Deceleration:= param.dccDown, 	Axis:= Axis , 	Done=> , 	Error=> , 	ErrorID=> );
	TON_Stop_MP(IN:= xMCStop, PT:= T#300MS, Q=> , ET=> );
	IF TON_Stop_MP.Q THEN		xMCStop:= FALSE;	END_IF
	
	MC_Reset_MP (Execute:= xMCReset, 	Axis:= Axis, 	Done=> , 	Error=> , 	ErrorID=> );
	TON_Reset_MP(IN:= xMCReset, PT:= T#100MS, Q=> , ET=> );
	IF TON_Reset_MP.Q THEN		xMCReset:= FALSE;	END_IF
	
	state.actPos:= LREAL_TO_REAL (Axis.lrPosition);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ################################################# *)
CASE distep_FB_MoveVel OF

(* ################################################# *)
0:
IF enable AND safety AND xStart AND (NOT xStop) AND (NOT state.error) AND (NOT xMCReset) THEN
	state.done:= FALSE;
	clrError ();
	xMCReset:= FALSE;
	xMCStop:= FALSE;
	MC_MoveVel_MP.Execute:= FALSE;
	state.running:= TRUE;
	distep_FB_MoveVel:= 10;
ELSIF enable AND safety AND xStart AND xStop THEN
	distep_FB_MoveVel:= 1000;
ELSIF enable AND xStop THEN
	distep_FB_MoveVel:= 1000;	
END_IF


(* ################################################# *)
10:
TON_WaitForMovePos (IN:= FALSE);
MC_MoveVel_MP.Execute:= FALSE;
IF (NOT MC_MoveVel_MP.Error) AND (NOT xMCStop) AND (NOT xMCReset) AND (NOT TON_WaitForMovePos.Q) THEN
	distep_FB_MoveVel:= 20;
END_IF

(* ################################################# *)
20:
IF Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill THEN
	distep_FB_MoveVel:= 100;
ELSE
	IF Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop THEN
		distep_FB_MoveVel:= 50;
	ELSE
		distep_FB_MoveVel:= 30;
	END_IF
END_IF

(* ################################################# *)
30:
xMCStop:= TRUE;
distep_FB_MoveVel:= 40;

(* ################################################# *)
40:
IF (NOT xMCStop) THEN
	distep_FB_MoveVel:= 50;	
END_IF

(* ################################################# *)
50:
IF Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill THEN
	distep_FB_MoveVel:= 100;
ELSE
	xMCReset:= TRUE;
	distep_FB_MoveVel:= 60;
END_IF

(* ################################################# *)
60:
TON_WaitForMovePos (IN:= FALSE , PT:= , Q=> , ET=> );
IF (NOT xMCReset) AND (NOT TON_WaitForMovePos.Q) THEN
	distep_FB_MoveVel:= 70;
END_IF


(* ################################################# *)
70:
TON_WaitForMovePos (IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_WaitForMovePos.Q THEN
	distep_FB_MoveVel:= 80;
END_IF

(* ################################################# *)
80:
IF Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill THEN
	distep_FB_MoveVel:= 100;
ELSE
	distep_FB_MoveVel:= 300;
END_IF

(* ################################################# *)
100:
IF (cycleCounter < 500) THEN
	cycleCounter:= cycleCounter + 1;
END_IF
cntErr:= 0;
distep_FB_MoveVel:= 200;



(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
200:
MC_MoveVel_MP.Velocity:= param.speed;
IF (NOT xStop) AND (NOT xMCReset) THEN
	MC_MoveVel_MP.Execute:= TRUE;
	state.stoped:= FALSE;
	distep_FB_MoveVel:= 220;
ELSE
	distep_FB_MoveVel:= 500;
END_IF

(* ################################################# *)
220:
MC_MoveVel_MP.Execute:= TRUE;
TON_WaitForMovePos (IN:=TRUE  , PT:= timMaxTimeMove , Q=> , ET=> );
IF MC_MoveVel_MP.Error OR MC_MoveVel_MP.CommandAborted THEN
	MC_MoveVel_MP.Execute:= FALSE;
	cntErr:= cntErr + 1;
	IF (cntErr > 5) THEN
		state.errStop:= TRUE;
		distep_FB_MoveVel:= 300;
	ELSE
		xMCReset:= TRUE;
		distep_FB_MoveVel:= 200;	
	END_IF
ELSIF (Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
	MC_MoveVel_MP.Execute:= FALSE;
	cntErr:= cntErr + 1;
	IF (cntErr > 5) THEN
		state.errStop:= TRUE;
		distep_FB_MoveVel:= 300;
	ELSE
		xMCReset:= TRUE;
		distep_FB_MoveVel:= 200;	
	END_IF
ELSIF xStop  THEN
	MC_MoveVel_MP.Execute:= FALSE;
	distep_FB_MoveVel:= 500;
ELSIF (NOT xStart) AND (NOT xStop) THEN
	MC_MoveVel_MP.Execute:= FALSE;
	distep_FB_MoveVel:= 500;
ELSE
	MC_MoveVel_MP.Execute:= FALSE;
	distep_FB_MoveVel:= 200;
END_IF



(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
300:
state.done:= FALSE;
state.errAxis:= TRUE;
//IF iInxArrAxisErr < 10 THEN		iInxArrAxisErr:= iInxArrAxisErr + 1;	ELSE	iInxArrAxisErr:= 1;		END_IF
//arrCapsFeederAxisErr[iInxArrAxisErr]:= 10;
state.stoped:= TRUE;
distep_FB_MoveVel:= 1000;


(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
500:
xMCStop:= TRUE;
distep_FB_MoveVel:= 510;

(* ################################################# *)
510:
IF (NOT xMCStop) THEN
	distep_FB_MoveVel:= 520;	
END_IF

(* ################################################# *)
520:
state.stoped:= TRUE;
state.done:= FALSE;
xStop:= FALSE;
distep_FB_MoveVel:= 530;

(* ################################################# *)
530:
IF Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill THEN
	distep_FB_MoveVel:= 1000;
ELSE
	xMCReset:= TRUE;
	distep_FB_MoveVel:= 540;
END_IF 

(* ################################################# *)
540:
IF (NOT xMCReset) THEN
	distep_FB_MoveVel:= 1000;	
END_IF


(* ################################################################################################### *)
(* ################################################################################################### *)
(* ################################################# *)
600:
IF (NOT xMCStop) THEN
	distep_FB_MoveVel:= 610;	
END_IF

(* ################################################# *)
610:
state.done:= FALSE;
xStop:= FALSE;
distep_FB_MoveVel:= 1000;



(* ################################################# *)
(* ################################################# *)
1000:
xStart:= FALSE;
xStop:= FALSE;
state.running:= FALSE;
distep_FB_MoveVel:= 0;

END_CASE





(* ###################################################################################################################### *)
