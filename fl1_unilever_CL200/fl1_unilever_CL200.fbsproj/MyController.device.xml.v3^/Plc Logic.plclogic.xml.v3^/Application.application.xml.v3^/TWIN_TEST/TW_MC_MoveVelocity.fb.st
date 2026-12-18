__METADATA__
{
  "v3Meta": {
    "objectGuid": "05370483-c145-4e83-9989-06dcede2b3b0",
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
// Digital twin: PLCO.MC_MoveVelocity with the same interface. twin_xSimAxes = FALSE: the PLCopen block runs unchanged.
// twin_xSimAxes = TRUE: the command runs on the axis model twin_aAx (worker_twinAxes).
FUNCTION_BLOCK TW_MC_MoveVelocity
VAR_INPUT
	Axis			: DAL.MOIN.IF_Axis;
	Execute	: BOOL;
	Velocity	: LREAL;
	Acceleration	: LREAL;
	Jerk	: LREAL;
	Direction	: PLCO.MC_Direction;
	BufferMode	: PLCO.MC_Buffer_Mode;
	OperationMode	: PLCO.MC_OperationMode;
END_VAR
VAR_OUTPUT
	InVelocity	: BOOL;
	Busy	: BOOL;
	Active	: BOOL;
	CommandAborted	: BOOL;
	Error	: BOOL;
	ErrorId	: PLCO.ET_Result;
END_VAR
VAR
	fb			: PLCO.MC_MoveVelocity;
	i			: INT;
	xExecOld	: BOOL;
	udId		: UDINT;
	xStart		: BOOL;
	lrV			: LREAL;
	xDone		: BOOL;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i = 0 THEN
	fb(Axis:= Axis, Execute:= Execute, Velocity:= Velocity, Acceleration:= Acceleration, Jerk:= Jerk, Direction:= Direction, BufferMode:= BufferMode, OperationMode:= OperationMode);
	InVelocity:= fb.InVelocity;
	Busy:= fb.Busy;
	Active:= fb.Active;
	CommandAborted:= fb.CommandAborted;
	Error:= fb.Error;
	ErrorId:= fb.ErrorId;
ELSE
	xStart:= Execute AND NOT xExecOld;
	IF xStart THEN
		IF Direction = PLCO.MC_Direction.NegativeDirection THEN
			lrV:= -ABS(Velocity);
		ELSE
			lrV:= ABS(Velocity);
		END_IF
		udId:= TW_AxStart(i:= i, iMode:= 2, lrTarget:= 0, lrVel:= lrV, lrAcc:= Acceleration, lrDec:= Acceleration);
	END_IF
	xExecOld:= Execute;
	TW_AxCmdStatus(i:= i, Execute:= Execute, xStarted:= xStart, udId:= udId, Done:= xDone, Busy:= Busy, CommandAborted:= CommandAborted, Error:= Error);
	Active:= Busy;
	InVelocity:= Busy AND (ABS(twin_aAx[i].lrVel - lrV) < 0.001 * ABS(lrV) + 0.0001);
	ErrorId:= fb.ErrorId;
END_IF
