__METADATA__
{
  "v3Meta": {
    "objectGuid": "4e44f412-057c-4eb9-8ab0-f87901c1c91c",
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
FUNCTION_BLOCK FB_CHECK_PERFORMANCE
VAR_INPUT
	work				: BOOL;
	differences			: REAL;
END_VAR
VAR_OUTPUT
	working				: BOOL;
	produces			: BOOL;
	cycleTime			: TIME;
END_VAR
VAR
	xTrig				: BOOL;
	distep_CheckPerf	: DINT:= 0;
	TON_CycleTime		: TON;
	timActCycle			: TIME;
	timLastCycle		: TIME;
	xTrigCheckPerf		: BOOL;
	
	rTimeLastCycle		: REAL;
	rTimePreviousCycle	: REAL;
	
	distep_CalcPerf		: DINT:= 0;
	
	TON_NoCycles: TON;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################################# *)
cycleTime:= timLastCycle;

(* ################################################################################################################################################# *)
TON_NoCycles(IN:= (NOT xTrig) AND (NOT xTrigCheckPerf), PT:= T#10S, Q=> , ET=> );
IF  TON_NoCycles.Q THEN
	xTrigCheckPerf:= TRUE;	
END_IF

(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_CheckPerf OF

(* ################################################# *)
0:
TON_CycleTime(IN:= FALSE, PT:= , Q=> , ET=> );
IF xTrig THEN
	distep_CheckPerf:= 10;	
END_IF
 
(* ################################################# *)
10:
xTrig:= FALSE;
distep_CheckPerf:= 20;

(* ################################################# *)
20:
TON_CycleTime(IN:= TRUE, PT:= T#100S, Q=> , ET=> timActCycle);
IF xTrig THEN
	timLastCycle:= 	timActCycle;
	distep_CheckPerf:= 30;
END_IF

(* ################################################# *)
30:
xTrigCheckPerf:=  TRUE;
distep_CheckPerf:= 0;


END_CASE

(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)


(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_CalcPerf OF

(* ################################################# *)
0:
IF xTrigCheckPerf THEN
	distep_CalcPerf:= 10;	
END_IF

(* ################################################# *)
10:
rTimeLastCycle:= TIME_TO_REAL(timLastCycle);
IF rTimePreviousCycle > 0 THEN
	distep_CalcPerf:= 20;	
ELSE
	distep_CalcPerf:= 200;
END_IF

(* ################################################# *)
20:
IF ((ABS(rTimePreviousCycle - rTimeLastCycle)/rTimeLastCycle) <  differences) THEN
	produces:= work;	
ELSE
	produces:= FALSE;
END_IF
distep_CalcPerf:= 200;

(* ################################################# *)
200:
rTimePreviousCycle:= rTimeLastCycle;
xTrigCheckPerf:= FALSE;
distep_CalcPerf:= 0;


END_CASE
(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
