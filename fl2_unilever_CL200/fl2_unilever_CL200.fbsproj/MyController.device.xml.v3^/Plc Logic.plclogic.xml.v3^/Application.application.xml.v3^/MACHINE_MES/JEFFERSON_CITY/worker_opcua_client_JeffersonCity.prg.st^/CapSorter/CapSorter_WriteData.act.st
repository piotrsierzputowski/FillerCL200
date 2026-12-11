__METADATA__
{
  "v3Meta": {
    "objectGuid": "09e16e6a-16ea-452a-9e8a-e4283ab5aeda",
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
	CapSorter.varWrite[i+1].varType := VAR_DINT;
	CapSorter.varWrite[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_CapSorter_Dint[', DINT_TO_STRING(i)),']');
	CapSorter.varWrite[i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_CapSorter_Dint[i]);
	CapSorter.varWrite[i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_CapSorter_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_WRITE_1 DO
	CapSorter.varWrite[MAX_DINT_WRITE+i+1].varType := VAR_REAL;
	CapSorter.varWrite[MAX_DINT_WRITE+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_CapSorter_Real[', DINT_TO_STRING(i)),']');
	CapSorter.varWrite[MAX_DINT_WRITE+i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_CapSorter_Real[i]);
	CapSorter.varWrite[MAX_DINT_WRITE+i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_CapSorter_Real[i]);
END_FOR
