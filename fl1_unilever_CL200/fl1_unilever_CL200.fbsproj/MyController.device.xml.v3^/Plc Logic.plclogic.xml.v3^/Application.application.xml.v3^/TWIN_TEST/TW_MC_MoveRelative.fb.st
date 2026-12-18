__METADATA__
{
  "v3Meta": {
    "objectGuid": "d3f8d133-a9df-4744-9e4c-fe5bd2d0f2ab",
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
// Digital twin: PLCO.MC_MoveRelative with the same interface. twin_xSimAxes = FALSE: the PLCopen block runs unchanged.
// twin_xSimAxes = TRUE: the command runs on the axis model twin_aAx (worker_twinAxes).
FUNCTION_BLOCK TW_MC_MoveRelative
VAR_INPUT
	Axis			: DAL.MOIN.IF_Axis;
	Execute	: BOOL;
	Distance	: LREAL;
	Velocity	: LREAL;
	Acceleration	: LREAL;
	Deceleration	: LREAL;
	Jerk	: LREAL;
	BufferMode	: PLCO.MC_Buffer_Mode;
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
	fb			: PLCO.MC_MoveRelative;
	i			: INT;
	xExecOld	: BOOL;
	udId		: UDINT;
	xStart		: BOOL;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i = 0 THEN
	fb(Axis:= Axis, Execute:= Execute, Distance:= Distance, Velocity:= Velocity, Acceleration:= Acceleration, Deceleration:= Deceleration, Jerk:= Jerk, BufferMode:= BufferMode);
	Done:= fb.Done;
	Busy:= fb.Busy;
	Active:= fb.Active;
	CommandAborted:= fb.CommandAborted;
	Error:= fb.Error;
	ErrorId:= fb.ErrorId;
ELSE
	xStart:= Execute AND NOT xExecOld;
	IF xStart THEN
		udId:= TW_AxStart(i:= i, iMode:= 1, lrTarget:= twin_aAx[i].lrRaw + Distance, lrVel:= Velocity, lrAcc:= Acceleration, lrDec:= Deceleration);
	END_IF
	xExecOld:= Execute;
	TW_AxCmdStatus(i:= i, Execute:= Execute, xStarted:= xStart, udId:= udId, Done:= Done, Busy:= Busy, CommandAborted:= CommandAborted, Error:= Error);
	Active:= Busy;
	ErrorId:= fb.ErrorId;
END_IF
