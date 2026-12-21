__METADATA__
{
  "v3Meta": {
    "objectGuid": "0d1fb82e-e0ff-414f-b6c2-25646fe97e3c",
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
PROGRAM worker_tank_valves
(*
	Purpose     : All tank valves (A, D, F, H, I, T, N, O, P, R, S, J1, J2, K, Y, Z) with end-sensor monitoring, safety interlock
	              and open/close alarms; water pump air feed. FIL-58: merged with worker_tank_valves_AL_OP_RST and _sprayballs.
	Called from : POU_Tank_Main
*)
VAR
	R_TRIG_TankDrainValveO: R_TRIG;
	R_TRIG_TankDrainValveC: R_TRIG;

	R_TRIG_InletDrainValveO: R_TRIG;
	R_TRIG_InletDrainValveC: R_TRIG;

	R_TRIG_MainDrainValveO: R_TRIG;
	R_TRIG_MainDrainValveC: R_TRIG;

	R_TRIG_ManifoldValveO: R_TRIG;
	R_TRIG_ManifoldValveC: R_TRIG;


	R_TRIG_J1CollectorDrainValveO	: R_TRIG;
	R_TRIG_J1CollectorDrainValveC	: R_TRIG;

	R_TRIG_J2CollectorDrainValveO	: R_TRIG;
	R_TRIG_J2CollectorDrainValveC	: R_TRIG;
		
		
	R_TRIG_O_CleaningValveO			: R_TRIG;
	R_TRIG_O_CleaningValveC			: R_TRIG;
		
	R_TRIG_P_CleaningValveO			: R_TRIG;
	R_TRIG_P_CleaningValveC			: R_TRIG;
		
	R_TRIG_R_CleaningValveO			: R_TRIG;
	R_TRIG_R_CleaningValveC			: R_TRIG;
		
	R_TRIG_S_CleaningValveO			: R_TRIG;
	R_TRIG_S_CleaningValveC			: R_TRIG;
	
	
	R_TRIG_Y_RinseValveO			: R_TRIG;
	R_TRIG_Y_RinseValveC			: R_TRIG;
		
	R_TRIG_Z_RinseValveO			: R_TRIG;
	R_TRIG_Z_RinseValveC			: R_TRIG;
		
	R_TRIG_InletValve1O				: R_TRIG;
	R_TRIG_InletValve1C				: R_TRIG;

	R_TRIG_SprayballValveH_O		: R_TRIG;
	R_TRIG_SprayballValveH_C		: R_TRIG;

	R_TRIG_SprayballValveI_O		: R_TRIG;
	R_TRIG_SprayballValveI_C		: R_TRIG;

	R_TRIG_CIPValveO				: R_TRIG;
	R_TRIG_CIPValveC				: R_TRIG;

	xSafetyOff		: BOOL;
	xSafetyOffTank1	: BOOL;	// valve A: air valve of tank 1 (as in the former worker_tank_valves_AL_OP_RST)
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xSafetyOff:= NOT (machine.safetyStatus.fillerRDY AND machine.airPressure.xAirPressureOK AND
					machine.state.mainAirValve_fl AND mainAirValve_tank);
xSafetyOffTank1:= NOT (machine.safetyStatus.fillerRDY AND machine.airPressure.xAirPressureOK AND
					machine.state.mainAirValve_fl AND machine.state.mainAirValve_tank1);


(* ###################################################################################################################### *)
machine.io.out.DrainPneumaticPump:= machine.io.out.F_TankDrainValve OR machine.io.out.I_TankDrainValve OR machine.io.out.J1_CollectorDrainValve;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vD_inletDrainValve.param.initActive			:= FALSE;
machine.vD_inletDrainValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vD_inletDrainValve.param.maxTimeIn			:= 4.0;
machine.vD_inletDrainValve.param.maxTimeOut			:= 4.0;
machine.vD_inletDrainValve.param.timStart			:= 0.0;
machine.vD_inletDrainValve.param.timStop			:= 0.0;

machine.vD_inletDrainValve.param.speed				:= 0.0;
machine.vD_inletDrainValve.sens.disable				:= FALSE;
machine.vD_inletDrainValve.sens.in					:= FALSE;

machine.vD_inletDrainValve(
	sens:= machine.vD_inletDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.D_InletDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.D_InletDrainValveOpen OR xSafetyOff, 
	param:= machine.vD_inletDrainValve.param, 
	state=> );
	
machine.io.out.D_InletDrainValve:= machine.vD_inletDrainValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_InletDrainValveO(CLK:= machine.vD_inletDrainValve.state.outErr, Q=> );	IF R_TRIG_InletDrainValveO.Q THEN	xTank_MBErr_InletDrainValve_D_O:= TRUE;	END_IF
	R_TRIG_InletDrainValveC(CLK:= machine.vD_inletDrainValve.state.inErr, Q=> );	IF R_TRIG_InletDrainValveC.Q THEN	xTank_MBErr_InletDrainValve_D_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vF_TankDrainValve.param.initActive			:= FALSE;
machine.vF_TankDrainValve.param.ctrl				:= FALSE;
machine.vF_TankDrainValve.param.maxTimeIn			:= 4.0;
machine.vF_TankDrainValve.param.maxTimeOut			:= 4.0;
machine.vF_TankDrainValve.param.timStart			:= 0.0;
machine.vF_TankDrainValve.param.timStop				:= 0.0;

machine.vF_TankDrainValve.param.speed				:= 0.0;
machine.vF_TankDrainValve.sens.disable				:= FALSE;
machine.vF_TankDrainValve.sens.in					:= FALSE;

machine.vF_TankDrainValve(
	sens:= machine.vF_TankDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.F_TankDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.F_TankDrainValveOpen OR xSafetyOff, 
	param:= machine.vF_TankDrainValve.param, 
	state=> );
	
machine.io.out.F_TankDrainValve:= machine.vF_TankDrainValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_TankDrainValveO(CLK:= machine.vF_TankDrainValve.state.outErr, Q=> );	IF R_TRIG_TankDrainValveO.Q THEN	xTank_MBErr_TankDrainValve_I_O:= TRUE;	END_IF
	R_TRIG_TankDrainValveC(CLK:= machine.vF_TankDrainValve.state.inErr, Q=> );	IF R_TRIG_TankDrainValveC.Q THEN	xTank_MBErr_TankDrainValve_I_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vN_ManifoldValve.param.initActive			:= FALSE;
machine.vN_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vN_ManifoldValve.param.maxTimeIn			:= 6.5;
machine.vN_ManifoldValve.param.maxTimeOut			:= 6.5;
machine.vN_ManifoldValve.param.timStart				:= 0.0;
machine.vN_ManifoldValve.param.timStop				:= 0.0;

machine.vN_ManifoldValve.param.speed				:= 0.0;
machine.vN_ManifoldValve.sens.disable				:= FALSE;
machine.vN_ManifoldValve.sens.in					:= FALSE;

machine.vN_ManifoldValve(
	sens:= machine.vN_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean OR xMB_FillerTestCycleRunning, 
	inEndSensor:= machine.io.in.N_ManifoldValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.N_ManifoldValveOpen OR xSafetyOff, 
	param:= machine.vN_ManifoldValve.param, 
	state=> );
	
machine.io.out.N_ManifoldValve:= machine.vN_ManifoldValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_ManifoldValveO(CLK:= machine.vN_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_ManifoldValveO.Q THEN	xTank_MBErr_ManifoldValve_N_O:= TRUE;	END_IF
	R_TRIG_ManifoldValveC(CLK:= machine.vN_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_ManifoldValveC.Q THEN	xTank_MBErr_ManifoldValve_N_C:= TRUE;	END_IF
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vO_ManifoldValve.param.initActive			:= FALSE;
machine.vO_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vO_ManifoldValve.param.maxTimeIn			:= 2.5;
machine.vO_ManifoldValve.param.maxTimeOut			:= 2.5;
machine.vO_ManifoldValve.param.timStart				:= 0.0;
machine.vO_ManifoldValve.param.timStop				:= 0.0;

machine.vO_ManifoldValve.param.speed				:= 0.0;
machine.vO_ManifoldValve.sens.disable				:= FALSE;
machine.vO_ManifoldValve.sens.in					:= FALSE;

machine.vO_ManifoldValve(
	sens:= machine.vO_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.O_Manifold_1_8_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.O_Manifold_1_8_DrainValveOpen OR xSafetyOff, 
	param:= machine.vO_ManifoldValve.param, 
	state=> );
	
machine.io.out.O_Manifold_1_8_DrainValve:= machine.vO_ManifoldValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_O_CleaningValveO(CLK:= machine.vO_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_O_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_O_O:= TRUE;	END_IF
	R_TRIG_O_CleaningValveC(CLK:= machine.vO_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_O_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_O_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vP_ManifoldValve.param.initActive			:= FALSE;
machine.vP_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vP_ManifoldValve.param.maxTimeIn			:= 4.0;
machine.vP_ManifoldValve.param.maxTimeOut			:= 4.0;
machine.vP_ManifoldValve.param.timStart				:= 0.0;
machine.vP_ManifoldValve.param.timStop				:= 0.0;

machine.vP_ManifoldValve.param.speed				:= 0.0;
machine.vP_ManifoldValve.sens.disable				:= FALSE;
machine.vP_ManifoldValve.sens.in					:= FALSE;

machine.vP_ManifoldValve(
	sens:= machine.vP_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.P_Manifold_9_16_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.P_Manifold_9_16_DrainValveOpen OR xSafetyOff, 
	param:= machine.vP_ManifoldValve.param, 
	state=> );
	
machine.io.out.P_Manifold_9_16_DrainValve:= machine.vP_ManifoldValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_P_CleaningValveO(CLK:= machine.vP_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_P_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_P_O:= TRUE;	END_IF
	R_TRIG_P_CleaningValveC(CLK:= machine.vP_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_P_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_P_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vR_ManifoldValve.param.initActive			:= FALSE;
machine.vR_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vR_ManifoldValve.param.maxTimeIn			:= 4.0;
machine.vR_ManifoldValve.param.maxTimeOut			:= 4.0;
machine.vR_ManifoldValve.param.timStart				:= 0.0;
machine.vR_ManifoldValve.param.timStop				:= 0.0;

machine.vR_ManifoldValve.param.speed				:= 0.0;
machine.vR_ManifoldValve.sens.disable				:= FALSE;
machine.vR_ManifoldValve.sens.in					:= FALSE;

machine.vR_ManifoldValve(
	sens:= machine.vR_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.R_Manifold_17_24_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.R_Manifold_17_24_DrainValveOpen OR xSafetyOff, 
	param:= machine.vR_ManifoldValve.param, 
	state=> );
	
machine.io.out.R_Manifold_17_24_DrainValve:= machine.vR_ManifoldValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_R_CleaningValveO(CLK:= machine.vR_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_R_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_R_O:= TRUE;	END_IF
	R_TRIG_R_CleaningValveC(CLK:= machine.vR_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_R_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_R_C:= TRUE;	END_IF
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vS_ManifoldValve.param.initActive			:= FALSE;
machine.vS_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vS_ManifoldValve.param.maxTimeIn			:= 4.0;
machine.vS_ManifoldValve.param.maxTimeOut			:= 4.0;
machine.vS_ManifoldValve.param.timStart				:= 0.0;
machine.vS_ManifoldValve.param.timStop				:= 0.0;

machine.vS_ManifoldValve.param.speed				:= 0.0;
machine.vS_ManifoldValve.sens.disable				:= FALSE;
machine.vS_ManifoldValve.sens.in					:= FALSE;

machine.vS_ManifoldValve(
	sens:= machine.vS_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.S_Manifold_25_32_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.S_Manifold_25_32_DrainValveOpen OR xSafetyOff, 
	param:= machine.vS_ManifoldValve.param, 
	state=> );
	
machine.io.out.S_Manifold_25_32_DrainValve:= machine.vS_ManifoldValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_S_CleaningValveO(CLK:= machine.vS_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_S_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_S_O:= TRUE;	END_IF
	R_TRIG_S_CleaningValveC(CLK:= machine.vS_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_S_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_S_C:= TRUE;	END_IF
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vJ1_collectorDrainValve.param.initActive			:= FALSE;
machine.vJ1_collectorDrainValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vJ1_collectorDrainValve.param.maxTimeIn			:= 4.0;
machine.vJ1_collectorDrainValve.param.maxTimeOut			:= 4.0;
machine.vJ1_collectorDrainValve.param.timStart			:= 0.0;
machine.vJ1_collectorDrainValve.param.timStop			:= 0.0;

machine.vJ1_collectorDrainValve.param.speed				:= 0.0;
machine.vJ1_collectorDrainValve.sens.disable				:= FALSE;
machine.vJ1_collectorDrainValve.sens.in					:= FALSE;

machine.vJ1_collectorDrainValve(
	sens:= machine.vJ1_collectorDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.J1_CollectorDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.J1_CollectorDrainValveOpen OR xSafetyOff, 
	param:= machine.vJ1_collectorDrainValve.param, 
	state=> );
	
machine.io.out.J1_CollectorDrainValve:= machine.vJ1_collectorDrainValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_J1CollectorDrainValveO(CLK:= machine.vJ1_collectorDrainValve.state.outErr, Q=> );	IF R_TRIG_J1CollectorDrainValveO.Q THEN	xTank_MBErr_CollectorDrainValve_J1_O:= TRUE;	END_IF
	R_TRIG_J1CollectorDrainValveC(CLK:= machine.vJ1_collectorDrainValve.state.inErr, Q=> );	IF R_TRIG_J1CollectorDrainValveC.Q THEN	xTank_MBErr_CollectorDrainValve_J1_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vJ2_collectorDrainValve.param.initActive			:= FALSE;
machine.vJ2_collectorDrainValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vJ2_collectorDrainValve.param.maxTimeIn			:= 4.0;
machine.vJ2_collectorDrainValve.param.maxTimeOut			:= 4.0;
machine.vJ2_collectorDrainValve.param.timStart			:= 0.0;
machine.vJ2_collectorDrainValve.param.timStop			:= 0.0;

machine.vJ2_collectorDrainValve.param.speed				:= 0.0;
machine.vJ2_collectorDrainValve.sens.disable				:= FALSE;
machine.vJ2_collectorDrainValve.sens.in					:= FALSE;

machine.vJ2_collectorDrainValve(
	sens:= machine.vJ2_collectorDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.J2_CollectorDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.J2_CollectorDrainValveOpen OR xSafetyOff, 
	param:= machine.vJ2_collectorDrainValve.param, 
	state=> );
	
machine.io.out.J2_CollectorDrainValve:= machine.vJ2_collectorDrainValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_J2CollectorDrainValveO(CLK:= machine.vJ2_collectorDrainValve.state.outErr, Q=> );	IF R_TRIG_J2CollectorDrainValveO.Q THEN	xTank_MBErr_CollectorDrainValve_J2_O:= TRUE;	END_IF
	R_TRIG_J2CollectorDrainValveC(CLK:= machine.vJ2_collectorDrainValve.state.inErr, Q=> );	IF R_TRIG_J2CollectorDrainValveC.Q THEN	xTank_MBErr_CollectorDrainValve_J2_C:= TRUE;	END_IF
END_IF






(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vK_cleaningValve.param.initActive			:= FALSE;
machine.vK_cleaningValve.param.ctrl					:= FALSE;
machine.vK_cleaningValve.param.maxTimeIn			:= 2.5;
machine.vK_cleaningValve.param.maxTimeOut			:= 2.5;
machine.vK_cleaningValve.param.timStart				:= 0.0;
machine.vK_cleaningValve.param.timStop				:= 0.0;

machine.vK_cleaningValve.param.speed				:= 0.0;
machine.vK_cleaningValve.sens.disable				:= FALSE;
machine.vK_cleaningValve.sens.in					:= FALSE;

machine.vK_cleaningValve(
	sens:= machine.vK_cleaningValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= TRUE, 
	outEndSensor:= TRUE, 
	param:= machine.vK_cleaningValve.param, 
	state=> );
	
machine.io.out.K_cleaningValve:= machine.vK_cleaningValve.state.out;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vY_RinsingCollectorValve.param.initActive			:= FALSE;
machine.vY_RinsingCollectorValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vY_RinsingCollectorValve.param.maxTimeIn			:= 6.0;
machine.vY_RinsingCollectorValve.param.maxTimeOut			:= 6.0;
machine.vY_RinsingCollectorValve.param.timStart				:= 0.0;
machine.vY_RinsingCollectorValve.param.timStop				:= 0.0;

machine.vY_RinsingCollectorValve.param.speed				:= 0.0;
machine.vY_RinsingCollectorValve.sens.disable				:= FALSE;
machine.vY_RinsingCollectorValve.sens.in					:= FALSE;

machine.vY_RinsingCollectorValve(
	sens:= machine.vY_RinsingCollectorValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoVentingProcedure, 
	inEndSensor:= machine.io.in.Y_Rinse_ValveClose, 
	outEndSensor:= machine.io.in.Y_Rinse_ValveOpen, 
	param:= machine.vY_RinsingCollectorValve.param, 
	state=> );
	
machine.io.out.Y_RinsingValve:= machine.vY_RinsingCollectorValve.state.out;
(* ###################################################################################################################### *)
IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_Y_RinseValveO(CLK:= machine.vY_RinsingCollectorValve.state.outErr, Q=> );	IF R_TRIG_Y_RinseValveO.Q THEN	xTank_MBErr_RinseValveY_O:= TRUE;	END_IF
	R_TRIG_Y_RinseValveC(CLK:= machine.vY_RinsingCollectorValve.state.inErr, Q=> );	IF R_TRIG_Y_RinseValveC.Q THEN	xTank_MBErr_RinseValveY_C:= TRUE;	END_IF
END_IF


machine.vZ_RinsingCollectorValve.param.initActive			:= FALSE;
machine.vZ_RinsingCollectorValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vZ_RinsingCollectorValve.param.maxTimeIn			:= 6.0;
machine.vZ_RinsingCollectorValve.param.maxTimeOut			:= 6.0;
machine.vZ_RinsingCollectorValve.param.timStart				:= 0.0;
machine.vZ_RinsingCollectorValve.param.timStop				:= 0.0;
(* ###################################################################################################################### *)
machine.vZ_RinsingCollectorValve.param.speed				:= 0.0;
machine.vZ_RinsingCollectorValve.sens.disable				:= FALSE;
machine.vZ_RinsingCollectorValve.sens.in					:= FALSE;
(* ###################################################################################################################### *)
machine.vZ_RinsingCollectorValve(
	sens:= machine.vZ_RinsingCollectorValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoVentingProcedure, 
	inEndSensor:= machine.io.in.Z_Rinse_ValveClose, 
	outEndSensor:= machine.io.in.Z_Rinse_ValveOpen, 
	param:= machine.vZ_RinsingCollectorValve.param, 
	state=> );

machine.io.out.Z_RinsingValve:= machine.vZ_RinsingCollectorValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_Z_RinseValveO(CLK:= machine.vZ_RinsingCollectorValve.state.outErr, Q=> );	IF R_TRIG_Z_RinseValveO.Q THEN	xTank_MBErr_RinseValveZ_O:= TRUE;	END_IF
	R_TRIG_Z_RinseValveC(CLK:= machine.vZ_RinsingCollectorValve.state.inErr, Q=> );	IF R_TRIG_Z_RinseValveC.Q THEN	xTank_MBErr_RinseValveZ_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// FIL-58: formerly worker_tank_valves_AL_OP_RST (valve A, water pump air feed)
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
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.A_MainInletValveClose OR xSafetyOffTank1, 
	outEndSensor:= machine.io.in.A_MainInletValveOpen OR xSafetyOffTank1,
	param:= machine.vA_MainInletValve.param, 
	state=> );
	
machine.io.out.A_MainInletValve:= machine.vA_MainInletValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_InletValve1O(CLK:= machine.vA_MainInletValve.state.outErr, Q=> );	IF R_TRIG_InletValve1O.Q THEN	xTank_MBErr_ProductFeedingValve_A_O:= TRUE;	END_IF
	R_TRIG_InletValve1C(CLK:= machine.vA_MainInletValve.state.inErr, Q=> );	IF R_TRIG_InletValve1C.Q THEN	xTank_MBErr_ProductFeedingValve_A_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// FIL-58: formerly worker_tank_valves_sprayballs (valves H, I, T)
machine.vH_sprayBollsValve.param.initActive			:= FALSE;
machine.vH_sprayBollsValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vH_sprayBollsValve.param.maxTimeIn			:= 4.0;
machine.vH_sprayBollsValve.param.maxTimeOut			:= 4.0;
machine.vH_sprayBollsValve.param.timStart			:= 0.0;
machine.vH_sprayBollsValve.param.timStop			:= 0.0;

machine.vH_sprayBollsValve.param.speed				:= 0.0;
machine.vH_sprayBollsValve.sens.disable				:= FALSE;
machine.vH_sprayBollsValve.sens.in					:= FALSE;

machine.vH_sprayBollsValve(
	sens:= machine.vH_sprayBollsValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.H_SprayballValveClose,
	outEndSensor:= machine.io.in.H_SprayballValveOpen, 
	param:= machine.vH_sprayBollsValve.param, 
	state=> );
	
machine.io.out.H_SprayballValve:= machine.vH_sprayBollsValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_SprayballValveH_O(CLK:= machine.vH_sprayBollsValve.state.outErr, Q=> );	IF R_TRIG_SprayballValveH_O.Q THEN	xTank_MBErr_CollectorDrainValve_H_O:= TRUE;	END_IF
	R_TRIG_SprayballValveH_C(CLK:= machine.vH_sprayBollsValve.state.inErr, Q=> );	IF R_TRIG_SprayballValveH_C.Q THEN	xTank_MBErr_CollectorDrainValve_H_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vI_sprayBollsValve.param.initActive			:= FALSE;
machine.vI_sprayBollsValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vI_sprayBollsValve.param.maxTimeIn			:= 4.0;
machine.vI_sprayBollsValve.param.maxTimeOut			:= 4.0;
machine.vI_sprayBollsValve.param.timStart			:= 0.0;
machine.vI_sprayBollsValve.param.timStop			:= 0.0;

machine.vI_sprayBollsValve.param.speed				:= 0.0;
machine.vI_sprayBollsValve.sens.disable				:= FALSE;
machine.vI_sprayBollsValve.sens.in					:= FALSE;

machine.vI_sprayBollsValve(
	sens:= machine.vI_sprayBollsValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.I_SprayballValveClose,
	outEndSensor:= machine.io.in.I_SprayballValveOpen, 
	param:= machine.vI_sprayBollsValve.param, 
	state=> );
	
machine.io.out.I_SprayballValve:= machine.vI_sprayBollsValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_SprayballValveI_O(CLK:= machine.vI_sprayBollsValve.state.outErr, Q=> );	IF R_TRIG_SprayballValveI_O.Q THEN	xTank_MBErr_CollectorDrainValve_I_O:= TRUE;	END_IF
	R_TRIG_SprayballValveI_C(CLK:= machine.vI_sprayBollsValve.state.inErr, Q=> );	IF R_TRIG_SprayballValveI_C.Q THEN	xTank_MBErr_CollectorDrainValve_I_C:= TRUE;	END_IF
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vT_CIPValve.param.initActive			:= FALSE;
machine.vT_CIPValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vT_CIPValve.param.maxTimeIn				:= 4.0;
machine.vT_CIPValve.param.maxTimeOut			:= 4.0;
machine.vT_CIPValve.param.timStart				:= 0.0;
machine.vT_CIPValve.param.timStop				:= 0.0;

machine.vT_CIPValve.param.speed					:= 0.0;
machine.vT_CIPValve.sens.disable				:= FALSE;
machine.vT_CIPValve.sens.in						:= FALSE;

machine.vT_CIPValve(
	sens:= machine.vT_CIPValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.T_CIP_ValveClose OR (NOT machine.config.enableValveT),
	outEndSensor:= machine.io.in.T_CIP_ValveOpen OR (NOT machine.config.enableValveT), 
	param:= machine.vT_CIPValve.param, 
	state=> );
	
machine.io.out.T_CIP_Valve:= machine.vT_CIPValve.state.out;

IF machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK THEN
	R_TRIG_CIPValveO(CLK:= machine.vT_CIPValve.state.outErr, Q=> );	IF R_TRIG_CIPValveO.Q THEN	xTank_MBErr_CIPValve_T_O:= TRUE;	END_IF
	R_TRIG_CIPValveC(CLK:= machine.vT_CIPValve.state.inErr, Q=> );	IF R_TRIG_CIPValveC.Q THEN	xTank_MBErr_CIPValve_T_C:= TRUE;	END_IF
END_IF
