__METADATA__
{
  "v3Meta": {
    "objectGuid": "43faebc6-f20e-48e1-be89-2d73bcf4d84b",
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
	Outfeed.varRead[i+1].varType := VAR_DINT;
	Outfeed.varRead[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Outfeed_To_Supervisor_Dint[', DINT_TO_STRING(i)),']');
	Outfeed.varRead[i+1].varAdr := ADR(GVL_MachineMES.Outfeed_To_Supervisor_Dint[i]);
	Outfeed.varRead[i+1].varSize := SIZEOF(GVL_MachineMES.Outfeed_To_Supervisor_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_READ_1 DO
	Outfeed.varRead[MAX_DINT_READ+i+1].varType := VAR_REAL;
	Outfeed.varRead[MAX_DINT_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Outfeed_To_Supervisor_Real[', DINT_TO_STRING(i)),']');
	Outfeed.varRead[MAX_DINT_READ+i+1].varAdr := ADR(GVL_MachineMES.Outfeed_To_Supervisor_Real[i]);
	Outfeed.varRead[MAX_DINT_READ+i+1].varSize := SIZEOF(GVL_MachineMES.Outfeed_To_Supervisor_Real[i]);
END_FOR

FOR i:=0 TO MAX_STRING_READ_1 DO
	Outfeed.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varType := VAR_STRING;
	Outfeed.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Outfeed_To_Supervisor_String[', DINT_TO_STRING(i)),']');
	Outfeed.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varAdr := ADR(GVL_MachineMES.Outfeed_To_Supervisor_String[i]);
	Outfeed.varRead[MAX_DINT_READ+MAX_REAL_READ+i+1].varSize := SIZEOF(GVL_MachineMES.Outfeed_To_Supervisor_String[i]);
END_FOR
