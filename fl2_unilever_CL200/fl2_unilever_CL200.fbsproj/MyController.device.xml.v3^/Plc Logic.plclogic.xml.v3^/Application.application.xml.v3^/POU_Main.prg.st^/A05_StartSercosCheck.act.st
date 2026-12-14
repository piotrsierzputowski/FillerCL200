__METADATA__
{
  "v3Meta": {
    "objectGuid": "40458c03-a55d-4185-a9d9-80efa6f633b3",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
CASE distep_SercosCheck OF
	
(* ########################################### *)
0:
TON_WaitForSercosInit(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForSercosInit.Q) THEN
	distep_SercosCheck:= 10;	
END_IF

(* ########################################### *)
10:
TON_WaitForSercosInit(IN:= TRUE, PT:=  T#15S, Q=> , ET=> );
IF GVL.xSercosStat THEN
	distep_SercosCheck:= 100;	
ELSIF TON_WaitForSercosInit.Q THEN
	distep_SercosCheck:= 20;
END_IF

(* ########################################### *)
20:
initSercos.i_xInit:= TRUE;
distep_SercosCheck:= 30;

(* ########################################### *)
30:
IF initSercos.xInitSercos3Done OR GVL.xSercosStat THEN
	initSercos.i_xInit:= FALSE;
	distep_SercosCheck:= 100;
ELSIF initSercos.xInitSercos3Error THEN
	initSercos.i_xInit:= FALSE;
	distep_SercosCheck:= 0;
END_IF

(* ########################################### *)
100:
IF (NOT GVL.xSercosStat) THEN
	distep_SercosCheck:= 0;	
END_IF

END_CASE
