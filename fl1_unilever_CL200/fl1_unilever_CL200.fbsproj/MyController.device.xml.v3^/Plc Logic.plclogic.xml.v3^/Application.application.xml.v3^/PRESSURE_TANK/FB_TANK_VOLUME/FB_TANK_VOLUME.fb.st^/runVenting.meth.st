__METADATA__
{
  "v3Meta": {
    "objectGuid": "4a5a568a-db60-45c0-b55b-bd5d204b121c",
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
METHOD runVenting
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done				:= FALSE;
xTankRunClean			:= FALSE;
xTankRunRefillInLoop	:= FALSE;
xTankRunAuto			:= FALSE;
xTankRunRinsing			:= FALSE;
xTankRunVenting			:= TRUE;
