__METADATA__
{
  "v3Meta": {
    "objectGuid": "1f16b5cd-8091-41c3-845a-3757d4348fb0",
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
// Digital twin: PLCO.MC_MoveAbsolute with the same interface. twin_xSimAxes = FALSE: the PLCopen block runs unchanged.
// twin_xSimAxes = TRUE: the command runs on the axis model twin_aAx (worker_twinAxes).
FUNCTION_BLOCK TW_MC_MoveAbsolute
VAR_INPUT
	Axis			: DAL.MOIN.IF_Axis;
	Execute	: BOOL;
	Position	: LREAL;
	Velocity	: LREAL;
	Acceleration	: LREAL;
	Deceleration	: LREAL;
	Jerk	: LREAL;
	Direction	: PLCO.MC_Direction;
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
	fb			: PLCO.MC_MoveAbsolute;
	i			: INT;
	xExecOld	: BOOL;
	udId		: UDINT;
	xStart		: BOOL;
	lrD			: LREAL;
	lrM			: LREAL;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i = 0 THEN
	fb(Axis:= Axis, Execute:= Execute, Position:= Position, Velocity:= Velocity, Acceleration:= Acceleration, Deceleration:= Deceleration, Jerk:= Jerk, Direction:= Direction, BufferMode:= BufferMode);
	Done:= fb.Done;
	Busy:= fb.Busy;
	Active:= fb.Active;
	CommandAborted:= fb.CommandAborted;
	Error:= fb.Error;
	ErrorId:= fb.ErrorId;
ELSE
	xStart:= Execute AND NOT xExecOld;
	IF xStart THEN
		lrD:= Position - twin_aAx[i].lrRaw;
		IF twin_aAx[i].lrModulo > 0 THEN	// modulo axis: way to the target position in the period, by Direction
			lrM:= twin_aAx[i].lrModulo;
			lrD:= Position - twin_aAx[i].lrPos;
			WHILE lrD >= lrM DO lrD:= lrD - lrM; END_WHILE
			WHILE lrD <= -lrM DO lrD:= lrD + lrM; END_WHILE
			IF Direction = PLCO.MC_Direction.PositiveDirection THEN
				IF lrD < 0 THEN lrD:= lrD + lrM; END_IF
			ELSIF Direction = PLCO.MC_Direction.NegativeDirection THEN
				IF lrD > 0 THEN lrD:= lrD - lrM; END_IF
			ELSE
				IF lrD > lrM / 2 THEN lrD:= lrD - lrM; ELSIF lrD < -lrM / 2 THEN lrD:= lrD + lrM; END_IF
			END_IF
		END_IF
		udId:= TW_AxStart(i:= i, iMode:= 1, lrTarget:= twin_aAx[i].lrRaw + lrD, lrVel:= Velocity, lrAcc:= Acceleration, lrDec:= Deceleration);
	END_IF
	xExecOld:= Execute;
	TW_AxCmdStatus(i:= i, Execute:= Execute, xStarted:= xStart, udId:= udId, Done:= Done, Busy:= Busy, CommandAborted:= CommandAborted, Error:= Error);
	Active:= Busy;
	ErrorId:= fb.ErrorId;
END_IF
