__METADATA__
{
  "v3Meta": {
    "objectGuid": "9bc2ea6b-fef3-486d-891d-25d81f2e3ccc",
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
FUNCTION_BLOCK FB_ROTATOR_MODULE
VAR_INPUT
	enable				: BOOL;
	actTorque			: INT;
	actCurrent			: INT;
	initState			: BOOL;
	activeState			: BOOL;
	vacumLevel			: WORD;
	releasingMode		: BOOL;
	param				: ROTATOR_MODULE_PARAM;
	ifAxisDevice 		: DAL.IF_DeviceAccess;
END_VAR
VAR_IN_OUT
	//AXIS			: AXIS_REF_SM3;
END_VAR
VAR_OUTPUT
	state				: ROTATOR_MODULE_STATE;
END_VAR
VAR
	Axis						: DAL.MOIN.IF_Axis;
	xSuccessAxisAccess			: BOOL;
	ifAxisAccess				: DAL.IF_AxisAccess;
	
	xStartRotate				: BOOL;
	xStopRotate					: BOOL;
	xMoveHome					: BOOL;
	
	distep_FB_RotatorModule		: DINT:= 0;
		
	MC_MoveAbsFB				: PLCO.MC_MoveAbsolute;
	MC_MoveRelFB				: PLCO.MC_MoveRelative;

	MC_ResetFB					: PLCO.MC_Reset;
	MC_StopFB					: PLCO.MC_Stop;
	MC_HaltFB					: PLCO.MC_Halt;
	
	xStopFB						: BOOL;
	TON_Stop_FB					: TON;
	xHaltFB						: BOOL;
	TON_Halt_FB					: TON;
	xResetFB					: BOOL;
	TON_Reset_FB				: TON;
	
	TON_MoveTimeout				: TON;
	wMaxCntErr					: WORD;
	timMaxMove					: TIME;
	TON_WaitVacuum				: TON;

	distep_FB_Wr_Ctr_Imax		: DINT:= 0;
	dwActCTRL_I_max				: DWORD;
	dwNewCTRL_I_max				: DWORD;
	TON_Wait_Wr_Ctr_Imax		: TON;
	
	ax1							: INT;
	ax2							: INT;	
	
	maxTorque					: INT;
	TON_MaxTorrque				: TON;
	
	xPwrOnEdge					: BOOL:= TRUE;
	xSendParam					: BOOL;
	R_TRIG_Init					: R_TRIG;
	
	distepCheckOffset			: DINT:= 0;
	actOffset					: REAL;
	oldOffset					: REAL;
	
	rSetJerk					: REAL:= 1;
	
	iErrStopConv				: INT;
	
	ifTriggerCap1Access			: DAL.IF_Trigger1Access;	
	ifTriggerCap1				: DAL.IF_Trigger1Access;
	ifTriggerCap2Access			: DAL.IF_Trigger2Access;	
	ifTriggerCap2				: DAL.IF_Trigger2Access;
	ifTriggerCap3Access			: DAL.IF_Trigger3Access;	
	ifTriggerCap3				: DAL.IF_Trigger3Access;
	xSuccessCap1				: BOOL;
	xSuccessCap2				: BOOL;
	xSuccessCap3				: BOOL;
	q_xConfCAP_Done				: BOOL;
	q_xConfCAP_Error			: BOOL;
	xSuccesPosRec				: BOOL;
	xDirectionSwitch			: BOOL;
	
	stMC_TriggerRef				: PLCO.MC_Trigger_Ref;
	
	intCycleCnt					: INT;
	iCntRst						: INT;
	wErrAxis					: WORD;
	TON_WaitForNextRst			: TON;
	
	timDelayRotate				: TIME;
	TON_DelayRotate				: TON;
	
	TON_CheckRotate				: TON;
	
END_VAR
__IMPLEMENTATION__
axisHandle ();
(* ################################################################################################################# *)
(* ################################################################################################################# *)
timMaxMove:= REAL_TO_TIME (param.maxMoveTime * 1000);
timDelayRotate:=  REAL_TO_TIME (param.delayRotate * 1000);


state.error:= state.errAxis OR state.errTimeOut OR state.errMaxTorque OR state.errVacumSensor;

state.actImax:= INT_TO_DWORD (actCurrent);
state.distep_FB_RotatorModule:= distep_FB_RotatorModule;



(* ################################################################################################################# *)
IF enable THEN
	MC_MoveAbsFB (Axis:=  Axis);
	
	rSetJerk:= 10000;
	
	MC_MoveAbsFB(
	Axis:= Axis, 
	Execute:= , 
	Position:= , 
	Velocity:= , 
	Acceleration:= , 
	Deceleration:= , 
	Jerk:= ,  
	Direction:= , 
	BufferMode:= , 
	Done=> , 
	Busy=> , 
	Active=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorId=> );
	
	MC_StopFB (Execute:= , Deceleration:= param.dcc, 	Axis:= Axis,	Done=> , 	Error=> , 	ErrorID=> );
	TON_Stop_FB (IN:= xStopFB, PT:= T#50MS, Q=> , ET=> );
	IF TON_Stop_FB.Q OR MC_StopFB.Done THEN		xStopFB:= FALSE;	END_IF

	MC_HaltFB(	Execute:= xHaltFB,	Deceleration:= param.dcc * 2,	Axis:= Axis, 	Done=> ,	Busy=> ,	CommandAborted=> ,	Error=> ,	ErrorID=> );
	TON_Halt_FB (IN:= xHaltFB, PT:= T#50MS, Q=> , ET=> );
	IF TON_Halt_FB.Q OR MC_HaltFB.Done THEN		xHaltFB:= FALSE;	END_IF
	
	MC_ResetFB (Axis:= Axis, Execute:= xResetFB,	Done=> ,	Busy=> ,	Error=> ,	ErrorID=> );
	TON_Reset_FB (IN:= xResetFB, PT:= T#200MS, Q=> , ET=> );
	IF TON_Reset_FB.Q OR  MC_ResetFB.Done OR MC_ResetFB.Error THEN		xResetFB:= FALSE;	END_IF
	
END_IF

	state.actPos:= LREAL_TO_REAL (Axis.lrPosition);
	state.actVel:= LREAL_TO_REAL (Axis.lrVelocity);

(* ###################################################################################################################### *)
moving ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
