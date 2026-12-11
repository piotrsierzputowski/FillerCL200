__METADATA__
{
  "v3Meta": {
    "objectGuid": "79711599-e1a4-490e-8259-d9c9e50e3241",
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
METHOD work_clear : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__


(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_Clear OF

(* ################################################# *)
0:
IF xClear THEN
	distep_Clear:= 10;
END_IF

(* ################################################# *)
10:
THIS^.rPerfOneCycle := 0.0;
THIS^.rPerfAverageOneCycle := 0.0;
THIS^.rPerfTenCycle := 0.0;

total_counter:= 0;

iCountPerf3min:= 0;
iCountPerf5min:= 0;
iCountPerf15min:= 0;
iCountPerf1h:= 0;

state.performance3min:= 0;
state.performance5min:= 0;
state.performance15min:= 0;
state.performance1h:= 0;

distep_Clear:= 20;

(* ################################################# *)
20:
iCounterAll3min:= 0;
iCounterAll5min:= 0;
iCounterAll15min:= 0;
iCounterAll1h:= 0;

distep_CheckPerf3min:= 0;
distep_CheckPerf5min:= 0;
distep_CheckPerf15min:= 0;
distep_CheckPerf1h:= 0;

FOR inx3min:= 1 TO 6 DO
	iCountArr3min[inx3min]:= 0;
END_FOR
FOR inx5min:= 1 TO 10 DO
	iCountArr5min[inx5min]:= 0;
END_FOR
FOR inx15min:= 1 TO 30 DO
	iCountArr15min[inx15min]:= 0;
END_FOR
FOR inx1h:= 1 TO 120 DO
	iCountArr1h[inx1h]:= 0;
END_FOR
distep_Clear:= 30;

(* ################################################# *)
30:
xClear:= FALSE;
distep_Clear:= 0;


END_CASE
