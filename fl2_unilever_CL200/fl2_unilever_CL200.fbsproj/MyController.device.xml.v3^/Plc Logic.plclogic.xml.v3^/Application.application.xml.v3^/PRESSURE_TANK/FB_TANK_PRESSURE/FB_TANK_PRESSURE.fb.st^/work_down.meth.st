__METADATA__
{
  "v3Meta": {
    "objectGuid": "80762a3c-a814-4f36-8740-0f3c582b5018",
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
METHOD PRIVATE work_down
VAR_INPUT
END_VAR

VAR
	
END_VAR
__IMPLEMENTATION__


TON_PID_downReset(IN:=xPID_downReset,PT:=T#500MS);
IF TON_PID_downReset.Q THEN
	xPID_downReset:=FALSE;
END_IF



PID_down(
	ACTUAL:= rPressureValue, 
	SET_POINT:= rSetPressure, 
	KP:= rDownKp ,
	TN:= rDownTi ,
	TV:=rDownTd , 
	Y_MANUAL:= rDownManual, 
	Y_OFFSET:= 32767,
	Y_MIN:= rDownYMin,
	Y_MAX:= rDownYMax, 
	MANUAL:= xDownManual, 
	RESET:= xPID_downReset, 
	Y=> rDownCV, 
	LIMITS_ACTIVE=> , 
	OVERFLOW=> );

TON_CheckInc(IN:= (NOT state.xPressureIncreaseValve), PT:= T#1S, Q=> , ET=> );	
	
IF rPressureValue < 0.3 THEN
	IF (NOT state.xPressureIncreaseValve) AND TON_CheckInc.Q THEN
		state.iAdjValvePressureRelease:= REAL_TO_INT(rDownCV* 0.9);
	ELSE
		state.iAdjValvePressureRelease:= REAL_TO_INT(rDownCV);	
	END_IF
ELSE
	state.iAdjValvePressureRelease:= REAL_TO_INT(rDownCV);
END_IF 	


CASE distep_down OF
0:
IF xStart AND (NOT xMaxPressureExceeded) THEN
	distep_down := 10;	
ELSIF (NOT xStart) THEN
	xDownManual:=TRUE;
END_IF

10:
IF rDiff < -1 * param.rPressureHysteresisHighForUp THEN
	xDownManual:=FALSE;
ELSE
	xDownManual:= TRUE;
	rDownManual:= rDownYMax;
END_IF

IF xMaxPressureExceeded THEN
	distep_down:=0;
	xDownManual:= TRUE;
	rDownManual:= rDownYMin;
	IF xReleasePressureFlag THEN
		rDownManual:=rDownYMin;
		xReleasePressureFlag:=FALSE;
	END_IF
END_IF

IF (NOT xStart) THEN// OR xMaxPressureExceeded THEN
	distep_down:=0;	
	xDownManual:= TRUE;
	rDownManual:= rDownYMax;
	IF xReleasePressureFlag THEN
		rDownManual:=rDownYMin;
		xReleasePressureFlag:=FALSE;		
	END_IF

END_IF

END_CASE
