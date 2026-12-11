__METADATA__
{
  "v3Meta": {
    "objectGuid": "93620fcd-d99f-4b1d-9d1f-c94ed6bb6a24",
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
METHOD moveToCleaning : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done:= FALSE;
xMoveCleanPosUp:= FALSE;
xMoveFillingPos:= FALSE;
xMoveCleanPosDown:= TRUE;
