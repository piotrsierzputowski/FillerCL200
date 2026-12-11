__METADATA__
{
  "v3Meta": {
    "objectGuid": "46d94335-e205-4ed5-8c9b-adafcb7cd789",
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
METHOD clrDone
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.dosingRun			:= FALSE;
xStopFiller				:= FALSE;
xStartFiller			:= FALSE;
state.nozzleOnDownPos	:= FALSE;

