__METADATA__
{
  "v3Meta": {
    "objectGuid": "37dd98fd-22d7-430c-a97e-3cf300abfe56",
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
METHOD moveToWait : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done:= FALSE;
xMoveCleanPosDown:= FALSE;
xMoveFillingPos:= FALSE;
xMoveCleanPosUp:= TRUE;

