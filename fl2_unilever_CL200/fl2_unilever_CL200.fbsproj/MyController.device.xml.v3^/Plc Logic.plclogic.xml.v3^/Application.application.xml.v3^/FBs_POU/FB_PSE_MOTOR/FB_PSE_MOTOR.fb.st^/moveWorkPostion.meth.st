__METADATA__
{
  "v3Meta": {
    "objectGuid": "e1fac245-60fe-4263-8e8e-504c7f17ff0e",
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
METHOD moveWorkPostion
VAR_INPUT
END_VAR
__IMPLEMENTATION__
clr_Cmd ();
setTargetPosition:= setPositionWork;
cmd.MoveAbsolute:= TRUE;
