__METADATA__
{
  "v3Meta": {
    "objectGuid": "77e7d6e6-dbee-4231-a8f3-b350ab24c190",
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
// Digital twin: PLCO.MC_Power with the same interface. twin_xSimAxes = FALSE: the PLCopen block runs unchanged.
// twin_xSimAxes = TRUE: the command runs on the axis model twin_aAx (worker_twinAxes).
FUNCTION_BLOCK TW_MC_Power
VAR_INPUT
	Axis			: DAL.MOIN.IF_Axis;
	Enable	: BOOL;
END_VAR
VAR_OUTPUT
	Status	: BOOL;
	Error	: BOOL;
	ErrorId	: PLCO.ET_Result;
END_VAR
VAR
	fb			: PLCO.MC_Power;
	i			: INT;
	xExecOld	: BOOL;
	udId		: UDINT;
	xStart		: BOOL;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i = 0 THEN
	fb(Axis:= Axis, Enable:= Enable);
	Status:= fb.Status;
	Error:= fb.Error;
	ErrorId:= fb.ErrorId;
ELSE
	IF Enable <> xExecOld THEN
		twin_aAx[i].xPowered:= Enable;
		IF NOT Enable THEN	// power off aborts the running command
			twin_aAx[i].udCmd:= twin_aAx[i].udCmd + 1;
			twin_aAx[i].iMode:= 0;
			twin_aAx[i].lrVel:= 0;
		END_IF
	END_IF
	xExecOld:= Enable;
	Status:= Enable AND twin_aAx[i].xPowered;
	Error:= FALSE;
	ErrorId:= fb.ErrorId;
END_IF
