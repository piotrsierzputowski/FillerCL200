__METADATA__
{
  "v3Meta": {
    "objectGuid": "1b9324b9-e5a0-4796-bb2d-f539bb573bd1",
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
METHOD startRelMove
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done				:= FALSE;
state.runing			:= FALSE;
xStop					:= FALSE;
xContinue				:= FALSE;
xStart					:= FALSE;
xRelStart				:= TRUE;
