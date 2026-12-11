__METADATA__
{
  "v3Meta": {
    "objectGuid": "f7544670-93f8-4052-8b91-a2ffbb46cfde",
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
METHOD work_performance_3m : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################################# *)
timPerf3min		:= REAL_TO_TIME (timePerf3min * 1000);

(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_CheckPerf3min OF

(* ################################################# *)
0:
iCountArrInx3min:= 1;
TON_CheckPerf3min (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckPerf3min.Q) THEN
	iCountPerf3min:= 0;
	distep_CheckPerf3min:= 10;	
END_IF
 
(* ################################################# *)
10:
TON_CheckArrPerf3min (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckArrPerf3min.Q) THEN
	distep_CheckPerf3min:= 20;		
END_IF

(* ################################################# *)
20:
TON_CheckArrPerf3min (IN:= TRUE, PT:= timIntervalCount, Q=> , ET=> );
IF TON_CheckArrPerf3min.Q THEN
	iCounterAll3min:= 0;
	distep_CheckPerf3min:= 30;	
END_IF

(* ################################################# *)
30:
FOR inx3min:= 1 TO 6 DO
	iCounterAll3min:= iCounterAll3min + iCountArr3min[inx3min];
END_FOR
outPerf3min:= iCounterAll3min / (timePerf3min/60);
state.performance3min:= outPerf3min;
distep_CheckPerf3min:= 40;	

(* ################################################# *)
40:
IF (iCountArrInx3min < 6) THEN
	iCountArrInx3min:= iCountArrInx3min + 1;	
ELSE
	iCountArrInx3min:= 1;
END_IF
iCountArr3min[iCountArrInx3min]:= 0;
distep_CheckPerf3min:= 50;

(* ################################################# *)
50:
distep_CheckPerf3min:= 10;



END_CASE



(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
