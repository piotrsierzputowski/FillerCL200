__METADATA__
{
  "v3Meta": {
    "objectGuid": "fd66d280-9da5-447a-825e-c7a57104c9b6",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
FOR i:=0 TO MAX_DINT_READ_1 DO
	BottleSorter.varRead[i+1].varType := VAR_DINT;
	BottleSorter.varRead[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.BottleSorter_To_Supervisor_Dint[', DINT_TO_STRING(i)),']');
	BottleSorter.varRead[i+1].varAdr := ADR(GVL_MachineMES.BottleSorter_To_Supervisor_Dint[i]);
	BottleSorter.varRead[i+1].varSize := SIZEOF(GVL_MachineMES.BottleSorter_To_Supervisor_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_READ_1 DO
	BottleSorter.varRead[MAX_DINT_READ+i+1].varType := VAR_REAL;
	BottleSorter.varRead[MAX_DINT_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.BottleSorter_To_Supervisor_Real[', DINT_TO_STRING(i)),']');
	BottleSorter.varRead[MAX_DINT_READ+i+1].varAdr := ADR(GVL_MachineMES.BottleSorter_To_Supervisor_Real[i]);
	BottleSorter.varRead[MAX_DINT_READ+i+1].varSize := SIZEOF(GVL_MachineMES.BottleSorter_To_Supervisor_Real[i]);
END_FOR

FOR i:=0 TO MAX_STRING_READ_1 DO
	BottleSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varType := VAR_STRING;
	BottleSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.BottleSorter_To_Supervisor_String[', DINT_TO_STRING(i)),']');
	BottleSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varAdr := ADR(GVL_MachineMES.BottleSorter_To_Supervisor_String[i]);
	BottleSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varSize := SIZEOF(GVL_MachineMES.BottleSorter_To_Supervisor_String[i]);
END_FOR
