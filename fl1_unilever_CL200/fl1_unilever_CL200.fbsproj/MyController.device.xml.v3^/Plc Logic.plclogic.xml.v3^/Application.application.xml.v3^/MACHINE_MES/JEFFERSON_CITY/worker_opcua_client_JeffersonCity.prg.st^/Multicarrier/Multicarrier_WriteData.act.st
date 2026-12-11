__METADATA__
{
  "v3Meta": {
    "objectGuid": "e623353f-59d1-4856-b377-e4e46b73c552",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
FOR i:=0 TO MAX_DINT_WRITE_1 DO
	Multicarrier.varWrite[i+1].varType := VAR_DINT;
	Multicarrier.varWrite[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_Multicarrier_Dint[', DINT_TO_STRING(i)),']');
	Multicarrier.varWrite[i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_Multicarrier_Dint[i]);
	Multicarrier.varWrite[i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_Multicarrier_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_WRITE_1 DO
	Multicarrier.varWrite[MAX_DINT_WRITE+i+1].varType := VAR_REAL;
	Multicarrier.varWrite[MAX_DINT_WRITE+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_Multicarrier_Real[', DINT_TO_STRING(i)),']');
	Multicarrier.varWrite[MAX_DINT_WRITE+i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_Multicarrier_Real[i]);
	Multicarrier.varWrite[MAX_DINT_WRITE+i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_Multicarrier_Real[i]);
END_FOR
