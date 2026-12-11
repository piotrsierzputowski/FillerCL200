__METADATA__
{
  "v3Meta": {
    "objectGuid": "5073f7c1-6e76-4725-956d-a1ba922c774b",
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
METHOD manValveOn
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF (NOT xPump) THEN
	outValve:= TRUE;	
END_IF
