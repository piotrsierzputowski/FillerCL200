__METADATA__
{
  "v3Meta": {
    "objectGuid": "62608fe9-18c1-45c9-bad8-372784a53a14",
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
PROGRAM CALC_TIME_TO_END_ALL
(*
	Purpose     : Measures elapsed cycle time with a timer and returns the remaining time to the end of the set cycle time (clamped at zero).
	Called from : WORK_TANK_AUTO
*)
VAR
	g_REAL_CycleTimeInit: REAL;
	g_REAL_ActCycleTime: REAL;
	g_REAL_ActToEnd_CycleTime: REAL;
	g_TIME_ActToEnd_CycleTime: TIME;
	g_DINT_Act_CycleTime: DINT;
	TON_MeasureCycleTimeN: TON;
END_VAR
VAR_INPUT
	START: BOOL;
	g_TIME_CycleTime: TIME;
END_VAR	
VAR_IN_OUT
	g_TIME_CycleTime_Act: TIME;
END_VAR
__IMPLEMENTATION__
IF START THEN
	TON_MeasureCycleTimeN(IN:= START, PT:= T#10H, Q=> , ET=> g_TIME_CycleTime_Act);	

	g_REAL_CycleTimeInit:= TIME_TO_REAL (g_TIME_CycleTime);
	g_REAL_ActCycleTime:= TIME_TO_REAL (g_TIME_CycleTime_Act);
	g_REAL_ActToEnd_CycleTime:= g_REAL_CycleTimeInit - g_REAL_ActCycleTime;
	g_TIME_ActToEnd_CycleTime:= REAL_TO_TIME (g_REAL_ActToEnd_CycleTime);
	g_DINT_Act_CycleTime:= TIME_TO_DINT (g_TIME_ActToEnd_CycleTime);
	IF (g_DINT_Act_CycleTime>=0) THEN
		g_TIME_CycleTime_Act:= DINT_TO_TIME (g_DINT_Act_CycleTime);
	ELSE
		g_TIME_CycleTime_Act:= T#0S;
	END_IF
ELSE
	g_TIME_CycleTime_Act:= T#0S;
	TON_MeasureCycleTimeN(IN:= FALSE, PT:= T#10H, Q=> , ET=> g_TIME_CycleTime_Act);
END_IF

