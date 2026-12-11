__METADATA__
{
  "v3Meta": {
    "objectGuid": "c8379605-cdb8-4f2a-bc51-185933418459",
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
METHOD safetyUnlock
VAR_INPUT
END_VAR

__IMPLEMENTATION__
(* ############################################################################################################### *)
IF xReset THEN
	xOutUnlock:= FALSE;
END_IF

(* ############################################################################################################### *)
TON_StopPulse(IN:= xUnlock, PT:= T#3S, Q=> , ET=> );
IF TON_StopPulse.Q THEN
	xOutUnlock:= TRUE;	
	xUnlockStopMode:= 0;
END_IF

(* ############################################################################################################### *)
TON_StopPulse(IN:= xOutStopPulse, PT:= T#2S, Q=> , ET=> );
IF TON_StopPulse.Q THEN
	xOutStopPulse:= FALSE;	
END_IF

(* ############################################################################################################### *)
IF xUnlockStopMode THEN
	CASE distep_StopUnlock OF 
	
		0:
		IF xUnlock AND (NOT xActive) THEN
			distep_StopUnlock:= 500;
		ELSIF xUnlock AND xActive THEN
			distep_StopUnlock:= 10;
		END_IF
		
		10:
		xOutStopPulse:= TRUE;
		distep_StopUnlock:= 20;
		
		
		20:
		IF (NOT xOutStopPulse) THEN
			distep_StopUnlock:= 30;
		ELSIF (NOT xActive) THEN
			distep_StopUnlock:= 40;
		ELSIF xReset THEN
			distep_StopUnlock:= 0;
		END_IF
		
		30:
		IF (NOT xActive) THEN
			distep_StopUnlock:= 40;
		ELSIF xReset THEN
			distep_StopUnlock:= 0;
		END_IF
		
		40:
		distep_StopUnlock:= 500;
		
		500:
		xOutUnlock:= TRUE;
		distep_StopUnlock:= 0;
	END_CASE	
ELSE
	IF xUnlock THEN
		xOutUnlock:= TRUE;
	END_IF
END_IF

(* ############################################################################################################### *)
