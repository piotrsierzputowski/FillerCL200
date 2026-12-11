__METADATA__
{
  "v3Meta": {
    "objectGuid": "6764a1f9-116a-4d78-a891-8d9506b99b81",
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
METHOD clearDones
VAR_INPUT
END_VAR

VAR
	i: udINT;
END_VAR
__IMPLEMENTATION__
IF  param.xStation THEN //only MC
	FOR i := 0 TO Const_udiMaxNumberOfStartDoneCommands DO
		stationDataInterface.StationOut.Done[i]:=0;
	END_FOR
END_IF
