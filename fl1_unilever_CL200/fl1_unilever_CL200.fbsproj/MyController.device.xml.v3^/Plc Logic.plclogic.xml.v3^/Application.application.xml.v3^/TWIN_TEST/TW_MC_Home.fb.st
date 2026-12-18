__METADATA__
{
  "v3Meta": {
    "objectGuid": "17c15107-6093-447f-b6ce-d4760eeda954",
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
// Digital twin: PLCO.MC_Home with the same interface. twin_xSimAxes = FALSE: the PLCopen block runs unchanged.
// twin_xSimAxes = TRUE: the command runs on the axis model twin_aAx (worker_twinAxes).
FUNCTION_BLOCK TW_MC_Home
VAR_INPUT
	Axis			: DAL.MOIN.IF_Axis;
	Execute	: BOOL;
	Position	: LREAL;
END_VAR
VAR_OUTPUT
	Done	: BOOL;
	Busy	: BOOL;
	Active	: BOOL;
	CommandAborted	: BOOL;
	Error	: BOOL;
	ErrorId	: PLCO.ET_Result;
END_VAR
VAR
	fb			: PLCO.MC_Home;
	i			: INT;
	xExecOld	: BOOL;
	udId		: UDINT;
	xStart		: BOOL;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i = 0 THEN
	fb(Axis:= Axis, Execute:= Execute, Position:= Position);
	Done:= fb.Done;
	Busy:= fb.Busy;
	Active:= fb.Active;
	CommandAborted:= fb.CommandAborted;
	Error:= fb.Error;
	ErrorId:= fb.ErrorId;
ELSE
	xStart:= Execute AND NOT xExecOld;
	IF xStart THEN	// the axis stands lrHomeStart away from its home sensor and travels to it; there it gets Position
		twin_aAx[i].lrRaw:= Position + twin_aAx[i].lrHomeStart;
		udId:= TW_AxStart(i:= i, iMode:= 4, lrTarget:= Position, lrVel:= twin_aAx[i].lrHomeVel, lrAcc:= 10 * twin_aAx[i].lrHomeVel, lrDec:= 10 * twin_aAx[i].lrHomeVel);
		IF udId <> 0 THEN
			twin_aAx[i].iHomeStep:= 20;
		END_IF
	END_IF
	xExecOld:= Execute;
	TW_AxCmdStatus(i:= i, Execute:= Execute, xStarted:= xStart, udId:= udId, Done:= Done, Busy:= Busy, CommandAborted:= CommandAborted, Error:= Error);
	IF Done THEN
		twin_aAx[i].iHomeStep:= 30;
	ELSIF CommandAborted OR Error THEN
		twin_aAx[i].iHomeStep:= 0;
	END_IF
	Active:= Busy;
	ErrorId:= fb.ErrorId;
END_IF
