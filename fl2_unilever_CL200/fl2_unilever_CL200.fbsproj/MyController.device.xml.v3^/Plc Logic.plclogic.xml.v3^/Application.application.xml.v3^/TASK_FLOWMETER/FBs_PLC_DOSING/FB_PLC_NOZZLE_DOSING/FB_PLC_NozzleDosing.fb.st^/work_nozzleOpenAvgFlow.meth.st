__METADATA__
{
  "v3Meta": {
    "objectGuid": "9b7967bc-c8c6-45a7-ba5e-54a176881e32",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD work_nozzleOpenAvgFlow : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
TON_NozzleOpenTimeMesurment(IN:= xStartRunAvgFlow, PT:= T#60S, Q=> , ET=> );
IF nozzleValve THEN
	TON_NozzleOpen(IN:=TRUE,PT:=T#30S);
	state.rOpenNozzleTime:=TIME_TO_REAL(TON_NozzleOpen.ET)/1000;
ELSE
	IF TIME_TO_REAL(TON_NozzleOpen.ET) > 0 THEN
		//state.rOpenNozzleTime:=TIME_TO_REAL(TON_NozzleOpen.ET)/1000;
		TON_NozzleOpen(IN:=FALSE);
	END_IF
END_IF

(* ################################################################################################################# *)
(* ################################################################################################################# *)
CASE distep_AvgFlow OF
	
(*#############################################*)
0:
IF xStartRunAvgFlow THEN
	distep_AvgFlow:= 10;	
END_IF

(*#############################################*)
10:
IF (NOT xStartRunAvgFlow) OR TON_NozzleOpenTimeMesurment.Q THEN
	xStartRunAvgFlow:= FALSE;
	distep_AvgFlow:= 20;	
END_IF

(*#############################################*)
20:
state.rNozzleOpenEndValue:= DWORD_TO_REAL (HSCSimFlow.CurrentValue);
timNozzleOpened:= TON_NozzleOpenTimeMesurment.ET;
distep_AvgFlow:= 30;

(*#############################################*)
30:
distep_AvgFlow:= 0;


END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)
