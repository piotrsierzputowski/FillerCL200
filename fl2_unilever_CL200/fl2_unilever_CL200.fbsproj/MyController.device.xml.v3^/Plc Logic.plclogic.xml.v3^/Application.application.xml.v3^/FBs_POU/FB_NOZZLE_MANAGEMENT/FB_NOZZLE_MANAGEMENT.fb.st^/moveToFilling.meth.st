__METADATA__
{
  "v3Meta": {
    "objectGuid": "9752020a-e5ff-4824-80d6-959a52cb6acc",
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
METHOD moveToFilling : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done:= FALSE;
xMoveCleanPosUp:= FALSE;
xMoveCleanPosDown:= FALSE;
xMoveFillingPos:= TRUE;
