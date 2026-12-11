__METADATA__
{
  "v3Meta": {
    "objectGuid": "2c6ed5c8-989e-4d14-9f02-b54fb0917f18",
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
METHOD PUBLIC changeStateSimplePackML
VAR_INPUT
	select : DINT;
END_VAR
__IMPLEMENTATION__
IF state.workState.nState <> select THEN packMLStatus.StateRequested := select; END_IF
