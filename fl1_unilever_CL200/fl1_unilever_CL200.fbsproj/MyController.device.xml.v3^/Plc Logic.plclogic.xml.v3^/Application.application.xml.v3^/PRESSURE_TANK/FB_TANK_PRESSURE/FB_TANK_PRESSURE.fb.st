__METADATA__
{
  "v3Meta": {
    "objectGuid": "fec29039-5e6a-41de-bb96-c3b10f2d1e15",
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
FUNCTION_BLOCK FB_TANK_PRESSURE
VAR_INPUT
	rPressureValue	: REAL;
	xMissingPressureSignal	: BOOL;
	enable			: BOOL;
	param 			: TANK_PRESSURE_PARAM;
END_VAR
VAR_IN_OUT
	
END_VAR
VAR_OUTPUT
	state : TANK_PRESSURE_STATE;
END_VAR
VAR
	xStart	:BOOL;
	distep_up	:DINT := 0;
	PID_up : PID;
	PID_down : PID;
	rUpKp	:REAL:=100;
	rUpTi 	:REAL:=1000000;
	rUpTd	:REAL:=0.001;
	rUpManual	:REAL;
	rUpYMin : REAL := 0;
	rUpYMax : REAL := 200;
	xPID_UpReset : BOOL:=FALSE;
	TON_PID_UpReset: TON;
	xMaxPressureExceeded : BOOL;
	rUpCV :REAL;
	rDiff	:REAL;
	
	rDownKp	:REAL:=2000;//20;
	rDownTi 	:REAL:=0.1;//10;
	rDownTd	:REAL:=1;//0.01;
	rDownManual :REAL;
	xDownManual : BOOL;
	rDownYMin : REAL := 15000;
	rDownYMax : REAL := 32767;
	xPID_downReset : BOOL:=FALSE;
	TON_PID_downReset: TON;
	rDownCV :REAL;
	
	timPressureFeedOpen :TIME:=T#0S;
	timPressureFeedClose :TIME :=T#500MS;
	TON_PressureFeedOpen :TON;
	TON_PressureFeedClose :TON;
	
	tmp: BOOL;
	
	distep_down: DINT;
	rSetPressure: REAL;
	xCleaning :BOOL;
	rSetPressureCleaning :REAL;
	xReleasePressureFlag :BOOL:=FALSE;
	
	TON_CheckInc: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
work_up();
work_down();

(* ###################################################################################################################### *)
state.distep_down:= distep_down;
state.distep_up:= distep_up;
state.rDiff:= rDiff;
state.MaxPressureExceeded:=xMaxPressureExceeded;

(* ###################################################################################################################### *)
IF xCleaning THEN
	rSetPressure:= rSetPressureCleaning;
else
	rSetPressure:= param.rSetPressure;
END_IF

(* ###################################################################################################################### *)
IF (rPressureValue > param.rMaxPressure) OR xMissingPressureSignal THEN
	xMaxPressureExceeded:=TRUE;
ELSE
	xMaxPressureExceeded:=FALSE;
END_IF

(* ###################################################################################################################### *)
state.xPressureValueOk:= ((rPressureValue < rSetPressure + param.rPressureToleranceForWork) AND (rPressureValue > rSetPressure - param.rPressureToleranceForWork ));
state.rPressureValue:= rPressureValue;
state.xStart:= xStart;

(* ###################################################################################################################### *)
IF (rPressureValue >= param.rSafetyValue) THEN
	state.safety:= FALSE;	
ELSE
	state.safety:= TRUE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


(* ###################################################################################################################### *)
