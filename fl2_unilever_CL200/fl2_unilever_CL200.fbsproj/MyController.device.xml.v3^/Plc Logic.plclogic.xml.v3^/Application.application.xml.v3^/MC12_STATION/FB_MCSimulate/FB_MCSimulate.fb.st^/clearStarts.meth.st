__METADATA__
{
  "v3Meta": {
    "objectGuid": "f497edc0-7dd5-4ccd-9fb8-3929d18b8d58",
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
METHOD clearStarts
VAR_INPUT
END_VAR

VAR
	i: UDINT;
END_VAR
__IMPLEMENTATION__
FOR i := 0 TO Const_udiMaxNumberOfStartDoneCommands DO
	dataInterface.StationIn.Start[i]:= FALSE;
	//dataInterface.In.Start[i]:= FALSE;
END_FOR
