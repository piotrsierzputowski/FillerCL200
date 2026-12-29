__METADATA__
{
  "v3Meta": {
    "objectGuid": "eb85ad2b-1995-4341-94ca-dde8aede1fd6",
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
FUNCTION_BLOCK FB_CLEAN_NOZZLES
VAR_INPUT
	volumeMeasureBuffertank	: REAL;
	rSetPressure			: REAL;
	xAlarm					: BOOL;
	iNrNozzlesInMachine     : INT;
	param					: CLEAN_NOZZLES_PARAM; 
	CIP_input				: CIP_IN;
	StageEnd				: BOOL;
	xEmergencyOk			: BOOL;		// emergency OK: on stop / alarm release the collector pressure (J1, J2 open 10 s)
END_VAR
VAR_IN_OUT
	vA_V1_MainInletValve			: FB_ACTUATOR;
	vD_V6_tankInletDrain		: FB_ACTUATOR;	
	vF_V4_TankDrainValve		: FB_ACTUATOR;
	vE_inletDrainValve			: FB_ACTUATOR;
	vJ1_V10_collectorDrainValve	: FB_ACTUATOR;
	vJ2_V11_collectorDrainValve	: FB_ACTUATOR;
	vK_V9_cleaningValve		: FB_ACTUATOR;
	vN_V25_ManifoldValve		: FB_ACTUATOR;
	vO_V26_ManifoldValve			: FB_ACTUATOR;
	vP_V27_ManifoldValve			: FB_ACTUATOR;
	vR_V28_ManifoldValve			: FB_ACTUATOR;
	vS_V29_ManifoldValve			: FB_ACTUATOR;

	tankPressure			: TANK_PRESSURE;
	tankVolume					: TANK_VOLUME;
	nozzles					: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	CIP_output				: CIP_OUT;
END_VAR
VAR_OUTPUT
	state					: CLEAN_NOZZLES_STATE;	
END_VAR
VAR
	distep_FB_NozzlesCleaning	: E_NozzlesCleaningStep:= E_NozzlesCleaningStep.IDLE;
	
	xStartNozzlesCleaning	: BOOL;
	xCheckTankEmpty			: BOOL;
	xTankEmpty				: BOOL;
	
	TON_EmptyingTank		: TON;
	TON_ManifoldClean		: TON;
	TON_NozzleOpen			: TON;
	TON_NozzleCloseDelay	: TON;
	TON_CheckTankEmpty		: TON;
	TON_CollectorRelease	: TON;
	
	timNozzlesOpen			: TIME;
	timNozzlesDelayClose	: TIME;
	timManifoldCleaning		: TIME;
	
	idx						: INT;
	iActNozzleCleanCycle	: INT;
	iActOpenNozzle			: INT;
	iManifoldSection		: INT;		// manifold section in cleaning: 1 = O, 2 = P, 3 = R, 4 = S
	timManifoldDone			: TIME;		// cleaning time of the section done before a pause (low level)
END_VAR
VAR CONSTANT	// FIL-19
	timWaitAfterEmptying	: TIME := T#5S;
	TANK_EMPTY_LEVEL		: REAL := 5.0;		// tank level at or below this = empty
	TIM_INLET_DRAIN_OPEN	: TIME := T#1S;		// D open before A is closed
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timNozzlesOpen				:= REAL_TO_TIME (param.timeNozzlesOpen * 1000);
timNozzlesDelayClose		:= REAL_TO_TIME (param.timeNozzleDelayClose * 1000);
timManifoldCleaning			:= REAL_TO_TIME (param.timeManifoldCleaning * 1000);

(* ################################################################################################################################ *)
state.drain:= vF_V4_TankDrainValve.state.out;
state.distep:= distep_FB_NozzlesCleaning;
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
IF (volumeMeasureBuffertank <= TANK_EMPTY_LEVEL) THEN
	xCheckTankEmpty:= TRUE;	
ELSE
	xCheckTankEmpty:= FALSE;
END_IF

TON_CheckTankEmpty (IN:= xCheckTankEmpty, PT:= TIM_TANK_EMPTY, Q=> , ET=> );

IF (volumeMeasureBuffertank <= TANK_EMPTY_LEVEL) AND TON_CheckTankEmpty.Q THEN
	xTankEmpty:= TRUE;
ELSE
	xTankEmpty:= FALSE;
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
workNozzlesCleaning ();

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
