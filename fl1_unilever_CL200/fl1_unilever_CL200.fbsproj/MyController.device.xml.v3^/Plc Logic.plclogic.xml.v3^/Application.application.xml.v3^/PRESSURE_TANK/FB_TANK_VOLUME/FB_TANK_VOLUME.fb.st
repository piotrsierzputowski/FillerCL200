__METADATA__
{
  "v3Meta": {
    "objectGuid": "244a7052-4c1d-4340-b6f7-98869acaf476",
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
FUNCTION_BLOCK FB_TANK_VOLUME
VAR_INPUT
	volumeMeasureBuffertank		: REAL;
	pressureMeasureBuffertank	: REAL;
	xFeedingBySprayball			: BOOL;
	xEndCycleMode				: BOOL;
	xAlarm						: BOOL;

	param						: TANK_VOLUME_PARAM;
END_VAR
VAR_IN_OUT
	prodFeeding					: FB_ACTUATOR;
	sprayball					: FB_ACTUATOR;
	sprayball2					: FB_ACTUATOR;
END_VAR
VAR_OUTPUT
	state						: TANK_VOLUME_STATE;	
END_VAR
VAR
	queLowLevel					: FB_QUE;
	xLowLevel					: BOOL;

	queMinLevel					: FB_QUE;
	xMinLevel					: BOOL;

	distep_FB_TankVolume		: DINT:= 0;
	
	
	distep_TimeWork 			: DINT:= 0;
	TON_PumpOn					: TON;
	timeMaxWorkPump				: TIME;
	
	xTankRunAuto				: BOOL;
	xTankRunClean				: BOOL;
	xTankRunVenting				: BOOL;
	xTankRunRinsing				: BOOL;
	xTankRunRefillInLoop		: BOOL;
	
	TON_DelayPumpOn				: TON;
	timDelayPumpOn				: TIME;
	TON_DelayValveOff			: TON;
	timDelayValveOff			: TIME;
	
	xRunPause					: BOOL;
	currentStep					: DINT;
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
state.running 			:= xTankRunAuto OR xTankRunClean OR xTankRunRefillInLoop OR xTankRunVenting OR xTankRunRinsing;
state.tankRunWork		:= state.running;
state.tankRunPause		:= state.running;
state.alarm				:= xAlarm;

(* ################################################################################################################################ *)
IF (xTankRunRefillInLoop OR xTankRunClean OR xTankRunVenting OR xTankRunRinsing OR xTankRunAuto) THEN
	IF xRunPause THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
		distep_FB_TankVolume:= 2000;
	END_IF
END_IF


(* ################################################################################################################################ *)
timDelayPumpOn		:= REAL_TO_TIME (param.delayPumpOn * 1000);
timDelayValveOff	:= REAL_TO_TIME (param.delayValveOff * 1000);

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
IF (volumeMeasureBuffertank < param.setPoingLowLevel) THEN
	xLowLevel:= TRUE;
ELSE
	xLowLevel:= FALSE;
END_IF

queLowLevel(
	sensor:= xLowLevel, 
	rTimeOn:= 1, 
	rTimeOff:= 1, 
	xDisable:= FALSE, 
	out=> );

state.tankLowLevel:= NOT (queLowLevel.out);
state.tankActlevel:= volumeMeasureBuffertank;
state.tankActPressure:= pressureMeasureBuffertank;

(* ################################################################################################################################ *)
IF (volumeMeasureBuffertank < param.setPointMIN) THEN
	xMinLevel:= TRUE;
ELSE
	xMinLevel:= FALSE;
END_IF

queMinLevel(
	sensor:= xMinLevel, 
	rTimeOn:= 1, 
	rTimeOff:= 1, 
	xDisable:= FALSE, 
	out=> );

state.tankMinLevel:= NOT (queMinLevel.out);
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(*IF (pressureMeasureBuffertank < (param.setPressure + (3 * param.setPressureHistHigh))) AND 
	(pressureMeasureBuffertank > (param.setPressure - (3 * param.setPressureHistLow))) THEN
	state.tankPressureOK:= TRUE;
ELSE
	state.tankPressureOK:= FALSE;	
END_IF*)

IF (pressureMeasureBuffertank < (param.setPressure + 10)) AND 
	(pressureMeasureBuffertank > (param.setPressure - 10)) THEN
	state.tankPressureOK:= TRUE;
ELSE
	state.tankPressureOK:= FALSE;	
END_IF	

	
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
IF (volumeMeasureBuffertank <= param.zeroLevel)  THEN
	state.tankEmpty:= TRUE;
ELSE
	state.tankEmpty:= FALSE;
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
state.outSprayBall		:= sprayball.state.out OR sprayball2.state.out;
state.outProductFeeding	:= prodFeeding.state.out;

state.distep_FB_TankVolume:= distep_FB_TankVolume;
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
//manWork ();
autoWork ();
pumpTimeWork ();

(* ################################################################################################################################ *)

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
