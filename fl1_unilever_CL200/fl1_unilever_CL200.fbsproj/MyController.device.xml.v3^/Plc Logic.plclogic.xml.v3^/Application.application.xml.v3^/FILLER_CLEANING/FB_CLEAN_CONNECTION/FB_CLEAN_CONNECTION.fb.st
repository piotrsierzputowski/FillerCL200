__METADATA__
{
  "v3Meta": {
    "objectGuid": "666d58bd-5a57-4053-94c6-94857a7ee025",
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
FUNCTION_BLOCK FB_CLEAN_CONNECTION
VAR_INPUT
	volumeMeasureBuffertank	: REAL;
	rSetPressure			: REAL;
	xAlarm					: BOOL;
	iNrNozzlesInMachine     : INT;
	param					: CLEAN_CONNECTION_PARAM;
	CIP_input				: CIP_IN;
	StageEnd				: BOOL;
END_VAR
VAR_IN_OUT
	vA_MainInletValve			: FB_ACTUATOR;
	vD_tankInletDrain		: FB_ACTUATOR;	
	vF_TankDrainValve		: FB_ACTUATOR;
	//vE_inletDrainValve			: FB_ACTUATOR;
	vH_sprayBolls			: FB_ACTUATOR;
	vJ1_colectorDrainValve	: FB_ACTUATOR;
	vJ2_colectorDrainValve	: FB_ACTUATOR;
	vK_cleaningValve		: FB_ACTUATOR;
	vN_ManifoldValve		: FB_ACTUATOR;
	vO_ManifoldValve			: FB_ACTUATOR;
	vP_ManifoldValve			: FB_ACTUATOR;
	vR_ManifoldValve			: FB_ACTUATOR;
	vS_ManifoldValve			: FB_ACTUATOR;

	tankPressure			: TANK_PRESSURE;
	nozzles					: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	CIP_output				: CIP_OUT;
END_VAR
VAR_OUTPUT
	state					: CLEAN_CONNECTION_STATE;	
END_VAR
VAR
	distep_FB_ConnectionClean	: DINT:= 0;
	
	xStartConnectionClean	: BOOL;
	xCheckTankEmpty			: BOOL;
	xTankEmpty				: BOOL;
	
	TON_ConnectionCleaning	: TON;
	TON_EmptyingTank		: TON;
	TON_CheckTankEmpty		: TON;
	
	timWaitAfterEmpting		: TIME;
	timInletDrainCleaningDuration	: TIME;
	timMainInletValveCleaningDuration	: TIME;
	
	idx						: INT;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timWaitAfterEmpting:= REAL_TO_TIME (param.timeAfterEmptying * 1000);
timInletDrainCleaningDuration := REAL_TO_TIME (param.inletDrainCleaningDuration * 1000);
timMainInletValveCleaningDuration := REAL_TO_TIME (param.mainInletValveCleaningDuration * 1000);

(* ################################################################################################################################ *)
state.drain:= vF_TankDrainValve.state.out;// OR vF1_safetyPumpValve.state.out;
state.distep:= distep_FB_ConnectionClean;
(* ################################################################################################################################ *)
IF xStartConnectionClean THEN
CIP_output.CIP_pump_speed:=param.CIPsupplyPumpSpeed;
CIP_output.CIP_return_pump_speed:=param.CIPreturnPumpSpeed;
END_IF
(* ################################################################################################################################ *)
IF (volumeMeasureBuffertank <= 10) THEN
	xCheckTankEmpty:= TRUE;	
ELSE
	xCheckTankEmpty:= FALSE;
END_IF

TON_CheckTankEmpty (IN:= xCheckTankEmpty, PT:= T#1S, Q=> , ET=> );

IF (volumeMeasureBuffertank <= 10) AND TON_CheckTankEmpty.Q THEN
	xTankEmpty:= TRUE;
ELSE
	xTankEmpty:= FALSE;
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
workConnectionCleaning ();

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
