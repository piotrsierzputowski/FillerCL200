__METADATA__
{
  "v3Meta": {
    "objectGuid": "53c67c08-85e9-45b9-87fd-f1f4f592b961",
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
	CapSorter.varRead[i+1].varType := VAR_DINT;
	CapSorter.varRead[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.CapSorter_To_Supervisor_Dint[', DINT_TO_STRING(i)),']');
	CapSorter.varRead[i+1].varAdr := ADR(GVL_MachineMES.CapSorter_To_Supervisor_Dint[i]);
	CapSorter.varRead[i+1].varSize := SIZEOF(GVL_MachineMES.CapSorter_To_Supervisor_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_READ_1 DO
	CapSorter.varRead[MAX_DINT_READ+i+1].varType := VAR_REAL;
	CapSorter.varRead[MAX_DINT_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.CapSorter_To_Supervisor_Real[', DINT_TO_STRING(i)),']');
	CapSorter.varRead[MAX_DINT_READ+i+1].varAdr := ADR(GVL_MachineMES.CapSorter_To_Supervisor_Real[i]);
	CapSorter.varRead[MAX_DINT_READ+i+1].varSize := SIZEOF(GVL_MachineMES.CapSorter_To_Supervisor_Real[i]);
END_FOR

FOR i:=0 TO MAX_STRING_READ_1 DO
	CapSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varType := VAR_STRING;
	CapSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.CapSorter_To_Supervisor_String[', DINT_TO_STRING(i)),']');
	CapSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varAdr := ADR(GVL_MachineMES.CapSorter_To_Supervisor_String[i]);
	CapSorter.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varSize := SIZEOF(GVL_MachineMES.CapSorter_To_Supervisor_String[i]);
END_FOR
