__METADATA__
{
  "v3Meta": {
    "objectGuid": "66091dcd-c193-4f8b-83bc-edc8d94f1c37",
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
METHOD work_performance_5m : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################################# *)
timPerf5min		:= REAL_TO_TIME (timePerf5min * 1000);

(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_CheckPerf5min OF

(* ################################################# *)
0:
iCountArrInx5min:= 1;
TON_CheckPerf5min (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckPerf5min.Q) THEN
	iCountPerf5min:= 0;
	distep_CheckPerf5min:= 10;	
END_IF
 
(* ################################################# *)
10:
TON_CheckArrPerf5min (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckArrPerf5min.Q) THEN
	distep_CheckPerf5min:= 20;		
END_IF

(* ################################################# *)
20:
TON_CheckArrPerf5min (IN:= TRUE, PT:= timIntervalCount, Q=> , ET=> );
IF TON_CheckArrPerf5min.Q THEN
	iCounterAll5min:= 0;
	distep_CheckPerf5min:= 30;	
END_IF

(* ################################################# *)
30:
FOR inx5min:= 1 TO 10 DO
	iCounterAll5min:= iCounterAll5min + iCountArr5min[inx5min];
END_FOR
outPerf5min:= iCounterAll5min / (timePerf5min/60);
state.performance5min:= outPerf5min;
distep_CheckPerf5min:= 40;	

(* ################################################# *)
40:
IF (iCountArrInx5min < 10) THEN
	iCountArrInx5min:= iCountArrInx5min + 1;	
ELSE
	iCountArrInx5min:= 1;
END_IF
iCountArr5min[iCountArrInx5min]:= 0;
distep_CheckPerf5min:= 50;

(* ################################################# *)
50:
distep_CheckPerf5min:= 10;



END_CASE



(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
