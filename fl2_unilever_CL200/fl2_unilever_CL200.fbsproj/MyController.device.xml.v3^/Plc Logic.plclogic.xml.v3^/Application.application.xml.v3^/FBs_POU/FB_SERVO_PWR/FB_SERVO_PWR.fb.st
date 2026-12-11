__METADATA__
{
  "v3Meta": {
    "objectGuid": "b6853c2a-78ba-40a8-9c1d-f6761379cd7d",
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
FUNCTION_BLOCK FB_SERVO_PWR
VAR_INPUT
	enable			: BOOL;
	connectionState	: UINT;
	param			: SERVO_PWR_PARAM;
	ifAxisDevice 	: DAL.IF_DeviceAccess;
END_VAR
VAR_IN_OUT
	//AXIS			: SM3_Basic.AXIS_REF_CAN_SM3;
	//AXIS			: AXIS_REF_SM3;
	//gripper			: FB_ACTUATOR;	
END_VAR
VAR_OUTPUT
	state			: SERVO_PWR_STATE;
END_VAR

VAR
	Axis						: DAL.MOIN.IF_Axis;
	xSuccessAxisAccess			: BOOL;
	ifAxisAccess				: DAL.IF_AxisAccess;
	
	MC_PowerOn					: PLCO.MC_Power;
	MC_SetPosition				: PLCO.MC_SetPosition;
	MC_ResetFB					: PLCO.MC_Reset;
	
	distep_PwrOn				: DINT:= 0;
	
	TON_WaitForComm				: TON;
	TON_Reset_FB				: TON;
	xResetFB					: BOOL;
END_VAR

__IMPLEMENTATION__
(* ###################################################################################################################### *)
xSuccessAxisAccess	:= __QUERYINTERFACE(ifAxisDevice, ifAxisAccess);// access the Axis structure within the DeviceAccess interface ifAxis
IF xSuccessAxisAccess THEN
	Axis			:= ifAxisAccess.Axis;
END_IF

(* ###################################################################################################################### *)
state.error:= state.errorAxis OR state.errorSercos;

(* ###################################################################################################################### *)
IF enable THEN
	MC_PowerOn(Enable := , Axis := Axis, Status =>, Error =>, ErrorId =>);	
	MC_SetPosition(Axis := Axis, Execute := , Position := , Relative := , Done => , Busy => , Error => , ErrorId =>);
	
	MC_ResetFB (Axis:= AXIS, Execute:= xResetFB,	Done=> ,	Busy=> ,	Error=> ,	ErrorID=> );
	TON_Reset_FB (IN:= xResetFB, PT:= T#100MS, Q=> , ET=> );
	IF TON_Reset_FB.Q OR  MC_ResetFB.Done OR MC_ResetFB.Error THEN
		xResetFB:= FALSE;	
	END_IF
ELSE
	MC_PowerOn.Enable:= FALSE;
	MC_PowerOn(Enable := , Axis := Axis, Status =>, Error =>, ErrorId =>);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
state.distep	:= distep_PwrOn;
//state.runing	:= state.runCapping OR state.runBack OR state.runOrientation;
state.error:= FALSE;
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
CASE distep_PwrOn OF 

(* ################################################# *)
0:
TON_WaitForComm(IN:= FALSE, PT:= , Q=> , ET=> );
IF enable AND (NOT state.error) AND (NOT xResetFB) AND ((NOT MC_PowerOn.Status) OR (NOT state.done)) THEN
	state.done:= FALSE;
	state.runing:= TRUE;
	distep_PwrOn:= 10;	
ELSIF enable AND state.done AND (NOT MC_PowerOn.Status) AND (NOT xResetFB) THEN
	state.done:= FALSE;
	state.errorAxis:= TRUE;
ELSIF enable AND state.errorSercos AND (NOT xResetFB) AND ((NOT MC_PowerOn.Status) OR (NOT state.done)) THEN
	state.done:= FALSE;
	state.runing:= TRUE;
	state.errorSercos:= FALSE;
	distep_PwrOn:= 10;	
ELSIF (NOT enable) THEN
	state.done:= FALSE;
	state.runing:= FALSE;
	MC_PowerOn.Enable:= FALSE;
END_IF

(* ################################################# *)
10:
TON_WaitForComm(IN:= FALSE, PT:= , Q=> , ET=> );
MC_PowerOn.Enable:= FALSE;
IF (NOT TON_WaitForComm.Q) THEN
	distep_PwrOn := 20;	
END_IF

(* ###################################################################### *)
20:
TON_WaitForComm(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF connectionState = 0 THEN
	distep_PwrOn := 30;
ELSIF TON_WaitForComm.Q THEN
	state.errorSercos:= TRUE;
	distep_PwrOn := 5000;
END_IF

(* ###################################################################### *)
30:
TON_WaitForComm(IN:= FALSE, PT:= , Q=> , ET=> );
MC_SetPosition.Execute:= FALSE;
distep_PwrOn := 40;

(* ###################################################################### *)
40:
TON_WaitForComm(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
MC_SetPosition(Axis := Axis, Execute := TRUE, Position := Axis.lrPosition, Relative := , Done => , Busy => , Error => , ErrorId =>);
IF MC_SetPosition.Done THEN
	distep_PwrOn := 50;
ELSIF TON_WaitForComm.Q THEN
	state.errorAxis:= TRUE;
	distep_PwrOn := 5000;
END_IF

(* ###################################################################### *)
50:
TON_WaitForComm(IN:= FALSE, PT:= , Q=> , ET=> );
distep_PwrOn := 60;

(* ###################################################################### *)
60:
TON_WaitForComm(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
MC_PowerOn(Enable := TRUE, Axis := Axis, Status =>, Error =>, ErrorId =>);
IF MC_PowerOn.Status THEN
	distep_PwrOn := 70;	
(*ELSIF Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop THEN
	distep_PwrOn := 100;*)
ELSIF TON_WaitForComm.Q THEN
	//state.errorAxis:= TRUE;
	distep_PwrOn := 100;
	//distep_PwrOn := 5000;
END_IF

(* ###################################################################### *)
70:
state.done:= TRUE;
state.runing:= FALSE;
distep_PwrOn := 0;


(* ###################################################################### *)
100:
MC_PowerOn(Enable := FALSE, Axis := Axis, Status =>, Error =>, ErrorId =>);
xResetFB:= TRUE;
distep_PwrOn := 0;


(* ###################################################################### *)
5000:
state.done:= FALSE;
state.runing:= FALSE;
distep_PwrOn := 0;


END_CASE
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
