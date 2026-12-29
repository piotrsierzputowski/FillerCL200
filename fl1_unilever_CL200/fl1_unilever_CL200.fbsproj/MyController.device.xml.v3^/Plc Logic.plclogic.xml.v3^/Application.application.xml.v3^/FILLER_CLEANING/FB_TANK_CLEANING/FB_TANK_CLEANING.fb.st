__METADATA__
{
  "v3Meta": {
    "objectGuid": "c82f59ef-cc7f-491e-9d7b-db11085fcbf3",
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
FUNCTION_BLOCK FB_TANK_CLEANING
VAR_INPUT
	volumeMeasureBuffertank	: REAL;
	rSetPressure			: REAL;
	xAlarm					: BOOL;
	iNrNozzlesInMachine     : INT;
	param					: TANK_CLEANING_PARAM;
	CIP_input				: CIP_IN;
	StageEnd				: BOOL;
END_VAR
VAR_IN_OUT
	vA_V1_MainInletValve			: FB_ACTUATOR;
	vD_V6_tankInletDrain			: FB_ACTUATOR;	
	vE_inletDrainValve			: FB_ACTUATOR;
	vF_V4_TankDrainValve			: FB_ACTUATOR;
	vJ1_V10_collectorDrainValve		: FB_ACTUATOR;
	vJ2_V11_collectorDrainValve		: FB_ACTUATOR;
	vK_V9_cleaningValve			: FB_ACTUATOR;
	vT_V2_CIPValve					: FB_ACTUATOR;
	vN_V25_ManifoldValve		: FB_ACTUATOR;
	
	tankPressure			: TANK_PRESSURE;
	nozzles					: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	CIP_output				: CIP_OUT;
END_VAR
VAR_OUTPUT
	state					: TANK_CLEANING_STATE;	
END_VAR
VAR
	distep_FB_TankCleaning	: E_TankCleaningStep:= E_TankCleaningStep.IDLE;
	
	xStartTankCleaning		: BOOL;
	xCheckTankEmpty			: BOOL;
	xTankEmpty				: BOOL;
	
	TON_VentingValveCleaning : TON;
	TON_VentingValveCleaningDelay : TON;
	TON_EmptyingTank		 : TON;
	TON_Sprayball		 	 : TON;
	TON_SprayballBreak		 : TON;
	TON_CheckTankEmpty		 : TON;
	
	timSprayballDuration	: TIME;
	timSprayballBreakDuration	: TIME;
	timAirReleaseValveDuration	: TIME;
	timWaitAfterEmptying		: TIME;
	
	idx						: INT;
	iActSprayballCycle		: INT;
END_VAR
VAR CONSTANT	// FIL-19
	TANK_EMPTY_LEVEL		: REAL := 10.0;		// tank level at or below this = empty
	timVentingValveCleaning	: TIME := T#100MS;	// SPRAY_VENTING_VALVE
	TIM_SPRAY_I_STOP		: TIME := T#200MS;
	TIM_SPRAY_K_STOP		: TIME := T#100MS;
	TIM_SPRAY_H_STOP		: TIME := T#1S;
	TIM_K_PULSE				: TIME := T#400MS;	// SPRAYBALLS_CLEAN: K open pulse
	TIM_INLET_VALVE			: TIME := T#1S;		// after the opening of D / A
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timWaitAfterEmptying			:= REAL_TO_TIME (param.timeAfterEmptying * 1000);
timSprayballDuration		:= REAL_TO_TIME (param.sprayballDuration * 1000);
timSprayballBreakDuration	:= REAL_TO_TIME (param.sprayballBreakDuration * 1000);
timAirReleaseValveDuration	:= REAL_TO_TIME (param.airReleaseValveDuration * 1000);

(* ################################################################################################################################ *)
state.drain:= vF_V4_TankDrainValve.state.out;
state.distep:= distep_FB_TankCleaning;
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
workTankCleaning ();

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
