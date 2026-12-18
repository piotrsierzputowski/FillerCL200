__METADATA__
{
  "v3Meta": {
    "objectGuid": "4191980f-d5f0-435b-b35e-d87a0b9be9a0",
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
// Digital twin: PLCO.MC_SetPosition with the same interface. twin_xSimAxes = FALSE: the PLCopen block runs unchanged.
// twin_xSimAxes = TRUE: the command runs on the axis model twin_aAx (worker_twinAxes).
FUNCTION_BLOCK TW_MC_SetPosition
VAR_INPUT
	Axis			: DAL.MOIN.IF_Axis;
	Execute	: BOOL;
	Position	: LREAL;
	Relative	: BOOL;
END_VAR
VAR_OUTPUT
	Done	: BOOL;
	Busy	: BOOL;
	Error	: BOOL;
	ErrorId	: PLCO.ET_Result;
END_VAR
VAR
	fb			: PLCO.MC_SetPosition;
	i			: INT;
	xExecOld	: BOOL;
	udId		: UDINT;
	xStart		: BOOL;
	lrD			: LREAL;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i = 0 THEN
	fb(Axis:= Axis, Execute:= Execute, Position:= Position, Relative:= Relative);
	Done:= fb.Done;
	Busy:= fb.Busy;
	Error:= fb.Error;
	ErrorId:= fb.ErrorId;
ELSE
	IF Execute AND NOT xExecOld THEN	// position of the model changes, a running move keeps its way
		IF Relative THEN
			lrD:= Position;
		ELSE
			lrD:= Position - twin_aAx[i].lrRaw;
		END_IF
		twin_aAx[i].lrRaw:= twin_aAx[i].lrRaw + lrD;
		twin_aAx[i].lrTarget:= twin_aAx[i].lrTarget + lrD;
		twin_aAx[i].lrPos:= TW_AxWrap(i:= i, lrRaw:= twin_aAx[i].lrRaw);
	END_IF
	Done:= Execute;
	Busy:= FALSE;
	Error:= FALSE;
	xExecOld:= Execute;
	ErrorId:= fb.ErrorId;
END_IF
