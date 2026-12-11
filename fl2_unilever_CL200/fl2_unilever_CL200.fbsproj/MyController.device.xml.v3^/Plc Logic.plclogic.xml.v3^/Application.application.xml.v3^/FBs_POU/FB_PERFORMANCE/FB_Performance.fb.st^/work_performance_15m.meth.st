__METADATA__
{
  "v3Meta": {
    "objectGuid": "0fc90671-b000-47fc-9a9d-c8c298f11188",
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
METHOD work_performance_15m : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################################# *)
timPerf15min		:= REAL_TO_TIME (timePerf15min * 1000);

(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_CheckPerf15min OF

(* ################################################# *)
0:
iCountArrInx15min:= 1;
TON_CheckPerf15min (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckPerf15min.Q) THEN
	iCountPerf15min:= 0;
	distep_CheckPerf15min:= 10;	
END_IF
 
(* ################################################# *)
10:
TON_CheckArrPerf15min (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckArrPerf15min.Q) THEN
	distep_CheckPerf15min:= 20;		
END_IF

(* ################################################# *)
20:
TON_CheckArrPerf15min (IN:= TRUE, PT:= timIntervalCount, Q=> , ET=> );
IF TON_CheckArrPerf15min.Q THEN
	iCounterAll15min:= 0;
	distep_CheckPerf15min:= 30;	
END_IF

(* ################################################# *)
30:
FOR inx15min:= 1 TO 30 DO
	iCounterAll15min:= iCounterAll15min + iCountArr15min[inx15min];
END_FOR
outPerf15min:= iCounterAll15min / (timePerf15min/60);
state.performance15min:= outPerf15min;
distep_CheckPerf15min:= 40;	

(* ################################################# *)
40:
IF (iCountArrInx15min < 30) THEN
	iCountArrInx15min:= iCountArrInx15min + 1;	
ELSE
	iCountArrInx15min:= 1;
END_IF
iCountArr15min[iCountArrInx15min]:= 0;
distep_CheckPerf15min:= 50;

(* ################################################# *)
50:
distep_CheckPerf15min:= 10;



END_CASE



(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
