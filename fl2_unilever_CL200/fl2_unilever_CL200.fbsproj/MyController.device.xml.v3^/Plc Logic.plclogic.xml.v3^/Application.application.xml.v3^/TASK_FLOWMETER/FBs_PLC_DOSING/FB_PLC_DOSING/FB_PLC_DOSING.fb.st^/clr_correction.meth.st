__METADATA__
{
  "v3Meta": {
    "objectGuid": "5738b9f5-8ccb-4e06-a229-5c8592b44f3f",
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
METHOD clr_correction
VAR_INPUT
END_VAR
__IMPLEMENTATION__
FOR idxNozzle:= 1 TO param.numberOfNozzles DO
	plcNozzleDosing[idxNozzle].drive.clr_correction();
END_FOR
