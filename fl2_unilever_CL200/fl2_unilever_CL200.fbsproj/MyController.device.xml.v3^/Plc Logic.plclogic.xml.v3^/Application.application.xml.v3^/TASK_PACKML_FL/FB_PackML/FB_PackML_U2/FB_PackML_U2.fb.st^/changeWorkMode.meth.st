__METADATA__
{
  "v3Meta": {
    "objectGuid": "35fc22b3-8436-4939-8464-03c3cc8d7a98",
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
METHOD PUBLIC changeWorkMode
VAR_INPUT
	select : DINT;
END_VAR
__IMPLEMENTATION__
packMLCommand.UnitMode := select;
packMLCommand.UnitModeChangeRequest := TRUE;

