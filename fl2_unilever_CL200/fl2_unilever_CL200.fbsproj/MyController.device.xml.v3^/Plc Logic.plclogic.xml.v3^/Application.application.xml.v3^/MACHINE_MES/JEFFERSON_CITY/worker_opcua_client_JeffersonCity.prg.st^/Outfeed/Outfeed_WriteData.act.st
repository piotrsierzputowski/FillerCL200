__METADATA__
{
  "v3Meta": {
    "objectGuid": "0236cfba-5c77-4c14-be95-f257accf1120",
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
	Outfeed.varWrite[i+1].varType := VAR_DINT;
	Outfeed.varWrite[i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_Outfeed_Dint[', DINT_TO_STRING(i)),']');
	Outfeed.varWrite[i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_Outfeed_Dint[i]);
	Outfeed.varWrite[i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_Outfeed_Dint[i]);
END_FOR

FOR i:=0 TO MAX_REAL_WRITE_1 DO
	Outfeed.varWrite[MAX_DINT_WRITE+i+1].varType := VAR_REAL;
	Outfeed.varWrite[MAX_DINT_WRITE+i+1].varIdentifier := Standard.CONCAT(Standard.CONCAT('Application.GVL_MachineMES.Supervisor_To_Outfeed_Real[', DINT_TO_STRING(i)),']');
	Outfeed.varWrite[MAX_DINT_WRITE+i+1].varAdr := ADR(GVL_MachineMES.Supervisor_To_Outfeed_Real[i]);
	Outfeed.varWrite[MAX_DINT_WRITE+i+1].varSize := SIZEOF(GVL_MachineMES.Supervisor_To_Outfeed_Real[i]);
END_FOR
