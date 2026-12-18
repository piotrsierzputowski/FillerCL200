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
(*
	Purpose     : Handles nozzle axis N1 power, reset, stop and motion function blocks and drive current/torque monitoring.
	Called from : MOTIONS_MAIN
*)
VAR

	
	TON_RST_NOZZLE: TON;
	TON_STOP_NOZZLE: TON;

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
IF twin_xSimAxes THEN	// digital twin: simulated drive, the safety sensor follows the N1 position
	machine.state.nozzleSafetyPos:= N1_Axis.Axis.lrPosition <= twin_lrN1SafePos;
END_IF
(* ################################################################## *)
(* ################################################################## *)
(* NOZZLES *)
MC_Power_N1(Enable := , Axis := N1_Axis.Axis, Status =>, Error =>, ErrorId =>);
(* ################################################################## *)
MC_Reset_N1 (Execute:= xReset_N1,	Axis:= N1_Axis.Axis,	Done=> ,	Busy=> ,	Error=> ,	ErrorID=> );
TON_RST_NOZZLE(IN:= xReset_N1, PT:= T#500MS, Q=> , ET=> );
IF TON_RST_NOZZLE.Q OR MC_Reset_N1.Done OR MC_Reset_N1.Error THEN
	xReset_N1:= FALSE;
END_IF

MC_Stop_N1 (Execute:= xStop_N1,	Deceleration:= 100000, 	Axis:= N1_Axis.Axis,	Done=> , 	Error=> , 	ErrorID=> );
TON_STOP_NOZZLE(IN:= xStop_N1, PT:= T#500MS, Q=> , ET=> );
IF TON_STOP_NOZZLE.Q OR MC_Stop_N1.Done OR MC_Stop_N1.Error THEN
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


twin_fbHomeN1(Execute:= twin_xHomeN1 AND twin_xSimAxes, Axis:= N1_Axis.Axis, lrStartPos:= twin_lrHomeStartN1, lrHomePos:= 0, lrVelocity:= twin_lrHomeVelN1);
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
g_W_Act_Pos_NOZZLE:= LREAL_TO_WORD (rActPosNozzle);

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)

