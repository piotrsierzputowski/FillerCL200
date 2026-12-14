__METADATA__
{
  "v3Meta": {
    "objectGuid": "6e6a6fcb-e79d-4200-ab7a-db92237d8510",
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
METHOD PUBLIC activateAlarm
VAR_INPUT
	ID		: DINT;
END_VAR
__IMPLEMENTATION__
stAlarmUser[ID].activate := TRUE;
