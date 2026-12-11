__METADATA__
{
  "v3Meta": {
    "objectGuid": "88d9df19-d884-453e-8b33-4a4294592662",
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
METHOD start
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.dosingRun			:= FALSE;
state.done				:= FALSE;
state.doneCycle			:= FALSE;
state.doneBack			:= FALSE;
xStopFiller				:= FALSE;
state.nozzleOnDownPos	:= FALSE;
xStartFiller			:= TRUE;


