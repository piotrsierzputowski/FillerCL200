__METADATA__
{
  "v3Meta": {
    "objectGuid": "e15b7b1b-00b9-42e5-8d34-fccf34fc4415",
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
METHOD openNozzle
VAR_INPUT
	xRunAvgFlow: BOOL;
END_VAR
__IMPLEMENTATION__
nozzleValve:= TRUE;
IF xRunAvgFlow THEN
	state.cntReset := TRUE;
	xStartRunAvgFlow:= TRUE;
	xShowAwgFlow:= TRUE;
END_IF
xStartRunAvgFlow:= TRUE;
xShowAwgFlow:= TRUE;



