__METADATA__
{
  "v3Meta": {
    "objectGuid": "9dfa5a82-15ab-453e-8b58-072d1635e95b",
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
FUNCTION_BLOCK FB_CycleTimer
VAR_INPUT
	Start_signal	: BOOL;
	Stop_signal		: BOOL;
	Reset			: BOOL;
END_VAR
VAR_OUTPUT
END_VAR
VAR
	timeLast1	: REAL;
	timeMin1		: REAL;
	timeMax1		: REAL;
	timeAvg1		: REAL;

	cycles		: DINT;
	TimerCentr1	: TON;
	trigerOn		: R_TRIG;
	trigerOff1		: R_TRIG;

END_VAR
__IMPLEMENTATION__
TimerCentr1.PT:=T#30S;
trigerOn(CLK:=Start_signal);
IF trigerOn.Q THEN
	TimerCentr1.IN :=TRUE;
	cycles:= cycles +1;
END_IF

trigerOff1(CLK:=Stop_signal);

IF trigerOff1.Q THEN
	timeLast1:=TIME_TO_REAL(TimerCentr1.ET);
	
	IF timeLast1 < timeMin1 THEN
		timeMin1 := timeLast1;
	END_IF
	IF timeMin1 = 0 THEN
		timeMin1 := timeLast1;
	END_IF
	
	IF timeLast1 > timeMax1 THEN
		timeMax1 := timeLast1;
	END_IF
	
	IF cycles > 0 THEN
		IF cycles = 1 THEN
			timeAvg1:=timeLast1;
		ELSE
			timeAvg1 := (timeAvg1*(cycles-1)+timeLast1)/cycles;
		END_IF
	END_IF
	
	TimerCentr1.IN :=FALSE;
END_IF

TimerCentr1();

IF Reset THEN
	timeLast1:=0;
	timeMin1:=0;
	timeMax1:=0;
	timeAvg1:=0;
	cycles:=0;
END_IF
