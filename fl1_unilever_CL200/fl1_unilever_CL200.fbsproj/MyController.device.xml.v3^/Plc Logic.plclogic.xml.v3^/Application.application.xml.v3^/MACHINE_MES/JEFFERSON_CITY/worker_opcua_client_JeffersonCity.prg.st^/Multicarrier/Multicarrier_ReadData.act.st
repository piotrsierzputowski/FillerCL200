__METADATA__
{
  "v3Meta": {
    "objectGuid": "03a33b33-2ed3-4bf7-bc8a-bd067f0772ab",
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
	Multicarrier.varRead[i+1].varType := VAR_DINT;
	Multicarrier.varRead[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Multicarrier_To_Supervisor_Dint[', DINT_TO_STRING(i)),']');
	Multicarrier.varRead[i+1].varAdr := ADR(GVL_MachineMES.Multicarrier_To_Supervisor_Dint[i]);
	Multicarrier.varRead[i+1].varSize := SIZEOF(GVL_MachineMES.Multicarrier_To_Supervisor_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_READ_1 DO
	Multicarrier.varRead[MAX_DINT_READ+i+1].varType := VAR_REAL;
	Multicarrier.varRead[MAX_DINT_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Multicarrier_To_Supervisor_Real[', DINT_TO_STRING(i)),']');
	Multicarrier.varRead[MAX_DINT_READ+i+1].varAdr := ADR(GVL_MachineMES.Multicarrier_To_Supervisor_Real[i]);
	Multicarrier.varRead[MAX_DINT_READ+i+1].varSize := SIZEOF(GVL_MachineMES.Multicarrier_To_Supervisor_Real[i]);
END_FOR

FOR i:=0 TO MAX_STRING_READ_1 DO
	Multicarrier.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varType := VAR_STRING;
	Multicarrier.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Multicarrier_To_Supervisor_String[', DINT_TO_STRING(i)),']');
	Multicarrier.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varAdr := ADR(GVL_MachineMES.Multicarrier_To_Supervisor_String[i]);
	Multicarrier.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varSize := SIZEOF(GVL_MachineMES.Multicarrier_To_Supervisor_String[i]);
END_FOR
