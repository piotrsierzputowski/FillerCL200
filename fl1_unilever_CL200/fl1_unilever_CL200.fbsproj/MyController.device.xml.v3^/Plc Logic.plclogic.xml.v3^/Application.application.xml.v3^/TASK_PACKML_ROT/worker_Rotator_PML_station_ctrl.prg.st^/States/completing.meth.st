__METADATA__
{
  "v3Meta": {
    "objectGuid": "cb275596-5eea-470a-bba8-c1347cb2f6a9",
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
METHOD completing
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Completing OF 

	0:		
		IF stationPML.completingRequest THEN
			clearPMLStatus ();
			stationPML.distep_Completing := 100;
		END_IF
		
	100:
		rotatorMachine.state.stoping:= TRUE;
		stationPML.distep_Completing := 110;
	
	110:
		stationPML.timeout(IN:=FALSE, PT:=T#30S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Completing := 120;	
		END_IF
	
	120:
		stationPML.timeout(IN:=TRUE, PT:=T#10S);
		IF (NOT rotatorMachine.state.stoping) THEN
			stationPML.distep_Completing := 130;	
		ELSIF stationPML.timeout.Q THEN
			rotatorMachine.state.active:= FALSE;
			stationPML.distep_Completing := 5000;
		END_IF
	
	130:
		rotatorMachine.state.active:= FALSE;
		stationPML.distep_Completing := 500;	
	
	500:
		stationPML.distep_Completing := 510;
		IF stateChangeAborted THEN
			stationPML.distep_Completing := 5000;
		END_IF
		
	510:
		stationPML.timeout(IN:=TRUE, PT:=T#30S);
		IF NOT machine.state.stoping THEN
			stationPML.timeout(IN:=FALSE, PT:=T#0S);
			stationPML.distep_Completing := 1000;
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Completing := 5000;
		END_IF
		IF stationPML.timeout.Q THEN
			stationPML.distep_Completing := 5000;
		END_IF
		
		
	1000:
		stationPML.completingDone := TRUE;
		stationPML.distep_Completing := 0;
		IF stateChangeAborted THEN
			stationPML.distep_Completing := 5000;
		END_IF

	5000:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.completingDone := FALSE;
		stationPML.completingError := TRUE;
		stationPML.distep_Completing := 0;
		
END_CASE
