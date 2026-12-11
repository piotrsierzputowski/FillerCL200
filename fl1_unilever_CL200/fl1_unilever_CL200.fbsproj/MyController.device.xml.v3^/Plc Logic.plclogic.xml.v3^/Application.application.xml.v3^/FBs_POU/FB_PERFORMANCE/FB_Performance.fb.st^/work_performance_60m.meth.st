__METADATA__
{
  "v3Meta": {
    "objectGuid": "dfaea327-bda0-47a9-b760-2c5f2e1f8781",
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
METHOD work_performance_60m : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################################# *)
timPerf1h		:= REAL_TO_TIME (timePerf1h * 1000);

(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_CheckPerf1h OF

(* ################################################# *)
0:
iCountArrInx1h:= 1;
TON_CheckPerf1h (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckPerf1h.Q) THEN
	iCountPerf1h:= 0;
	distep_CheckPerf1h:= 10;	
END_IF
 
(* ################################################# *)
10:
TON_CheckArrPerf1h (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckArrPerf1h.Q) THEN
	distep_CheckPerf1h:= 20;		
END_IF

(* ################################################# *)
20:
TON_CheckArrPerf1h (IN:= TRUE, PT:= timIntervalCount, Q=> , ET=> );
IF TON_CheckArrPerf1h.Q THEN
	iCounterAll1h:= 0;
	distep_CheckPerf1h:= 30;	
END_IF

(* ################################################# *)
30:
FOR inx1h:= 1 TO 120 DO
	iCounterAll1h:= iCounterAll1h + iCountArr1h[inx1h];
END_FOR
outPerf1h:= iCounterAll1h / (timePerf1h/60);
state.performance1h:= outPerf1h;
distep_CheckPerf1h:= 40;	

(* ################################################# *)
40:
IF (iCountArrInx1h < 120) THEN
	iCountArrInx1h:= iCountArrInx1h + 1;	
ELSE
	iCountArrInx1h:= 1;
END_IF
iCountArr1h[iCountArrInx1h]:= 0;
distep_CheckPerf1h:= 50;

(* ################################################# *)
50:
distep_CheckPerf1h:= 10;



END_CASE



(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
