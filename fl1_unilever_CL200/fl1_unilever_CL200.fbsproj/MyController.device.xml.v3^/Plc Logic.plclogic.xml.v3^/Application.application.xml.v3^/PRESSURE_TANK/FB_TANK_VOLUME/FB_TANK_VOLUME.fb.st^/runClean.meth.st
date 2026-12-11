__METADATA__
{
  "v3Meta": {
    "objectGuid": "e0a32a55-dd89-4ab7-a940-364879d27e3a",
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
METHOD runClean
VAR_INPUT
END_VAR
__IMPLEMENTATION__
xTankRunRefillInLoop	:= FALSE;
xTankRunAuto			:= FALSE;
xTankRunVenting			:= FALSE;
xTankRunRinsing			:= FALSE;
xTankRunClean			:= TRUE;
