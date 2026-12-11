__METADATA__
{
  "v3Meta": {
    "objectGuid": "71f88a26-0851-4ded-8e49-e54d4da43afd",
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
METHOD manualPressureReleaseOn
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF (NOT xStart) THEN
	rDownManual:=rDownYMin;
END_IF

