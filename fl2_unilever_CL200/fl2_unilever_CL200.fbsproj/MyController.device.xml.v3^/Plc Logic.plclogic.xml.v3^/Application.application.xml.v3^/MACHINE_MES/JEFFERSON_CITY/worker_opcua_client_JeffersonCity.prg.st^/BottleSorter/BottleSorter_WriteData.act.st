__METADATA__
{
  "v3Meta": {
    "objectGuid": "e329ad34-6521-4af9-8113-664f4f6dd399",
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
	BottleSorter.varWrite[i+1].varType := VAR_DINT;
	BottleSorter.varWrite[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_BottleSorter_Dint[', DINT_TO_STRING(i)),']');
	BottleSorter.varWrite[i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_BottleSorter_Dint[i]);
	BottleSorter.varWrite[i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_BottleSorter_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_WRITE_1 DO
	BottleSorter.varWrite[MAX_DINT_WRITE+i+1].varType := VAR_REAL;
	BottleSorter.varWrite[MAX_DINT_WRITE+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_BottleSorter_Real[', DINT_TO_STRING(i)),']');
	BottleSorter.varWrite[MAX_DINT_WRITE+i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_BottleSorter_Real[i]);
	BottleSorter.varWrite[MAX_DINT_WRITE+i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_BottleSorter_Real[i]);
END_FOR
