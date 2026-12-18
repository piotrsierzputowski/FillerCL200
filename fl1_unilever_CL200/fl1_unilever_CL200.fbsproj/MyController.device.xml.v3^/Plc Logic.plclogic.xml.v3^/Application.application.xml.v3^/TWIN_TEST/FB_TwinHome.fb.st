__METADATA__
{
  "v3Meta": {
    "objectGuid": "683894cf-f025-4e98-80c5-96bffb6e9d7d",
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
// Digital twin: homing of an axis in DAL "Simulated working mode" (no drive, so MC_Home cannot run the drive homing).
// The axis is placed at lrStartPos (where the real axis would stand after power-on) and travels to the home sensor at
// lrHomePos, so the visualisation shows the homing move. Called in the motion task next to MC_Home of the axis.
FUNCTION_BLOCK FB_TwinHome
VAR_INPUT
	Execute			: BOOL;
	Axis			: DAL.MOIN.IF_Axis;
	lrStartPos		: LREAL;		// position before homing (e.g. 80 mm below the zero sensor)
	lrHomePos		: LREAL;		// position of the zero sensor
	lrVelocity		: LREAL;		// homing speed [units/s]
END_VAR
VAR_OUTPUT
	Done			: BOOL;
	Busy			: BOOL;
	Error			: BOOL;
	iStep			: INT;
END_VAR
VAR
	fbSetPos		: PLCO.MC_SetPosition;
	fbMove			: PLCO.MC_MoveAbsolute;
	xLast			: BOOL;
END_VAR
__IMPLEMENTATION__
IF NOT Execute THEN
	iStep:= 0;
END_IF

CASE iStep OF
0: // wait for a rising edge of Execute
	IF Execute AND (NOT xLast) THEN
		iStep:= 10;
	END_IF
10: // put the axis where it stands before homing
	IF fbSetPos.Done THEN
		iStep:= 20;
	ELSIF fbSetPos.Error THEN
		iStep:= 99;
	END_IF
20: // travel to the zero sensor
	IF fbMove.Done THEN
		iStep:= 30;
	ELSIF fbMove.Error OR fbMove.CommandAborted THEN
		iStep:= 99;
	END_IF
END_CASE

fbSetPos(Axis:= Axis, Execute:= (iStep = 10), Position:= lrStartPos);
fbMove(Axis:= Axis, Execute:= (iStep = 20), Position:= lrHomePos, Velocity:= lrVelocity, Acceleration:= 1000, Deceleration:= 1000);

Done:= (iStep = 30);
Busy:= (iStep = 10) OR (iStep = 20);
Error:= (iStep = 99);
xLast:= Execute;
