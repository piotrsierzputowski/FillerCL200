__METADATA__
{
  "v3Meta": {
    "objectGuid": "55148c7b-9a21-477b-9f5c-0e1c54d615b2",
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
PROGRAM MOTIONS_SET_ZERO_ROTATOR
(*
	Purpose     : Sets encoder zero position of rotator axes 1-4 on HMI request via Sercos.
	Called from : MOTIONS_MAIN
*)
VAR
	xRunSetEncZeroR1		: BOOL;
	xRunSetEncZeroR2		: BOOL;	
	xRunSetEncZeroR3		: BOOL;
	xRunSetEncZeroR4		: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
xMBRun_SetZeroRotators	:= wMBRun_RotatorZero.0;
xMBStop_SetZeroRotators	:= wMBStop_RotatorZero.0;

xMBSt_RotatorsSetingZero:= rotatorMachine.xSetZeroRotator1 OR rotatorMachine.xSetZeroRotator2 OR 
							rotatorMachine.xSetZeroRotator3 OR rotatorMachine.xSetZeroRotator4;

(* ############################################################################################################################### *)
IF xMBRun_SetZeroRotators THEN
	rotatorMachine.xSetZeroRotator1:= TRUE;
	rotatorMachine.xSetZeroRotator2:= TRUE;
	rotatorMachine.xSetZeroRotator3:= TRUE;
	rotatorMachine.xSetZeroRotator4:= TRUE;
	
	xMBRun_SetZeroRotators:= FALSE;
	wMBRun_RotatorZero.0 := FALSE;
END_IF

IF xMBStop_SetZeroRotators THEN
	rotatorMachine.xSetZeroRotator1:= FALSE;
	rotatorMachine.xSetZeroRotator2:= FALSE;
	rotatorMachine.xSetZeroRotator3:= FALSE;
	rotatorMachine.xSetZeroRotator4:= FALSE;
	
	xMBStop_SetZeroRotators:= FALSE;
	wMBStop_RotatorZero.0 := FALSE;
END_IF


(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
rotatorMachine.setZeroRotator1(
	ifAxis:= Rotator1_Axis, 
	i_xExecute:= rotatorMachine.xSetZeroRotator1, 
	i_rPosition:= 0.0, 
	ifSercosMaster:= SercosMaster, 
	q_xDone=> , 
	q_xBusy=> , 
	q_tiTimeToReset=> , 
	q_xError=> , 
	q_sResultText=> , 
	q_xSercosCommOK=> , 
	q_lrActPosition=> );
	
IF rotatorMachine.xSetZeroRotator1 AND rotatorMachine.setZeroRotator1.q_xDone THEN
	rotatorMachine.xSetZeroRotator1:= FALSE;	
END_IF

(* ############################################################################################################################### *)
rotatorMachine.setZeroRotator2(
	ifAxis:= Rotator2_Axis, 
	i_xExecute:= rotatorMachine.xSetZeroRotator2, 
	i_rPosition:= 0.0, 
	ifSercosMaster:= SercosMaster, 
	q_xDone=> , 
	q_xBusy=> , 
	q_tiTimeToReset=> , 
	q_xError=> , 
	q_sResultText=> , 
	q_xSercosCommOK=> , 
	q_lrActPosition=> );
	
IF rotatorMachine.xSetZeroRotator2 AND rotatorMachine.setZeroRotator2.q_xDone THEN
	rotatorMachine.xSetZeroRotator2:= FALSE;	
END_IF

(* ############################################################################################################################### *)
rotatorMachine.setZeroRotator3(
	ifAxis:= Rotator3_Axis, 
	i_xExecute:= rotatorMachine.xSetZeroRotator3, 
	i_rPosition:= 0.0, 
	ifSercosMaster:= SercosMaster, 
	q_xDone=> , 
	q_xBusy=> , 
	q_tiTimeToReset=> , 
	q_xError=> , 
	q_sResultText=> , 
	q_xSercosCommOK=> , 
	q_lrActPosition=> );
	
IF rotatorMachine.xSetZeroRotator3 AND rotatorMachine.setZeroRotator3.q_xDone THEN
	rotatorMachine.xSetZeroRotator3:= FALSE;	
END_IF

(* ############################################################################################################################### *)
rotatorMachine.setZeroRotator4(
	ifAxis:= Rotator4_Axis, 
	i_xExecute:= rotatorMachine.xSetZeroRotator4, 
	i_rPosition:= 0.0, 
	ifSercosMaster:= SercosMaster, 
	q_xDone=> , 
	q_xBusy=> , 
	q_tiTimeToReset=> , 
	q_xError=> , 
	q_sResultText=> , 
	q_xSercosCommOK=> , 
	q_lrActPosition=> );
	
IF rotatorMachine.xSetZeroRotator4 AND rotatorMachine.setZeroRotator4.q_xDone THEN
	rotatorMachine.xSetZeroRotator4:= FALSE;	
END_IF


(* ############################################################################################################################### *)
