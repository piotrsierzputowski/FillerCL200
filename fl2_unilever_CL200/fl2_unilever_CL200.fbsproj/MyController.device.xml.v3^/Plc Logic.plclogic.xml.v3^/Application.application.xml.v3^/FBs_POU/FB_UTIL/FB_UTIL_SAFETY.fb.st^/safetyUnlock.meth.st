__METADATA__
{
  "v3Meta": {
    "objectGuid": "92ac2b4b-99c0-42b4-8a83-f7aeff8499be",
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
	xOutUnlock:= xLockHighSignal;
END_IF

(* ############################################################################################################### *)
TON_UnlockPulse(IN:= xUnlock, PT:= T#3S, Q=> , ET=> );
IF TON_UnlockPulse.Q THEN
	xOutUnlock:= TRUE;	
	//xUnlockStopMode:= 0;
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
		ELSIF (NOT xEstopOK) AND (xOutUnlock = xLockHighSignal) THEN
			distep_StopUnlock:= 200;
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
		
		200:
		TON_DelayUnlock(IN:= FALSE, PT:= , Q=> , ET=> );
		IF (NOT TON_DelayUnlock.Q) THEN
			distep_StopUnlock:= 210;	
		END_IF
		
		210:
		TON_DelayUnlock(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
		IF TON_DelayUnlock.Q THEN
			distep_StopUnlock:= 500;
		ELSIF xEstopOK THEN
			distep_StopUnlock:= 0;	
		ELSIF xReset THEN
			distep_StopUnlock:= 0;
		END_IF
		
		500:
		xOutUnlock:= (NOT xLockHighSignal);
		distep_StopUnlock:= 0;
	END_CASE	
ELSE
	IF xUnlock THEN
		xOutUnlock:= (NOT xLockHighSignal);
	END_IF
END_IF

(* ############################################################################################################### *)
