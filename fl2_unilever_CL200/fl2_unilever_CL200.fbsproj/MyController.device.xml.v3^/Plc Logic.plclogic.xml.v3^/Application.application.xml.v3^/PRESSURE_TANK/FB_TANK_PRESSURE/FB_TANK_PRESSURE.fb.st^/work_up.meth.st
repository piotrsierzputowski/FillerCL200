__METADATA__
{
  "v3Meta": {
    "objectGuid": "47ebbb24-c704-4fc9-8495-6452d9c45def",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD work_up
VAR_INPUT
END_VAR
__IMPLEMENTATION__
rDiff:= rSetPressure - rPressureValue;


CASE distep_up OF
0:
IF xStart AND (NOT xMaxPressureExceeded) THEN
	distep_up := 10;
END_IF

10:
IF rDiff > param.rPressureHysteresisLowForUp THEN
	distep_up := 20;
(*ELSIF rDiff > 0.01 THEN
	distep_up := 20;*) 
ELSIF xMaxPressureExceeded THEN
	state.xPressureIncreaseValve := FALSE;
	distep_up:=0;
ELSIF (NOT xStart) THEN
	state.xPressureIncreaseValve := FALSE;
	distep_up:=0;
END_IF

20:

timPressureFeedOpen:=param.timAirFeedingValveOpen;
timPressureFeedClose:=param.timAirFeedingValveClose;
IF rDiff > 1 THEN
	timPressureFeedOpen:= param.timAirFeedingValveOpen*30;//*10;
ELSIF rDiff > 0.4 THEN
	//timPressureFeedOpen:= param.timAirFeedingValveOpen*6;
	timPressureFeedOpen:= param.timAirFeedingValveOpen*15;//*8;
ELSIF rDiff > 0.1 THEN
	//timPressureFeedOpen:= param.timAirFeedingValveOpen*3;
	timPressureFeedOpen:= param.timAirFeedingValveOpen*4;
ELSIF rDiff > 0.05 THEN
	timPressureFeedOpen:= param.timAirFeedingValveOpen*3;
END_IF

TON_PressureFeedOpen(IN:=FALSE);
TON_PressureFeedClose(IN:=FALSE);
IF (NOT TON_PressureFeedOpen.Q) AND ( NOT TON_PressureFeedClose.Q) THEN
	distep_up:=30;
ELSIF xMaxPressureExceeded THEN
	state.xPressureIncreaseValve := FALSE;
	distep_up:=0;
ELSIF (NOT xStart) THEN
	state.xPressureIncreaseValve := FALSE;
	distep_up:=0;	
END_IF


30:
IF enable THEN
	state.xPressureIncreaseValve := TRUE;
	TON_PressureFeedOpen(IN:= TRUE, pt:=timPressureFeedOpen);
	IF TON_PressureFeedOpen.Q THEN
		state.xPressureIncreaseValve:= FALSE;
		distep_up:= 40;
	ELSIF xMaxPressureExceeded THEN
		state.xPressureIncreaseValve := FALSE;
		distep_up:= 0;
	ELSIF rPressureValue >= rSetPressure THEN
		state.xPressureIncreaseValve:= FALSE;
		distep_up:= 40;
	ELSIF (rPressureValue >= (rSetPressure - param.rPressureHysteresisHighForUp/2)) AND (rPressureValue < 0.3) THEN
		state.xPressureIncreaseValve:= FALSE;
		distep_up:= 40;
	ELSIF (NOT xStart) THEN
		state.xPressureIncreaseValve := FALSE;
		distep_up:= 0;
	END_IF
ELSE
	state.xPressureIncreaseValve := FALSE;
	distep_up:= 0;
END_IF
	
40:
TON_PressureFeedClose(IN:=TRUE, PT:=timPressureFeedClose);
IF TON_PressureFeedClose.Q THEN
	distep_up:= 10;
ELSIF xMaxPressureExceeded THEN
	state.xPressureIncreaseValve := FALSE;
	distep_up:=0;
ELSIF (NOT xStart) THEN
	state.xPressureIncreaseValve := FALSE;
	distep_up:=0;
END_IF






END_CASE
