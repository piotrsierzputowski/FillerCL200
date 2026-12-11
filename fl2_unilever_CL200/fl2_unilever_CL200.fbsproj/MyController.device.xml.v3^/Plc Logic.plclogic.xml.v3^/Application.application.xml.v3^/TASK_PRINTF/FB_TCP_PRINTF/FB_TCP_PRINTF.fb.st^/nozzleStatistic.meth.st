__METADATA__
{
  "v3Meta": {
    "objectGuid": "fb7f7ff4-d364-4fe1-8c02-4311c6d91535",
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
METHOD nozzleStatistic : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF xStartStat THEN
	FOR idx:= 1 TO MAX_NR_NOZZLES DO
		wsRec:= '';
		wsRec:= CONCAT (wsRec,'Nozzle ');
		wsRec:= CONCAT (wsRec,INT_TO_STRING(idx));
		wsRec:= CONCAT (wsRec,' ; ');
		wsRec:= CONCAT (wsRec,REAL_TO_STRING  (nozzleDosing[idx].state.rDosingEndValue));
		wsRec:= CONCAT (wsRec,' ; ');
		wsRec:= CONCAT (wsRec,REAL_TO_STRING  (nozzleDosing[idx].state.rDosingOvrValue));
		wsRec:= CONCAT (wsRec,' ; ');
		wsRec:= CONCAT (wsRec,REAL_TO_STRING  (nozzleDosing[idx].state.rDosingCalcValue));
		wsRec:= CONCAT (wsRec,' ; ');
		wsRec:= CONCAT (wsRec,REAL_TO_STRING  (nozzleDosing[idx].state.rActDosingTime));
		wsRec:= CONCAT (wsRec,' ; ');
		wsRec:= CONCAT (wsRec,REAL_TO_STRING  (nozzleDosing[idx].state.rAvgFlowSpeed));
		wsRec:= CONCAT (wsRec,' ; ');
		send(wsRec);
	END_FOR		
	xStartStat:= FALSE;
END_IF
