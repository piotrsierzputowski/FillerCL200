__METADATA__
{
  "v3Meta": {
    "objectGuid": "2299b72f-d651-4f86-b56c-5561071a6a7d",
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
METHOD unlockDoor
VAR_INPUT
END_VAR

__IMPLEMENTATION__
(*
(* ############################################################################################################### *)
TON_PulseStop(IN:= xOutStoping, PT:= T#1S, Q=> , ET=> );
IF TON_PulseStop.Q THEN
	xOutStoping:= FALSE;	
END_IF

IF xReset THEN
	xOutUnlock:= FALSE;
END_IF

(* ############################################################################################################### *)
(* ############################################################################################################### *)
CASE distepUnlockDoor OF
	
0:
IF xUnlock AND xActive THEN
	distepUnlockDoor:= 10;
ELSIF xUnlock AND ((NOT xActive) OR ((NOT xEstopOK) OR (NOT xGuardOK))) THEN
	distepUnlockDoor:= 500;
END_IF


10:
xOutStoping:= TRUE;
distepUnlockDoor:= 20;

20:
IF ((NOT xActive) OR ((NOT xEstopOK) OR (NOT xGuardOK))) THEN
	distepUnlockDoor:= 500;
ELSIF xReset THEN
	distepUnlockDoor:= 0; 
END_IF

500:
xOutUnlock:= TRUE;
distepUnlockDoor:= 0;

END_CASE
(* ############################################################################################################### *)
*)
