__METADATA__
{
  "v3Meta": {
    "objectGuid": "f787a5b0-0242-4dff-9959-052e05e3ffa4",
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
xFirstDose:= TRUE;
state.inxStat:= 1;
FOR inx:= 1 TO 10 DO
	state.dosingStat[inx].rActDose:= 0;
	state.dosingStat[inx].rCalcDose:= 0;
	state.dosingStat[inx].rCycleTime:= 0;
	state.dosingStat[inx].rOverfill:= 0;
END_FOR
rCalcDose := 0;
state.rDosingCalcValue := 0;
