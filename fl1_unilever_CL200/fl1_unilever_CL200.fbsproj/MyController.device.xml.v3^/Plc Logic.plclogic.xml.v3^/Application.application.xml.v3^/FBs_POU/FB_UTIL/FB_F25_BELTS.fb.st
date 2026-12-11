__METADATA__
{
  "v3Meta": {
    "objectGuid": "c1991b10-c718-410b-aba2-907cc54700ba",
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
FUNCTION_BLOCK FB_F25_BELTS
VAR_INPUT
	g_b_WORK: BOOL;
	g_b_OVR: BOOL;
END_VAR
VAR_OUTPUT
	g_b_OUT_F25: BOOL;
END_VAR
VAR
	distep_Work_PasyAC: DINT:= 0;
	TON_WaitForF25_OFF: TON;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
(* ################################################# *)
CASE distep_Work_PasyAC OF

(* ################################################# *)
0:
IF  g_b_WORK THEN
	distep_Work_PasyAC:= 10;
ELSE
	g_b_OUT_F25:= FALSE;
	distep_Work_PasyAC:= 0;
END_IF


(* ################################################# *)
10:
IF g_b_WORK AND (NOT g_b_OVR)  THEN
	g_b_OUT_F25:= TRUE;
	distep_Work_PasyAC:= 20;
ELSIF  (NOT g_b_WORK) THEN
	g_b_OUT_F25:= FALSE;
	distep_Work_PasyAC:= 0;
END_IF

(* ################################################# *)
20:
IF  (NOT g_b_WORK) THEN
	g_b_OUT_F25:= FALSE;
	distep_Work_PasyAC:= 0;
ELSIF g_b_OVR  THEN
	//g_b_OUT_F25:= FALSE;
	distep_Work_PasyAC:= 30;
END_IF

(* ################################################# *)
(* ################################################# *)
30:
TON_WaitForF25_OFF(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForF25_OFF.Q) THEN
	distep_Work_PasyAC:= 40;	
END_IF

(* ################################################# *)
40:
g_b_OUT_F25:= FALSE;
distep_Work_PasyAC:= 10;
(*
TON_WaitForF25_OFF(IN:= TRUE, PT:= T#7S, Q=> , ET=> );
IF TON_WaitForF25_OFF.Q THEN
	g_b_OUT_F25:= FALSE;
	distep_Work_PasyAC:= 10;	
ELSIF  (NOT g_b_WORK) THEN
	g_b_OUT_F25:= FALSE;
	distep_Work_PasyAC:= 0;
END_IF
*)


END_CASE


(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
