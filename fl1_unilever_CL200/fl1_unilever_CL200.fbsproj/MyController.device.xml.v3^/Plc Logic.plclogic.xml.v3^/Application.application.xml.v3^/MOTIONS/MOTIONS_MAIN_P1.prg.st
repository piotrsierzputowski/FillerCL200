__METADATA__
{
  "v3Meta": {
    "objectGuid": "73a1885d-3a7a-492e-b47d-09972dc7678e",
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
PROGRAM MOTIONS_MAIN_P1
(*
	Purpose     : Controls centring device axis P1 (reset, stop, move, home, set position) and flags nozzle cleaning/filling positions.
	Called from : MOTIONS_MAIN
*)
VAR
	TON_RST_P1		: TON;
	TON_STOP_P1		: TON;
	
	rPosWait		: REAL;
	rPosFilling		: REAL;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
rPosWait:=  WORD_TO_REAL (wMB_ServoPush_PosWait);
rPosFilling:= WORD_TO_REAL (wMB_ServoPush_PosFilling);

IF (ABS (machine.MovePos_P1.state.actPos - rPosWait) < 15) THEN
	machine.state.nozzleH_CleaningPos:= TRUE;	
ELSE
	machine.state.nozzleH_CleaningPos:= FALSE;	
END_IF
IF (ABS (machine.MovePos_P1.state.actPos - rPosFilling) < 15) THEN
	machine.state.nozzleH_FillingPos:= TRUE;	
ELSE
	machine.state.nozzleH_FillingPos:= FALSE;	
END_IF


(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* Centring device drive  *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)

MC_Reset_P1(Execute:= xReset_P1,	Axis:= P1_Axis.Axis,	Done=> ,	Busy=> ,	Error=> ,	ErrorID=> );
TON_RST_P1(IN:= xReset_P1, PT:= T#500MS, Q=> , ET=> );
IF TON_RST_P1.Q THEN
	xReset_P1:= FALSE;
END_IF

MC_STOP_P1 (Execute:= xStop_P1,	Deceleration:= 100000, 	Axis:= P1_Axis.Axis,	Done=> , 	Error=> , 	ErrorID=> );
TON_STOP_P1(IN:= xStop_P1, PT:= T#500MS, Q=> , ET=> );
IF TON_STOP_P1.Q THEN
	xStop_P1:= FALSE;
END_IF

(* ############################################################################################################################### *)
iuDRV_P_MaxCurrent		:= 500;
iuDRV_P_FollowingErr	:= 500;

iPush_Torque		:= iuDRV_P_Torque;
iPush_Current		:= iuDRV_P_ActCurrent;
iPush_FollowingErr	:= iuDRV_P_ActFollowingErr;

(* ############################################################################################################################### *)
MC_MoveABS_P1(Execute:= ,Position:= ,Velocity:= ,Acceleration:= 10000,Deceleration:= 10000,Direction:= ,	Axis:= P1_Axis.Axis,	
				Done=> ,	Busy=> ,	CommandAborted=> ,	Error=> ,	ErrorID=> );


MC_Home_P1(
	Axis:= P1_Axis.Axis, 
	Execute:= , 
	Position:= 0, 
	Done=> , 
	Busy=> , 
	CommandAborted=> , 
	Error=> , 
	ErrorID=> );


twin_fbHomeP1(Execute:= twin_xHomeP1 AND twin_xSimAxes, Axis:= P1_Axis.Axis, lrStartPos:= twin_lrHomeStartP1, lrHomePos:= 0, lrVelocity:= twin_lrHomeVelP1);
MC_SetPos_P1(
	Axis:= P1_Axis.Axis, 
	Execute:= , 
	Position:= 0, 
	Relative:= , 
	Done=> , 
	Busy=> , 
	Error=> , 
	ErrorId=> );	
	
MC_MoveRel_P1(
	Axis:= P1_Axis.Axis, 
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

wActual_Pos_P1:= LREAL_TO_WORD (P1_Axis.Axis.lrPosition);
wAct_Pos_Push:=  LREAL_TO_WORD (P1_Axis.Axis.lrPosition);


(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ################################################################## *)


(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
