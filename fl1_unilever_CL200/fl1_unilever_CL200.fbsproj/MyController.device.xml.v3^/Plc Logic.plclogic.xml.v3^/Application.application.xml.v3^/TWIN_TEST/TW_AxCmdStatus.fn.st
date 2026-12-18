__METADATA__
{
  "v3Meta": {
    "objectGuid": "64b5ee40-7ae2-460f-846c-fa8b59b9f248",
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
// Digital twin: PLCopen outputs of a motion block from the state of its command on axis model i.
// Done / CommandAborted / Error stay while Execute is TRUE; with Execute FALSE they show for one call.
FUNCTION TW_AxCmdStatus : BOOL
VAR_INPUT
	i				: INT;
	Execute			: BOOL;
	xStarted		: BOOL;		// the command was started in this call
END_VAR
VAR_IN_OUT
	udId			: UDINT;	// command id of the block (0: none running)
	Done			: BOOL;
	Busy			: BOOL;
	CommandAborted	: BOOL;
	Error			: BOOL;
END_VAR
VAR
	xSet			: BOOL;
END_VAR
__IMPLEMENTATION__
xSet:= FALSE;
IF xStarted THEN
	Done:= FALSE;
	CommandAborted:= FALSE;
	Error:= (udId = 0);		// axis not powered
	xSet:= Error;
END_IF
IF udId <> 0 THEN
	IF twin_aAx[i].udCmd <> udId THEN
		CommandAborted:= TRUE;
		udId:= 0;
		xSet:= TRUE;
	ELSIF twin_aAx[i].xDone THEN
		Done:= TRUE;
		udId:= 0;
		xSet:= TRUE;
	ELSIF NOT twin_aAx[i].xPowered THEN
		Error:= TRUE;
		udId:= 0;
		xSet:= TRUE;
	END_IF
END_IF
Busy:= (udId <> 0);
IF (NOT Execute) AND (NOT xSet) AND (NOT Busy) THEN
	Done:= FALSE;
	CommandAborted:= FALSE;
	Error:= FALSE;
END_IF
TW_AxCmdStatus:= Busy;
