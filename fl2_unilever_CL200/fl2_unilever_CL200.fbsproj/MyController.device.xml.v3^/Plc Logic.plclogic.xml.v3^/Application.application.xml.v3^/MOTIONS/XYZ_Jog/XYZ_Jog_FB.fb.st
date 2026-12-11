__METADATA__
{
  "v3Meta": {
    "objectGuid": "9d884d81-606e-44cd-9d09-0eca0a82d403",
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
FUNCTION_BLOCK XYZ_Jog_FB
VAR_IN_OUT
	//Axis: AXIS_REF_SM3;
END_VAR
VAR_INPUT
	b_Cw			: BOOL;
	b_Ccw			: BOOL;
	b_Pulse_Cw		: BOOL;
	b_Pulse_Ccw		: BOOL;
	lr_Vel			: LREAL;
	lr_Acc			: LREAL;
	lr_Dcc			: LREAL;
	en_limit		: BOOL;
	autorisation	: BOOL;
	ifAxisDevice 	: DAL.IF_DeviceAccess;
END_VAR
VAR_OUTPUT
	runing			: BOOL;
END_VAR
VAR
	MC_MoveVelocity_1	: PLCO.MC_MoveVelocity;
	MC_MoveRelative_1	: PLCO.MC_MoveRelative;
	
	MC_Stop_1			: PLCO.MC_Stop;
	MC_Halt_1			: PLCO.MC_Halt;
	MC_Reset_1			: PLCO.MC_Reset;
	TON_RST_PCHG		: TON;
	xReset_PCHG			: BOOL;
	
	n_Nr_case			: INT;
	n_dir				: INT;
	b_Stop_Done			: BOOL;
	b_Tylko_raz			: BOOL;
	TON_Cw_Short		: TON;
	TON_Ccw_Short		: TON;
	TON_Cw_Long			: TON;
	TON_Ccw_Long		: TON;
	g_b_Cw_Short		: BOOL;
	g_b_Ccw_Short		: BOOL;
	g_b_Cw_Long			: BOOL;
	g_b_Ccw_Long		: BOOL;
	
	Axis				: DAL.MOIN.IF_Axis;
	xSuccessAxisAccess	: BOOL;
	ifAxisAccess		: DAL.IF_AxisAccess;
	
	jogDir				: MOIN.ET_Direction;
	
END_VAR


__IMPLEMENTATION__
(* ###################################################################################################################### *)
xSuccessAxisAccess	:= __QUERYINTERFACE(ifAxisDevice, ifAxisAccess);// access the Axis structure within the DeviceAccess interface ifAxis
IF xSuccessAxisAccess THEN
	Axis			:= ifAxisAccess.Axis;
END_IF

MC_MoveRelative_1(Execute:= , Axis:= Axis,	Acceleration:= ,	Deceleration:= );
MC_Stop_1(Axis:= Axis,	Execute:= ,	Deceleration:= 50000);
MC_Halt_1(Axis:= Axis,	Execute:= ,	Deceleration:= 50000);

MC_Reset_1(Execute:= xReset_PCHG,	Axis:= Axis,	Done=> ,	Busy=> ,	Error=> ,	ErrorID=> );
TON_RST_PCHG(IN:= xReset_PCHG, PT:= T#500MS, Q=> , ET=> );
IF TON_RST_PCHG.Q THEN
	xReset_PCHG:= FALSE;
END_IF
 
runing:= MC_MoveVelocity_1.Execute;

//MC_MoveRelative_1(Execute:= ,Distance:= ,Velocity:= ,	Acceleration:= , 	Deceleration:= ,	Axis:= Axis, 	Done=> ,	Busy=> ,	CommandAborted=> ,	Error=> ,	ErrorID=> );
(* ################################################################################################ *)
IF (n_dir < 0) THEN
	jogDir:=  MOIN.ET_Direction.PositiveDirection;	
ELSE
	jogDir:=  MOIN.ET_Direction.NegativeDirection;
END_IF


(* ################################################################################################ *)
IF (b_Cw OR b_Ccw) AND (NOT b_Tylko_raz) THEN
	b_Tylko_raz := TRUE; 
	MC_Stop_1(Execute:= FALSE, Axis:= Axis, );
	g_b_Cw_Short:= FALSE;
	g_b_Ccw_Short:= FALSE;
	g_b_Cw_Long:= FALSE;
	g_b_Ccw_Long:= FALSE;
	xReset_PCHG:= TRUE;
	n_Nr_case := 10;
END_IF

IF (NOT b_Cw) AND (NOT b_Ccw) THEN
	b_Tylko_raz := FALSE; 
	g_b_Cw_Short:= FALSE;
	g_b_Ccw_Short:= FALSE;
	g_b_Cw_Long:= FALSE;
	g_b_Ccw_Long:= FALSE;
END_IF

(* ################################################################################################ *)
TON_Cw_Short(IN:= b_Cw, PT:= T#500MS , Q=> , ET=> );
IF TON_Cw_Short.Q THEN	g_b_Cw_Short:= TRUE; END_IF

TON_Ccw_Short(IN:= b_Ccw, PT:= T#500MS , Q=> , ET=> );
IF TON_Ccw_Short.Q THEN	g_b_Ccw_Short:= TRUE; END_IF

TON_Cw_Long (IN:= b_Cw, PT:= T#1500MS , Q=> , ET=> );
IF TON_Cw_Long.Q THEN	g_b_Cw_Long:= TRUE; END_IF

TON_Ccw_Long(IN:= b_Ccw, PT:= T#1500MS , Q=> , ET=> );
IF TON_Ccw_Long.Q THEN	g_b_Ccw_Long:= TRUE; END_IF


(* ################################################################################################ *)
(* ################################################################################################ *)
CASE n_Nr_case OF

(*###############################################*)	
10:	
IF b_Cw THEN n_dir := 1; END_IF
IF b_Ccw THEN n_dir := -1; END_IF
n_Nr_case:= 20;


(*###############################################*)	
20:	
MC_MoveRelative_1(
	Axis:= Axis, 
	Execute:= (b_Cw OR b_Ccw) AND autorisation, 
	Distance:= -1 * n_dir, 
	Velocity:= lr_Vel, 
	Acceleration:= lr_Acc, 
	Deceleration:= lr_Dcc, 
	Jerk:= lr_Acc *2, 
	BufferMode:= , 
	Done=> , 
	Busy=> , 
	Active=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorId=> );

n_Nr_case:= 30;	
	
(*###############################################*)	
30:	
IF MC_MoveRelative_1.Done OR MC_MoveRelative_1.Error OR MC_MoveRelative_1.CommandAborted THEN
	MC_MoveRelative_1.Execute:= FALSE;
	n_Nr_case:= 40;
ELSIF (NOT b_Cw) AND (NOT b_Ccw) THEN
	n_Nr_case:= 500;
ELSIF (Axis.lrPosition < -5) AND en_limit THEN
	n_Nr_case:= 500;
END_IF

(*###############################################*)	
40:	
IF (NOT b_Cw) AND (NOT b_Ccw) THEN
	n_Nr_case:= 500;
ELSIF (Axis.lrPosition <= 0) AND en_limit THEN
	n_Nr_case:= 500;	
ELSIF g_b_Cw_Short OR g_b_Ccw_Short THEN
	n_Nr_case:= 100;
ELSIF  g_b_Cw_Long OR g_b_Ccw_Long THEN
	n_Nr_case:= 200;
END_IF

(*###############################################*)	
100:	
(*MC_MoveRelative_1(
	Axis:= Axis, 
	Execute:= b_Cw OR b_Ccw, 
	Distance:= -1 * n_dir, 
	Velocity:= lr_Vel*10, 
	Acceleration:= lr_Acc, 
	Deceleration:= lr_Dcc, 
	Jerk:= 0, 
	BufferMode:= , 
	Done=> , 
	Busy=> , 
	Active=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorId=> );	*)
	

	
MC_MoveVelocity_1(
	Axis:= Axis, 
	Execute:= (b_Cw OR b_Ccw) AND autorisation, 
	Velocity:= lr_Vel*5, 
	Acceleration:= lr_Acc, 
	Jerk:= lr_Acc *2, 
	Direction:= jogDir, 
	BufferMode:= , 
	OperationMode:= , 
	InVelocity=> , 
	Busy=> , 
	Active=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorId=> );
	
	
IF (NOT b_Cw) AND (NOT b_Ccw) THEN	
	n_Nr_case := 500;
ELSIF g_b_Cw_Long OR g_b_Ccw_Long THEN
	n_Nr_case := 110;
ELSIF (Axis.lrPosition < 0) AND en_limit THEN
	n_Nr_case := 500;
END_IF

(*###############################################*)	
110:
MC_MoveRelative_1.Execute:= FALSE;
MC_MoveVelocity_1(	Execute:= FALSE,	Axis:= Axis );
IF (NOT MC_MoveVelocity_1.Execute) THEN
	n_Nr_case := 200;	
END_IF

(*###############################################*)	
200:	
(*MC_MoveRelative_1(
	Axis:= Axis, 
	Execute:= b_Cw OR b_Ccw, 
	Distance:= -1 * n_dir, 
	Velocity:= lr_Vel*30, 
	Acceleration:= lr_Acc*10, 
	Deceleration:= lr_Dcc*10, 
	Jerk:= 0, 
	BufferMode:= , 
	Done=> , 
	Busy=> , 
	Active=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorId=> );*)	

MC_MoveVelocity_1(
	Axis:= Axis, 
	Execute:= (b_Cw OR b_Ccw) AND autorisation, 
	Velocity:= lr_Vel*10, 
	Acceleration:= lr_Acc, 
	Jerk:= lr_Acc *2, 
	Direction:= jogDir, 
	BufferMode:= , 
	OperationMode:= , 
	InVelocity=> , 
	Busy=> , 
	Active=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorId=> );
	
IF (NOT b_Cw) AND (NOT b_Ccw) THEN	
	n_Nr_case := 500;
ELSIF MC_MoveRelative_1.Done AND (b_Cw OR b_Ccw)THEN
	MC_MoveRelative_1.Execute:= FALSE;
	n_Nr_case := 110;
ELSIF (Axis.lrPosition < 0) AND en_limit THEN
	n_Nr_case:= 500;
END_IF


(*###############################################*)
500:
MC_MoveRelative_1.Execute:= FALSE;
MC_MoveVelocity_1(	Execute:= FALSE,	Axis:= Axis );
n_Nr_case := 510;
	
(*###############################################*)
510:
MC_Halt_1.Execute:= TRUE;
IF MC_Halt_1.Done OR MC_Halt_1.Error THEN
	n_Nr_case := 520;	
END_IF
(*
MC_Stop_1(
	Execute:= TRUE, 
	Deceleration:= lr_Dcc, 
	Axis:= Axis, 
	Done=> b_Stop_Done, 
	Busy=> , 
	Error=> , 
	ErrorID=> );
IF b_Stop_Done THEN	n_Nr_case := 520;	END_IF
*)

(*###############################################*)
520:	
MC_Stop_1(	Execute:= FALSE,	Axis:= Axis );
MC_Halt_1.Execute:= FALSE;
b_Stop_Done := FALSE;
n_Nr_case := 530;
	
530:	
;	

END_CASE

