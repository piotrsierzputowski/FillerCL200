__METADATA__
{
  "v3Meta": {
    "objectGuid": "955c3516-1a6d-4597-976f-3874a52e7d36",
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
METHOD aborting
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Aborting OF 

	0:		
		IF stationPML.abortingRequest THEN
			clearPMLStatus ();
			stationPML.distep_Aborting := 500;
		END_IF
	
	500:
		rotatorMachine.state.initializationStatus:= FALSE;
		stationPML.distep_Aborting := 1000;
		
	1000:
		stationPML.abortingDone := TRUE;
		rotatorMachine.state.active:= FALSE;
		stationPML.distep_Aborting := 0;

	5000:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.abortingDone := FALSE;
		rotatorMachine.state.active:= FALSE;
		stationPML.abortingError := TRUE;
		stationPML.distep_Aborting := 0;
		
END_CASE
