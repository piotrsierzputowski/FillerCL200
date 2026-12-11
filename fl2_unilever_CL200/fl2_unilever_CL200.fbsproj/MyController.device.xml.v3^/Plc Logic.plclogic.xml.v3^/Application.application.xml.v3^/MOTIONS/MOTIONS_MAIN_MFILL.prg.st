__METADATA__
{
  "v3Meta": {
    "objectGuid": "42024260-cbad-4f0f-ba21-b2e5606e67dc",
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
PROGRAM MOTIONS_MAIN_MFILL
VAR
	MC_Wyl_Err: BOOL;
	MC_Wyl_ErrID: WORD;
	MC_Wyl_FBErrOcured: BOOL;
	MC_RS_WYL_FBErr: BOOL;
	MC_RS_WYL_FBErrID: WORD;

	g_LREAL_TEMP_WYL: LREAL;
	g_INT_Poz_Temp_WYL: INT;
	
	TON_RST_WYL: TON;
	TON_STOP_WYL: TON;

END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ################################################################## *)
(* ################################################################## *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
rNozzleP1Safety:= -100;

IF iuDRV_Y_DigInput.0 THEN
	machine.state.nozzleSafetyPos:= TRUE;	
ELSE
	machine.state.nozzleSafetyPos:= FALSE;	
END_IF

(* ################################################################## *)
(* ################################################################## *)
(* WYLEWKI *)
MC_Power_N1(Enable := , Axis := N1_Axis.Axis, Status =>, Error =>, ErrorId =>);
(* ################################################################## *)
MC_Reset_N1 (Execute:= xReset_N1,	Axis:= N1_Axis.Axis,	Done=> ,	Busy=> ,	Error=> ,	ErrorID=> );
TON_RST_WYL(IN:= xReset_N1, PT:= T#500MS, Q=> , ET=> );
IF TON_RST_WYL.Q OR MC_Reset_N1.Done OR MC_Reset_N1.Error THEN
	xReset_N1:= FALSE;
END_IF

MC_Stop_N1 (Execute:= xStop_N1,	Deceleration:= 100000, 	Axis:= N1_Axis.Axis,	Done=> , 	Error=> , 	ErrorID=> );
TON_STOP_WYL(IN:= xStop_N1, PT:= T#500MS, Q=> , ET=> );
IF TON_STOP_WYL.Q OR MC_Stop_N1.Done OR MC_Stop_N1.Error THEN
	xStop_N1:= FALSE;
END_IF



(* ############################################################################################################################### *)
iuDRV_Y_MaxCurrent		:= 1800;
iuDRV_Y_FollowingErr	:= 2000;

iN1_Torque			:= iDRV_Y_Torque;
iN1_Current			:= iDRV_Y_ActCurrent;
iN1_FollowingErr	:= UDINT_TO_DINT (iuDRV_Y_FollowingErr);

(* ############################################################################################################################### *)




MC_MoveABS_N1(Execute:= ,Position:= ,Velocity:= ,Acceleration:= 20000,Deceleration:= 20000,Direction:= ,	Axis:= N1_Axis.Axis,	
				Done=> ,	Busy=> ,	CommandAborted=> ,	Error=> ,	ErrorID=> );

MC_Home_N1(
	Axis:= N1_Axis.Axis, 
	Execute:= , 
	Position:= 0, 
	Done=> , 
	Busy=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorID=> );


MC_SetPos_N1(
	Axis:= N1_Axis.Axis, 
	Execute:= , 
	Position:= 0, 
	Relative:= , 
	Done=> , 
	Busy=> , 
	Error=> , 
	ErrorId=> );	
	
MC_MoveRel_N1(
	Axis:= N1_Axis.Axis, 
	Execute:= , 
	Distance:= , 
	Velocity:= , 
	Acceleration:= 10000, 
	Deceleration:= 10000, 
	Jerk:= , 
	Done=> , 
	Busy=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorID=> );	

rActPosNozzle:= N1_Axis.Axis.lrPosition;
g_W_Act_Pos_WYL:= LREAL_TO_WORD (rActPosNozzle);

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)

