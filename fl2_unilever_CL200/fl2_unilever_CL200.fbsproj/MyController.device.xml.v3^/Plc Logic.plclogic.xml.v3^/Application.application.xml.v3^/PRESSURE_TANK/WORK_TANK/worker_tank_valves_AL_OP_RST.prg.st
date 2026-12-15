__METADATA__
{
  "v3Meta": {
    "objectGuid": "510e76c5-44a1-45bc-ab88-e5fcc3e0afa9",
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
PROGRAM worker_tank_valves_AL_OP_RST
(*
	Purpose     : Controls main tank inlet valve A and water pump air feed with end-sensor monitoring, raising open/close alarms.
	Called from : POU_Tank_Main
*)
VAR
	R_TRIG_InletValve1O: R_TRIG;
	R_TRIG_InletValve1C: R_TRIG;

	R_TRIG_InletValve2O: R_TRIG;
	R_TRIG_InletValve2C: R_TRIG;
	
	R_TRIG_IBCInletValve1O: R_TRIG;
	R_TRIG_IBCInletValve1C: R_TRIG;

	R_TRIG_CleaningInLoopValve2O: R_TRIG;
	R_TRIG_CleaningInLoopValve2C: R_TRIG;
	
	R_TRIG_ColdWaterCleaningValveO: R_TRIG;
	R_TRIG_ColdWaterCleaningValveC: R_TRIG;

	R_TRIG_MixedWaterCleaningValveO: R_TRIG;
	R_TRIG_MixedWaterCleaningValveC: R_TRIG;
	
	R_TRIG_ConveyorRinsingValveO: R_TRIG;
	R_TRIG_ConveyorRinsingValveC: R_TRIG;

	xSafetyOff : BOOL;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xSafetyOff:= NOT (machine.safetyStatus.fillerRDY AND machine.airPressure.xAirPressureOK AND
					machine.state.mainAirValve_fl AND machine.state.mainAirValve_tank1);

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF machine.vA_MainInletValve.state.out AND machine.tankVolume.state.outProductFeeding AND (NOT machine.state.manualMode) THEN
	machine.io.out.AirpressureFeedingWaterpump:= TRUE;
ELSE
	machine.io.out.AirpressureFeedingWaterpump:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vA_MainInletValve.param.initActive			:= FALSE;
machine.vA_MainInletValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vA_MainInletValve.param.maxTimeIn			:= 4.0;
machine.vA_MainInletValve.param.maxTimeOut			:= 4.0;
machine.vA_MainInletValve.param.timStart			:= 0.0;
machine.vA_MainInletValve.param.timStop				:= 0.0;

machine.vA_MainInletValve.param.speed				:= 0.0;
machine.vA_MainInletValve.sens.disable				:= FALSE;
machine.vA_MainInletValve.sens.in					:= FALSE;

machine.vA_MainInletValve(
	sens:= machine.vA_MainInletValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.A_MainInletValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.A_MainInletValveOpen OR xSafetyOff,
	param:= machine.vA_MainInletValve.param, 
	state=> );
	
machine.io.out.A_MainInletValve:= machine.vA_MainInletValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_InletValve1O(CLK:= machine.vA_MainInletValve.state.outErr, Q=> );	IF R_TRIG_InletValve1O.Q THEN	xTank_MBErr_ProductFeedingValve_A_O:= TRUE;	END_IF
	R_TRIG_InletValve1C(CLK:= machine.vA_MainInletValve.state.inErr, Q=> );	IF R_TRIG_InletValve1C.Q THEN	xTank_MBErr_ProductFeedingValve_A_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
