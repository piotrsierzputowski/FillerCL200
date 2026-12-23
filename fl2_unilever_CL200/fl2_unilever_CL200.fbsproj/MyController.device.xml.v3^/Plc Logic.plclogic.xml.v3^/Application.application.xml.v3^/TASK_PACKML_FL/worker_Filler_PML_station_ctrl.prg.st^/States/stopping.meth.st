__METADATA__
{
  "v3Meta": {
    "objectGuid": "edceeb94-f2b7-4daa-abec-02fb8e788149",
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
METHOD stopping
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Stopping OF 

	0:		
		IF stationPML.stoppingRequest THEN
			clearPMLStatus ();
			stationPML.timeout(IN:=FALSE, PT:=T#0S);
			IF (NOT stationPML.timeout.Q) THEN
				stationPML.distep_Stopping := 10;
			END_IF
		END_IF
		
	10:
		stationPML.distep_Stopping := 100;	
		
	100:
		machine.state.stoping:= TRUE;
		IF machine.state.active OR machine.packML_u2.state.workState.execute THEN
			stationPML.distep_Stopping := 500;	
		ELSE
			stationPML.distep_Stopping := 110;
		END_IF
		
	110:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Stopping := 120;
		END_IF
		
	120:
		stationPML.timeout(IN:=TRUE, PT:=T#2S);
		IF stationPML.timeout.Q THEN
			stationPML.distep_Stopping := 500;		
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Stopping := 5000;
		END_IF
		
	
	500:
		g_b_StartTankWithMFill:= FALSE;
		stationPML.distep_Stopping := 510;
		IF stateChangeAborted THEN
			stationPML.distep_Stopping := 5000;
		END_IF
		
	510:
		stationPML.timeout(IN:=TRUE, PT:=T#45S);
		IF NOT machine.state.stoping THEN
			stationPML.timeout(IN:=FALSE, PT:=T#0S);
			stationPML.distep_Stopping := 1000;
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Stopping := 5000;
		END_IF
		IF stationPML.timeout.Q THEN
			stationPML.distep_Stopping := 5000;
		END_IF
		
	1000:
		machine.state.active:= FALSE;
		stationPML.stoppingDone := TRUE;
		machine.state.startDosing:= FALSE;
		stationPML.distep_Stopping := 0;

	5000:
		CLR_INIT ();	
		machine.state.stoping:= FALSE;
		machine.state.active:= FALSE;
		machine.state.startDosing:= FALSE;
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.stoppingDone := FALSE;
		stationPML.stoppingError := TRUE;
		stationPML.distep_Stopping := 0;
		
END_CASE
