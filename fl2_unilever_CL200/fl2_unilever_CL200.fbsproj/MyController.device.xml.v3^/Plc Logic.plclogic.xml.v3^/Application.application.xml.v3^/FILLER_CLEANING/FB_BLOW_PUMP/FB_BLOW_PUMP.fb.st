__METADATA__
{
  "v3Meta": {
    "objectGuid": "f390a043-a859-4ef6-ae77-36227c25542f",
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
FUNCTION_BLOCK FB_BLOW_PUMP
VAR_INPUT
	volumeMeasureBuffertank	: REAL;
	rSetPressure			: REAL;
	xAlarm					: BOOL;
	iNrNozzlesInMachine     : INT;
	param					: BLOW_PUMP_PARAM;
END_VAR
VAR_IN_OUT
	vA_MainInletValve			: FB_ACTUATOR;
	vD_tankDirectInput		: FB_ACTUATOR;	
	vF_TankDrainValve		: FB_ACTUATOR;
	//vF1_safetyPumpValve		: FB_ACTUATOR;
	vH_sprayBolls			: FB_ACTUATOR;
	vJ_colectorDrainValve	: FB_ACTUATOR;
	vK_cleaningValve		: FB_ACTUATOR;

	cleaningPump			: ATV;
	tankPressure			: TANK_PRESSURE;
	nozzles					: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
END_VAR
VAR_OUTPUT
	state					: BLOW_PUMP_STATE;	
END_VAR
VAR
	distep_FB_PumpBlowing	: DINT:= 0;
	
	xStartPumpBlowing		: BOOL;
	xCheckTankEmpty			: BOOL;
	xTankEmpty				: BOOL;
	
	TON_PumpBlowing			: TON;
	TON_OverpresureBlowing	: TON;
	TON_CheckTankEmpty		: TON;

	timWaitAfterEmpting		: TIME;
	timPumpBlowing			: TIME;
	timOverpresureBlowing	: TIME;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timWaitAfterEmpting			:= REAL_TO_TIME (param.timeAfterEmptying * 1000);
timPumpBlowing				:= REAL_TO_TIME (param.timePumpBlowing * 1000);
timOverpresureBlowing		:= REAL_TO_TIME (param.timeOverpresureBlowing * 1000);

(* ################################################################################################################################ *)
state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;
state.distep:= distep_FB_PumpBlowing;

(* ################################################################################################################################ *)
IF (volumeMeasureBuffertank <= 0) THEN
	xCheckTankEmpty:= TRUE;	
ELSE
	xCheckTankEmpty:= FALSE;
END_IF

TON_CheckTankEmpty (IN:= xCheckTankEmpty, PT:= T#1S, Q=> , ET=> );

IF (volumeMeasureBuffertank <= 0) AND TON_CheckTankEmpty.Q THEN
	xTankEmpty:= TRUE;
ELSE
	xTankEmpty:= FALSE;
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
workPumpBlowing ();

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
