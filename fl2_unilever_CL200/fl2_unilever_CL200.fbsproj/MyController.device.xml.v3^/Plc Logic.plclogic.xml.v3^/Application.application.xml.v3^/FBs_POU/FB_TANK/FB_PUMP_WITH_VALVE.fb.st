__METADATA__
{
  "v3Meta": {
    "objectGuid": "4e28e4e0-ee6e-4c72-ac9f-c4fb5ee5f3c3",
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
FUNCTION_BLOCK FB_PUMP_WITH_VALVE
VAR_INPUT
	xValveClose: BOOL;
	xValveOpen: BOOL;
	xPump: BOOL;
END_VAR
VAR_OUTPUT
	outValve: BOOL;
	outPump: BOOL;
	outErr: BOOL;
END_VAR
VAR
	distepExtPump: DINT := 0;
	TON_WaitForOpenValve: TON;
	TON_WaitForCloseValve: TON;
END_VAR
__IMPLEMENTATION__
(* #################################################################################################################################################### *)
(* #################################################################################################################################################### *)
(* #################################################################################################################################################### *)
(* ###################################### *)
CASE distepExtPump OF

(* ###################################### *)
0:
IF xPump THEN
	distepExtPump:= 10;	
END_IF

(* ###################################### *)
10:
TON_WaitForOpenValve(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForOpenValve.Q) THEN
	distepExtPump:= 20;	
END_IF

(* ###################################### *)
20:
outValve:= TRUE;
TON_WaitForOpenValve(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF xValveOpen THEN
	distepExtPump:= 30;
ELSIF TON_WaitForOpenValve.Q THEN
	outErr:= TRUE;
	distepExtPump:= 500;
ELSIF (NOT xPump) THEN
	distepExtPump:= 500;	
END_IF

(* ###################################### *)
30:
outPump:= TRUE;
distepExtPump:= 40;

(* ###################################### *)
40:
IF (NOT xPump) THEN
	distepExtPump:= 50;	
END_IF

(* ###################################### *)
50:
outPump:= FALSE;
TON_WaitForCloseValve(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForCloseValve.Q) THEN
	distepExtPump:= 60;	
END_IF

(* ###################################### *)
60:
outValve:= FALSE;
TON_WaitForCloseValve(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF xValveClose THEN
	distepExtPump:= 500;
ELSIF TON_WaitForCloseValve.Q THEN
	outErr:= TRUE;
	distepExtPump:= 500;
END_IF


(* ###################################### *)
500:
outPump:= FALSE;
outValve:= FALSE;
distepExtPump:= 510;

(* ###################################### *)
510:
IF (NOT xPump) THEN
	outErr:= FALSE;
	distepExtPump:= 0;	
END_IF



END_CASE

(* #################################################################################################################################################### *)
(* #################################################################################################################################################### *)
