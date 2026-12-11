__METADATA__
{
  "v3Meta": {
    "objectGuid": "60b8a9c5-66fe-4f4d-8ff8-41f42154c49c",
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
METHOD setStationAborted : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF NOT state.workState.execute AND NOT state.workState.completing 
	AND NOT state.workState.holding AND NOT state.workState.stopping 
	(*AND NOT state.workState.suspending*) AND NOT state.workState.held
	(*AND NOT state.workState.complete AND NOT state.workState.suspended
	AND NOT state.workState.unsuspending*) AND NOT state.workState.unholding THEN
	state.stationAborted := TRUE;
ELSE
	state.stationAborted := FALSE;
END_IF
