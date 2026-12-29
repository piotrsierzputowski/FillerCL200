__METADATA__
{
  "v3Meta": {
    "objectGuid": "f9e20101-341f-44b4-b92e-86d8538c2e07",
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
FUNCTION_BLOCK FB_BLOW_NOZZLES
VAR_INPUT
	volumeMeasureBuffertank	: REAL;
	rSetPressure			: REAL;
	xAlarm					: BOOL;
	iNrNozzlesInMachine     : INT;
	param					: BLOW_NOZZLES_PARAM;
	CIP_input				: CIP_IN;
END_VAR
VAR_IN_OUT
	vA_V1_MainInletValve			: FB_ACTUATOR;
	vD_V6_inletDrainValve		: FB_ACTUATOR;	
	vF_V4_TankDrainValve		: FB_ACTUATOR;
	vT_V2_CIPValve				: FB_ACTUATOR;
	vJ1_V10_collectorDrainValve	: FB_ACTUATOR;
	vJ2_V11_collectorDrainValve	: FB_ACTUATOR;
	vK_V9_cleaningValve		: FB_ACTUATOR;
	vN_V25_ManifoldValve		: FB_ACTUATOR;
	vO_V26_ManifoldValve			: FB_ACTUATOR;
	vP_V27_ManifoldValve			: FB_ACTUATOR;
	vR_V28_ManifoldValve			: FB_ACTUATOR;
	vS_V29_ManifoldValve			: FB_ACTUATOR;
	
	tankPressure			: TANK_PRESSURE;
	nozzles					: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	CIP_output				: CIP_OUT;
END_VAR
VAR_OUTPUT
	state					: BLOW_NOZZLES_STATE;	
END_VAR
VAR
	distep_FB_NozzlesBlowing	: E_NozzlesBlowingStep:= E_NozzlesBlowingStep.IDLE;
	
	xStartNozzlesBlowing	: BOOL;
	xCheckTankEmpty			: BOOL;
	xTankEmpty				: BOOL;
	
	TON_EmptyingTank		: TON;
	TON_NozzleOpen			: TON;
	TON_TankBlow			: TON;
	TON_ManifoldBlow		: TON;
	TON_CheckTankEmpty		: TON;
	TON_InletBlow			: TON;
	
	timWaitAfterEmptying		: TIME;
	timNozzlesOpen			: TIME;
	timTankBlowOpen			: TIME;
	timTankBlowClose		: TIME;
	timManifoldBlow			: TIME;
	timInletBlow			: TIME := T#30S;	// blowing through T, D before the tank blowing by F

	idx						: INT;
	iActBlowCycle			: INT;
	iActOpenNozzle			: INT;
	
	TON_PressureRelease		: TON;
	inx						: INT;
END_VAR
VAR CONSTANT	// FIL-19
	TANK_EMPTY_LEVEL		: REAL := 5.0;		// tank level at or below this = empty
	TIM_FINAL_WAIT			: TIME := T#15S;
	TIM_END_WAIT			: TIME := T#5S;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timWaitAfterEmptying			:= REAL_TO_TIME (param.timeAfterEmptying * 1000);
timNozzlesOpen				:= REAL_TO_TIME (param.timeNozzlesOpen * 1000);
timTankBlowOpen				:= REAL_TO_TIME (param.timeTankBlowOpen * 1000);
timTankBlowClose			:= REAL_TO_TIME (param.timeTankBlowClose * 1000);
timManifoldBlow				:= REAL_TO_TIME (param.timeManifoldBlow * 1000);

(* ################################################################################################################################ *)
state.drain:= vF_V4_TankDrainValve.state.out;
state.distep:= distep_FB_NozzlesBlowing;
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
workNozzlesBlowing ();

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
