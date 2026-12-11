__METADATA__
{
  "v3Meta": {
    "objectGuid": "ab95ef17-6691-4440-a0a0-01cac0e26dd7",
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
METHOD starting
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Starting OF 

	0:		
		IF stationPML.startingRequest THEN
			clearPMLStatus ();
			stationPML.distep_Starting := 100;
		END_IF
		
	100:
		IF rotatorMachine.state.initializationStatus (*AND machine.rotator_packML_u2.state.workState.idle*) THEN
			stationPML.distep_Starting := 110;
		ELSE
			stationPML.distep_Starting := 5000;
		END_IF
	
	110:
		rotatorMachine.state.active:= TRUE;
		stationPML.distep_Starting := 500;
		
	500:	
		stationPML.distep_Starting := 1000;
		IF stateChangeAborted THEN
			stationPML.distep_Starting := 5000;
		END_IF
		
	1000:
		stationPML.startingDone := TRUE;
		stationPML.distep_Starting := 0;
		IF stateChangeAborted THEN
			stationPML.distep_Starting := 5000;
		END_IF

	5000:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.startingDone := FALSE;
		stationPML.startingError := TRUE;
		stationPML.distep_Starting := 0;
		
END_CASE
