__METADATA__
{
  "v3Meta": {
    "objectGuid": "39af553e-41f0-4684-96e3-44d8defa8fe7",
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
METHOD startCleaning
VAR_INPUT
	rInSetPressureCleaning :REAL;
END_VAR
__IMPLEMENTATION__
xStart:=TRUE;
xPID_downReset:= TRUE;
xPID_upReset:= TRUE;
xCleaning:=TRUE;
rSetPressureCleaning:=rInSetPressureCleaning;
