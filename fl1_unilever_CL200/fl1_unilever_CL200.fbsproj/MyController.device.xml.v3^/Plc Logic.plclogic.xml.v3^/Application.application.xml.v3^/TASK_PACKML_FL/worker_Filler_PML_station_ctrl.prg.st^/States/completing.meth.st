__METADATA__
{
  "v3Meta": {
    "objectGuid": "477b6bf0-11bc-4f21-b060-8bb1e8a815ea",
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
		machine.state.stoping:= TRUE;
		IF machine.state.active OR machine.packML_u2.state.workState.execute THEN
			stationPML.distep_Completing := 500;	
		ELSE
			stationPML.distep_Completing := 110;
		END_IF
		
	110:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Completing := 120;
		END_IF
		
	120:
		stationPML.timeout(IN:=TRUE, PT:=T#2S);
		IF stationPML.timeout.Q THEN
			stationPML.distep_Completing := 500;		
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Completing := 5000;
		END_IF
	
	500:
		machine.state.stoping:= TRUE;
		g_b_StartTankWithMFill:= FALSE;
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Completing := 510;
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Completing := 5000;

		END_IF
		
		
	510:
		stationPML.timeout(IN:=TRUE, PT:=T#45S);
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
		machine.state.active:= FALSE;
		stationPML.completingDone := TRUE;
		stationPML.distep_Completing := 0;
		IF stateChangeAborted THEN
			stationPML.distep_Completing := 5000;
		END_IF

	5000:
		machine.state.active:= FALSE;
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.completingDone := FALSE;
		stationPML.completingError := TRUE;
		stationPML.distep_Completing := 0;
		
END_CASE
