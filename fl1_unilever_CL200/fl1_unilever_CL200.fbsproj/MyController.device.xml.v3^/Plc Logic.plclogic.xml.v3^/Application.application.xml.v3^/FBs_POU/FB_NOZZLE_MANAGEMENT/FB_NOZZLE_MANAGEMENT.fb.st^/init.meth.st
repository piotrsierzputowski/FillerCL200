__METADATA__
{
  "v3Meta": {
    "objectGuid": "77315f7d-e979-427f-8937-2818f9adc88b",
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
METHOD init
VAR_INPUT
END_VAR
__IMPLEMENTATION__
xMoveCleanPosUp:= FALSE;
xMoveCleanPosDown:= FALSE;
xMoveFillingPos:= FALSE;

clrErr ();
state.runing:= FALSE;
state.moveToClean:= FALSE;
state.moveToFilling:= FALSE;
state.done:= FALSE;

