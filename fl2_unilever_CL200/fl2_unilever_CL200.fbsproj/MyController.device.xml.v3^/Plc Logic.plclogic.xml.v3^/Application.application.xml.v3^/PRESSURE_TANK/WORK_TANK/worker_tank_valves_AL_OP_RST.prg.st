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
	xOut_AirpressureFeedingWaterpump:= TRUE;
ELSE
	xOut_AirpressureFeedingWaterpump:= FALSE;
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
	inEndSensor:= xIn_A_MainInletValveClose OR xSafetyOff, 
	outEndSensor:= xIn_A_MainInletValveOpen OR xSafetyOff,
	param:= machine.vA_MainInletValve.param, 
	state=> );
	
xOut_A_MainInletValve:= machine.vA_MainInletValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_InletValve1O(CLK:= machine.vA_MainInletValve.state.outErr, Q=> );	IF R_TRIG_InletValve1O.Q THEN	xTank_MBErr_ProductFeedingValve_A_O:= TRUE;	END_IF
	R_TRIG_InletValve1C(CLK:= machine.vA_MainInletValve.state.inErr, Q=> );	IF R_TRIG_InletValve1C.Q THEN	xTank_MBErr_ProductFeedingValve_A_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*machine.vO_InletValveIBC.param.initActive		:= FALSE;
machine.vO_InletValveIBC.param.ctrl				:= TRUE;
machine.vO_InletValveIBC.param.maxTimeIn			:= 2.5;
machine.vO_InletValveIBC.param.maxTimeOut		:= 2.5;
machine.vO_InletValveIBC.param.timStart			:= 0.0;
machine.vO_InletValveIBC.param.timStop			:= 0.0;

machine.vO_InletValveIBC.param.speed				:= 0.0;
machine.vO_InletValveIBC.sens.disable			:= FALSE;
machine.vO_InletValveIBC.sens.in					:= FALSE;

machine.vO_InletValveIBC(
	sens:= machine.vO_InletValveIBC.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= xIn_O_CleaningLoopValve1Close, 
	outEndSensor:= xIn_O_CleaningLoopValve1Open, 
	param:= machine.vO_InletValveIBC.param, 
	state=> );
	
//xOut_O_CleaningInLoopValve1:= vO_cleaningInLoopValve1.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_IBCInletValve1O(CLK:= machine.vO_InletValveIBC.state.outErr, Q=> );	IF R_TRIG_IBCInletValve1O.Q THEN	xTank_MBErr_IBCInletValve_O_O:= TRUE;	END_IF
	R_TRIG_IBCInletValve1C(CLK:= machine.vO_InletValveIBC.state.inErr, Q=> );	IF R_TRIG_IBCInletValve1C.Q THEN	xTank_MBErr_IBCInletValve_O_C:= TRUE;	END_IF
END_IF
*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*machine.vP_cleaningInLoopValve2.param.initActive		:= FALSE;
machine.vP_cleaningInLoopValve2.param.ctrl				:= TRUE;
machine.vP_cleaningInLoopValve2.param.maxTimeIn			:= 2.5;
machine.vP_cleaningInLoopValve2.param.maxTimeOut		:= 2.5;
machine.vP_cleaningInLoopValve2.param.timStart			:= 0.0;
machine.vP_cleaningInLoopValve2.param.timStop			:= 0.0;

machine.vP_cleaningInLoopValve2.param.speed				:= 0.0;
machine.vP_cleaningInLoopValve2.sens.disable			:= FALSE;
machine.vP_cleaningInLoopValve2.sens.in					:= FALSE;

machine.vP_cleaningInLoopValve2(
	sens:= machine.vP_cleaningInLoopValve2.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= xIn_P_CleaningLoopValve2Close, 
	outEndSensor:= xIn_P_CleaningLoopValve2Open, 
	param:= machine.vP_cleaningInLoopValve2.param, 
	state=> );
	
xOut_P_CleaningInLoopValve2:= machine.vP_cleaningInLoopValve2.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_CleaningInLoopValve2O(CLK:= machine.vP_cleaningInLoopValve2.state.outErr, Q=> );	IF R_TRIG_CleaningInLoopValve2O.Q THEN	xTank_MBErr_CleaningInLoopValve_P_O:= TRUE;	END_IF
	R_TRIG_CleaningInLoopValve2C(CLK:= machine.vP_cleaningInLoopValve2.state.inErr, Q=> );	IF R_TRIG_CleaningInLoopValve2C.Q THEN	xTank_MBErr_CleaningInLoopValve_P_C:= TRUE;	END_IF
END_IF
*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*machine.vR_coldWaterCleaningValve.param.initActive		:= FALSE;
machine.vR_coldWaterCleaningValve.param.ctrl			:= TRUE;
machine.vR_coldWaterCleaningValve.param.maxTimeIn		:= 2.5;
machine.vR_coldWaterCleaningValve.param.maxTimeOut		:= 2.5;
machine.vR_coldWaterCleaningValve.param.timStart		:= 0.0;
machine.vR_coldWaterCleaningValve.param.timStop			:= 0.0;

machine.vR_coldWaterCleaningValve.param.speed			:= 0.0;
machine.vR_coldWaterCleaningValve.sens.disable			:= FALSE;
machine.vR_coldWaterCleaningValve.sens.in				:= FALSE;

machine.vR_coldWaterCleaningValve(
	sens:= machine.vR_coldWaterCleaningValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= xIn_R_ColdWaterCleaningValveClose, 
	outEndSensor:= xIn_R_ColdWaterCleaningValveOpen, 
	param:= machine.vR_coldWaterCleaningValve.param, 
	state=> );
	
xOut_R_ColdWaterCleaningValve:= machine.vR_coldWaterCleaningValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_ColdWaterCleaningValveO(CLK:= machine.vR_coldWaterCleaningValve.state.outErr, Q=> );	IF R_TRIG_ColdWaterCleaningValveO.Q THEN	xTank_MBErr_ColdWaterCleaningValve_R_O:= TRUE;	END_IF
	R_TRIG_ColdWaterCleaningValveC(CLK:= machine.vR_coldWaterCleaningValve.state.inErr, Q=> );	IF R_TRIG_ColdWaterCleaningValveC.Q THEN	xTank_MBErr_ColdWaterCleaningValve_R_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vS_mixedWaterCleaningValve.param.initActive		:= FALSE;
machine.vS_mixedWaterCleaningValve.param.ctrl			:= TRUE;
machine.vS_mixedWaterCleaningValve.param.maxTimeIn		:= 2.5;
machine.vS_mixedWaterCleaningValve.param.maxTimeOut		:= 2.5;
machine.vS_mixedWaterCleaningValve.param.timStart		:= 0.0;
machine.vS_mixedWaterCleaningValve.param.timStop		:= 0.0;

machine.vS_mixedWaterCleaningValve.param.speed			:= 0.0;
machine.vS_mixedWaterCleaningValve.sens.disable			:= FALSE;
machine.vS_mixedWaterCleaningValve.sens.in				:= FALSE;

machine.vS_mixedWaterCleaningValve(
	sens:= machine.vS_mixedWaterCleaningValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= xIn_S_MixedWaterCleaningValveClose, 
	outEndSensor:= xIn_S_MixedWaterCleaningValveOpen, 
	param:= machine.vS_mixedWaterCleaningValve.param, 
	state=> );
	
xOut_S_MixedWaterCleaningValve:= machine.vS_mixedWaterCleaningValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_MixedWaterCleaningValveO(CLK:= machine.vS_mixedWaterCleaningValve.state.outErr, Q=> );	IF R_TRIG_MixedWaterCleaningValveO.Q THEN	xTank_MBErr_MixedWaterCleaningValve_S_O:= TRUE;	END_IF
	R_TRIG_MixedWaterCleaningValveC(CLK:= machine.vS_mixedWaterCleaningValve.state.inErr, Q=> );	IF R_TRIG_MixedWaterCleaningValveC.Q THEN	xTank_MBErr_MixedWaterCleaningValve_S_C:= TRUE;	END_IF
END_IF
*)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
