__METADATA__
{
  "v3Meta": {
    "objectGuid": "ac366330-f43d-4ee3-815b-a68ebb4ca640",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
// Digital twin: new command on axis model i (aborts the running one). Returns the command id (0: axis not powered).
FUNCTION TW_AxStart : UDINT
VAR_INPUT
	i		: INT;
	iMode	: INT;		// 1 position (lrTarget = raw target), 2 velocity (lrVcmd), 3 stop, 4 homing
	lrTarget: LREAL;
	lrVel	: LREAL;
	lrAcc	: LREAL;
	lrDec	: LREAL;
END_VAR
__IMPLEMENTATION__
TW_AxStart:= 0;
IF (i < 1) OR (i > TW_NAX) THEN
	RETURN;
END_IF
twin_aAx[i].udCmd:= twin_aAx[i].udCmd + 1;
IF twin_aAx[i].udCmd = 0 THEN
	twin_aAx[i].udCmd:= 1;
END_IF
twin_aAx[i].xDone:= FALSE;
IF NOT twin_aAx[i].xPowered THEN
	twin_aAx[i].iMode:= 0;
	RETURN;
END_IF
twin_aAx[i].iMode:= iMode;
twin_aAx[i].lrTarget:= lrTarget;
twin_aAx[i].lrVmax:= ABS(lrVel);
twin_aAx[i].lrVcmd:= lrVel;
twin_aAx[i].lrAcc:= ABS(lrAcc);
twin_aAx[i].lrDec:= ABS(lrDec);
TW_AxStart:= twin_aAx[i].udCmd;
