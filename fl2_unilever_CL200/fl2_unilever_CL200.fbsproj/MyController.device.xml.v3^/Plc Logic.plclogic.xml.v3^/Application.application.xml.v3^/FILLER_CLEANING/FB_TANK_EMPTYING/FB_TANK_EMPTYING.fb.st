__METADATA__
{
  "v3Meta": {
    "objectGuid": "8903298d-976f-424f-9d26-71c5789e88de",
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
FUNCTION_BLOCK FB_TANK_EMPTYING
VAR_INPUT
	volumeMeasureBuffertank	: REAL;
	rSetPressure			: REAL;
	xAlarm					: BOOL;
	iNrNozzlesInMachine     : INT;
	draingValveOpen			: BOOL;
	param					: TANK_EMPTYING_PARAM;
	CIP_input				: CIP_IN;
	xEmergencyOk			: BOOL;		// emergency OK: on stop / alarm release the collector pressure (J1, J2 open 10 s)
END_VAR
VAR_IN_OUT
	vA_V1_MainInletValve		: FB_ACTUATOR;	
	vD_V6_inletDrainValve		: FB_ACTUATOR;	
	vF_V4_TankDrainValve		: FB_ACTUATOR;
	vJ1_V10_collectorDrainValve	: FB_ACTUATOR;
	vJ2_V11_collectorDrainValve	: FB_ACTUATOR;
	vK_V9_cleaningValve		: FB_ACTUATOR;
	vE_inletDrainValve		: FB_ACTUATOR;
	vN_V25_ManifoldValve		: FB_ACTUATOR;
	vO_V26_ManifoldValve		: FB_ACTUATOR;
	vP_V27_ManifoldValve		: FB_ACTUATOR;
	vR_V28_ManifoldValve		: FB_ACTUATOR;
	vS_V29_ManifoldValve		: FB_ACTUATOR;
	
	tankPressure			: TANK_PRESSURE;
	nozzles					: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	
	
	CIP_output				: CIP_OUT;
END_VAR
VAR_OUTPUT
	state					: TANK_EMPTYING_STATE;	
END_VAR
VAR
	distep_FB_TankEmptying	: E_TankEmptyingStep:= E_TankEmptyingStep.IDLE;
	
	xTankStartEmptying		: BOOL;
	xCheckTankEmpty			: BOOL;
	xTankEmpty				: BOOL;
	
	TON_EmptyingTank		: TON;
	TON_CheckTankEmpty		: TON;
	TON_CollectorRelease	: TON;
	
	TON_DrainingByNozzle	: TON;
	TON_DrainingByDrain		: TON;
	TON_DrainingBySection	: TON;
	TON_NozzleCloseDelay	: TON;
	
	timDrainingByNozzle		: TIME;		// per nozzle (nozzles drained one by one)
	timDrainingByDrain		: TIME;
	timDrainingBySection	: TIME;		// per manifold section N+O, N+P, N+R, N+S
	
	timTankEmptying		: TIME;
	timAfterEmptying	: TIME;

	idx						: INT;
	iDrainSection			: INT;		// manifold section in draining: 1 = O, 2 = P, 3 = R, 4 = S
	iDrainNozzle			: INT;		// nozzle in draining
	
	TON_WaitForPressurInManifoldOff		: TON;
	
END_VAR
VAR CONSTANT	// FIL-19
	TIM_NOZZLE_CLOSE		: TIME := T#500MS;
	TIM_DRAIN_VALVE_MAX		: TIME := T#30S;	// max. wait for the CIP drain valve open / closed
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timDrainingByNozzle	:= REAL_TO_TIME(param.timeDrainingByNozzle * 1000);
timDrainingByDrain	:= REAL_TO_TIME(param.timeDrainingByDrain * 1000);
timDrainingBySection	:= REAL_TO_TIME(param.timeDrainingBySection * 1000);
timTankEmptying	:= REAL_TO_TIME(param.timeTankEmptying * 1000);
timAfterEmptying	:= REAL_TO_TIME(param.timeAfterEmptying * 1000);

(* ################################################################################################################################ *)
state.drain:= vF_V4_TankDrainValve.state.out;
state.distep := distep_FB_TankEmptying;
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
IF (volumeMeasureBuffertank <= param.tankEmptyLevel) THEN
	xCheckTankEmpty:= TRUE;	
ELSE
	xCheckTankEmpty:= FALSE;
END_IF

TON_CheckTankEmpty (IN:= xCheckTankEmpty, PT:= TIM_TANK_EMPTY, Q=> , ET=> );

IF (volumeMeasureBuffertank <= param.tankEmptyLevel) AND TON_CheckTankEmpty.Q THEN
	xTankEmpty:= TRUE;
ELSE
	xTankEmpty:= FALSE;
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
workEmptying ();
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
