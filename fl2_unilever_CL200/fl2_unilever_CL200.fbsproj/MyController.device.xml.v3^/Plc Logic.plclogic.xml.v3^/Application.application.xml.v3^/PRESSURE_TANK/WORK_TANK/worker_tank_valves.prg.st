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
	Purpose     : All tank valves (A, D, F, T, N, O, P, R, S, J1, J2, K, Y, Z) with end-sensor monitoring, safety interlock
	              and open/close alarms; water pump air feed. FIL-58: merged with worker_tank_valves_AL_OP_RST and _sprayballs.
	Called from : POU_Tank_Main
*)
VAR
	R_TRIG_F_V4_TankDrainValveO: R_TRIG;
	R_TRIG_F_V4_TankDrainValveC: R_TRIG;

	R_TRIG_D_V6_InletDrainValveO: R_TRIG;
	R_TRIG_D_V6_InletDrainValveC: R_TRIG;

	R_TRIG_MainDrainValveO: R_TRIG;
	R_TRIG_MainDrainValveC: R_TRIG;

	R_TRIG_N_V25_ManifoldValveO: R_TRIG;
	R_TRIG_N_V25_ManifoldValveC: R_TRIG;


	R_TRIG_J1_V10_CollectorDrainValveO	: R_TRIG;
	R_TRIG_J1_V10_CollectorDrainValveC	: R_TRIG;
	R_TRIG_J2_V11_CollectorDrainValveO	: R_TRIG;
	R_TRIG_J2_V11_CollectorDrainValveC	: R_TRIG;

		
		
	R_TRIG_O_V26_CleaningValveO			: R_TRIG;
	R_TRIG_O_V26_CleaningValveC			: R_TRIG;
		
	R_TRIG_P_V27_CleaningValveO			: R_TRIG;
	R_TRIG_P_V27_CleaningValveC			: R_TRIG;
		
	R_TRIG_R_V28_CleaningValveO			: R_TRIG;
	R_TRIG_R_V28_CleaningValveC			: R_TRIG;
		
	R_TRIG_S_V29_CleaningValveO			: R_TRIG;
	R_TRIG_S_V29_CleaningValveC			: R_TRIG;
	
	
	R_TRIG_Y_V31_RinseValveO			: R_TRIG;
	R_TRIG_Y_V31_RinseValveC			: R_TRIG;
		
	R_TRIG_Z_V32_RinseValveO			: R_TRIG;
	R_TRIG_Z_V32_RinseValveC			: R_TRIG;
		
	R_TRIG_A_V1_InletValve1O				: R_TRIG;
	R_TRIG_A_V1_InletValve1C				: R_TRIG;



	R_TRIG_T_V2_CIPValveO				: R_TRIG;
	R_TRIG_T_V2_CIPValveC				: R_TRIG;

	xSafetyOff		: BOOL;
	xAlarmEnable	: BOOL;	// valve position alarms only with power (PowerOn) and air pressure OK; R_TRIGs called every cycle
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xSafetyOff:= NOT (machine.safetyStatus.fillerRDY AND machine.airPressure.xAirPressureOK AND
					machine.state.mainAirValve_fl AND mainAirValve_tank);
xAlarmEnable:= machine.state.emergencyDelayed AND machine.airPressure.xAirPressureOK;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vD_V6_inletDrainValve.param.initActive			:= FALSE;
machine.vD_V6_inletDrainValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vD_V6_inletDrainValve.param.maxTimeIn			:= 4.0;
machine.vD_V6_inletDrainValve.param.maxTimeOut			:= 4.0;
machine.vD_V6_inletDrainValve.param.timStart			:= 0.0;
machine.vD_V6_inletDrainValve.param.timStop			:= 0.0;

machine.vD_V6_inletDrainValve.param.speed				:= 0.0;
machine.vD_V6_inletDrainValve.sens.disable				:= FALSE;
machine.vD_V6_inletDrainValve.sens.in					:= FALSE;

machine.vD_V6_inletDrainValve(
	sens:= machine.vD_V6_inletDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.D_V6_InletDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.D_V6_InletDrainValveOpen OR xSafetyOff, 
	param:= machine.vD_V6_inletDrainValve.param, 
	state=> );
	
machine.io.out.D_V6_InletDrainValve:= machine.vD_V6_inletDrainValve.state.out;

R_TRIG_D_V6_InletDrainValveO(CLK:= xAlarmEnable AND machine.vD_V6_inletDrainValve.state.outErr, Q=> );	IF R_TRIG_D_V6_InletDrainValveO.Q THEN	xTank_MBErr_InletDrainValve_D_V6_O:= TRUE;	END_IF
R_TRIG_D_V6_InletDrainValveC(CLK:= xAlarmEnable AND machine.vD_V6_inletDrainValve.state.inErr, Q=> );	IF R_TRIG_D_V6_InletDrainValveC.Q THEN	xTank_MBErr_InletDrainValve_D_V6_C:= TRUE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vF_V4_TankDrainValve.param.initActive			:= FALSE;
machine.vF_V4_TankDrainValve.param.ctrl				:= FALSE;
machine.vF_V4_TankDrainValve.param.maxTimeIn			:= 4.0;
machine.vF_V4_TankDrainValve.param.maxTimeOut			:= 4.0;
machine.vF_V4_TankDrainValve.param.timStart			:= 0.0;
machine.vF_V4_TankDrainValve.param.timStop				:= 0.0;

machine.vF_V4_TankDrainValve.param.speed				:= 0.0;
machine.vF_V4_TankDrainValve.sens.disable				:= FALSE;
machine.vF_V4_TankDrainValve.sens.in					:= FALSE;

machine.vF_V4_TankDrainValve(
	sens:= machine.vF_V4_TankDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.F_V4_TankDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.F_V4_TankDrainValveOpen OR xSafetyOff, 
	param:= machine.vF_V4_TankDrainValve.param, 
	state=> );
	
machine.io.out.F_V4_TankDrainValve:= machine.vF_V4_TankDrainValve.state.out;

R_TRIG_F_V4_TankDrainValveO(CLK:= xAlarmEnable AND machine.vF_V4_TankDrainValve.state.outErr, Q=> );	IF R_TRIG_F_V4_TankDrainValveO.Q THEN	xTank_MBErr_TankDrainValve_F_V4_O:= TRUE;	END_IF
R_TRIG_F_V4_TankDrainValveC(CLK:= xAlarmEnable AND machine.vF_V4_TankDrainValve.state.inErr, Q=> );	IF R_TRIG_F_V4_TankDrainValveC.Q THEN	xTank_MBErr_TankDrainValve_F_V4_C:= TRUE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vN_V25_ManifoldValve.param.initActive			:= FALSE;
machine.vN_V25_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vN_V25_ManifoldValve.param.maxTimeIn			:= 6.5;
machine.vN_V25_ManifoldValve.param.maxTimeOut			:= 6.5;
machine.vN_V25_ManifoldValve.param.timStart				:= 0.0;
machine.vN_V25_ManifoldValve.param.timStop				:= 0.0;

machine.vN_V25_ManifoldValve.param.speed				:= 0.0;
machine.vN_V25_ManifoldValve.sens.disable				:= FALSE;
machine.vN_V25_ManifoldValve.sens.in					:= FALSE;

machine.vN_V25_ManifoldValve(
	sens:= machine.vN_V25_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean OR xMB_FillerTestCycleRunning, 
	inEndSensor:= machine.io.in.N_V25_ManifoldValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.N_V25_ManifoldValveOpen OR xSafetyOff, 
	param:= machine.vN_V25_ManifoldValve.param, 
	state=> );
	
machine.io.out.N_V25_ManifoldValve:= machine.vN_V25_ManifoldValve.state.out;

R_TRIG_N_V25_ManifoldValveO(CLK:= xAlarmEnable AND machine.vN_V25_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_N_V25_ManifoldValveO.Q THEN	xTank_MBErr_ManifoldValve_N_V25_O:= TRUE;	END_IF
R_TRIG_N_V25_ManifoldValveC(CLK:= xAlarmEnable AND machine.vN_V25_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_N_V25_ManifoldValveC.Q THEN	xTank_MBErr_ManifoldValve_N_V25_C:= TRUE;	END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vO_V26_ManifoldValve.param.initActive			:= FALSE;
machine.vO_V26_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vO_V26_ManifoldValve.param.maxTimeIn			:= 2.5;
machine.vO_V26_ManifoldValve.param.maxTimeOut			:= 2.5;
machine.vO_V26_ManifoldValve.param.timStart				:= 0.0;
machine.vO_V26_ManifoldValve.param.timStop				:= 0.0;

machine.vO_V26_ManifoldValve.param.speed				:= 0.0;
machine.vO_V26_ManifoldValve.sens.disable				:= FALSE;
machine.vO_V26_ManifoldValve.sens.in					:= FALSE;

machine.vO_V26_ManifoldValve(
	sens:= machine.vO_V26_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.O_V26_Manifold_1_8_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.O_V26_Manifold_1_8_DrainValveOpen OR xSafetyOff, 
	param:= machine.vO_V26_ManifoldValve.param, 
	state=> );
	
machine.io.out.O_V26_Manifold_1_8_DrainValve:= machine.vO_V26_ManifoldValve.state.out;

R_TRIG_O_V26_CleaningValveO(CLK:= xAlarmEnable AND machine.vO_V26_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_O_V26_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_O_V26_O:= TRUE;	END_IF
R_TRIG_O_V26_CleaningValveC(CLK:= xAlarmEnable AND machine.vO_V26_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_O_V26_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_O_V26_C:= TRUE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vP_V27_ManifoldValve.param.initActive			:= FALSE;
machine.vP_V27_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vP_V27_ManifoldValve.param.maxTimeIn			:= 4.0;
machine.vP_V27_ManifoldValve.param.maxTimeOut			:= 4.0;
machine.vP_V27_ManifoldValve.param.timStart				:= 0.0;
machine.vP_V27_ManifoldValve.param.timStop				:= 0.0;

machine.vP_V27_ManifoldValve.param.speed				:= 0.0;
machine.vP_V27_ManifoldValve.sens.disable				:= FALSE;
machine.vP_V27_ManifoldValve.sens.in					:= FALSE;

machine.vP_V27_ManifoldValve(
	sens:= machine.vP_V27_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.P_V27_Manifold_9_16_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.P_V27_Manifold_9_16_DrainValveOpen OR xSafetyOff, 
	param:= machine.vP_V27_ManifoldValve.param, 
	state=> );
	
machine.io.out.P_V27_Manifold_9_16_DrainValve:= machine.vP_V27_ManifoldValve.state.out;

R_TRIG_P_V27_CleaningValveO(CLK:= xAlarmEnable AND machine.vP_V27_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_P_V27_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_P_V27_O:= TRUE;	END_IF
R_TRIG_P_V27_CleaningValveC(CLK:= xAlarmEnable AND machine.vP_V27_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_P_V27_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_P_V27_C:= TRUE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vR_V28_ManifoldValve.param.initActive			:= FALSE;
machine.vR_V28_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vR_V28_ManifoldValve.param.maxTimeIn			:= 4.0;
machine.vR_V28_ManifoldValve.param.maxTimeOut			:= 4.0;
machine.vR_V28_ManifoldValve.param.timStart				:= 0.0;
machine.vR_V28_ManifoldValve.param.timStop				:= 0.0;

machine.vR_V28_ManifoldValve.param.speed				:= 0.0;
machine.vR_V28_ManifoldValve.sens.disable				:= FALSE;
machine.vR_V28_ManifoldValve.sens.in					:= FALSE;

machine.vR_V28_ManifoldValve(
	sens:= machine.vR_V28_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.R_V28_Manifold_17_24_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.R_V28_Manifold_17_24_DrainValveOpen OR xSafetyOff, 
	param:= machine.vR_V28_ManifoldValve.param, 
	state=> );
	
machine.io.out.R_V28_Manifold_17_24_DrainValve:= machine.vR_V28_ManifoldValve.state.out;

R_TRIG_R_V28_CleaningValveO(CLK:= xAlarmEnable AND machine.vR_V28_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_R_V28_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_R_V28_O:= TRUE;	END_IF
R_TRIG_R_V28_CleaningValveC(CLK:= xAlarmEnable AND machine.vR_V28_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_R_V28_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_R_V28_C:= TRUE;	END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vS_V29_ManifoldValve.param.initActive			:= FALSE;
machine.vS_V29_ManifoldValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vS_V29_ManifoldValve.param.maxTimeIn			:= 4.0;
machine.vS_V29_ManifoldValve.param.maxTimeOut			:= 4.0;
machine.vS_V29_ManifoldValve.param.timStart				:= 0.0;
machine.vS_V29_ManifoldValve.param.timStop				:= 0.0;

machine.vS_V29_ManifoldValve.param.speed				:= 0.0;
machine.vS_V29_ManifoldValve.sens.disable				:= FALSE;
machine.vS_V29_ManifoldValve.sens.in					:= FALSE;

machine.vS_V29_ManifoldValve(
	sens:= machine.vS_V29_ManifoldValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.S_V29_Manifold_25_32_DrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.S_V29_Manifold_25_32_DrainValveOpen OR xSafetyOff, 
	param:= machine.vS_V29_ManifoldValve.param, 
	state=> );
	
machine.io.out.S_V29_Manifold_25_32_DrainValve:= machine.vS_V29_ManifoldValve.state.out;

R_TRIG_S_V29_CleaningValveO(CLK:= xAlarmEnable AND machine.vS_V29_ManifoldValve.state.outErr, Q=> );	IF R_TRIG_S_V29_CleaningValveO.Q THEN	xTank_MBErr_CleaningValve_S_V29_O:= TRUE;	END_IF
R_TRIG_S_V29_CleaningValveC(CLK:= xAlarmEnable AND machine.vS_V29_ManifoldValve.state.inErr, Q=> );	IF R_TRIG_S_V29_CleaningValveC.Q THEN	xTank_MBErr_CleaningValve_S_V29_C:= TRUE;	END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vJ1_V10_collectorDrainValve.param.initActive			:= FALSE;
machine.vJ1_V10_collectorDrainValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vJ1_V10_collectorDrainValve.param.maxTimeIn			:= 4.0;
machine.vJ1_V10_collectorDrainValve.param.maxTimeOut			:= 4.0;
machine.vJ1_V10_collectorDrainValve.param.timStart			:= 0.0;
machine.vJ1_V10_collectorDrainValve.param.timStop			:= 0.0;

machine.vJ1_V10_collectorDrainValve.param.speed				:= 0.0;
machine.vJ1_V10_collectorDrainValve.sens.disable				:= FALSE;
machine.vJ1_V10_collectorDrainValve.sens.in					:= FALSE;

machine.vJ1_V10_collectorDrainValve(
	sens:= machine.vJ1_V10_collectorDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.J1_V10_CollectorDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.J1_V10_CollectorDrainValveOpen OR xSafetyOff, 
	param:= machine.vJ1_V10_collectorDrainValve.param, 
	state=> );
	
machine.io.out.J1_V10_CollectorDrainValve:= machine.vJ1_V10_collectorDrainValve.state.out;

R_TRIG_J1_V10_CollectorDrainValveO(CLK:= xAlarmEnable AND machine.vJ1_V10_collectorDrainValve.state.outErr, Q=> );	IF R_TRIG_J1_V10_CollectorDrainValveO.Q THEN	xTank_MBErr_CollectorDrainValve_J1_V10_O:= TRUE;	END_IF
R_TRIG_J1_V10_CollectorDrainValveC(CLK:= xAlarmEnable AND machine.vJ1_V10_collectorDrainValve.state.inErr, Q=> );	IF R_TRIG_J1_V10_CollectorDrainValveC.Q THEN	xTank_MBErr_CollectorDrainValve_J1_V10_C:= TRUE;	END_IF

machine.vJ2_V11_collectorDrainValve.param.initActive			:= FALSE;
machine.vJ2_V11_collectorDrainValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vJ2_V11_collectorDrainValve.param.maxTimeIn			:= 4.0;
machine.vJ2_V11_collectorDrainValve.param.maxTimeOut			:= 4.0;
machine.vJ2_V11_collectorDrainValve.param.timStart			:= 0.0;
machine.vJ2_V11_collectorDrainValve.param.timStop			:= 0.0;

machine.vJ2_V11_collectorDrainValve.param.speed				:= 0.0;
machine.vJ2_V11_collectorDrainValve.sens.disable				:= FALSE;
machine.vJ2_V11_collectorDrainValve.sens.in					:= FALSE;

machine.vJ2_V11_collectorDrainValve(
	sens:= machine.vJ2_V11_collectorDrainValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.J2_V11_CollectorDrainValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.J2_V11_CollectorDrainValveOpen OR xSafetyOff, 
	param:= machine.vJ2_V11_collectorDrainValve.param, 
	state=> );
	
machine.io.out.J2_V11_CollectorDrainValve:= machine.vJ2_V11_collectorDrainValve.state.out;

R_TRIG_J2_V11_CollectorDrainValveO(CLK:= xAlarmEnable AND machine.vJ2_V11_collectorDrainValve.state.outErr, Q=> );	IF R_TRIG_J2_V11_CollectorDrainValveO.Q THEN	xTank_MBErr_CollectorDrainValve_J2_V11_O:= TRUE;	END_IF
R_TRIG_J2_V11_CollectorDrainValveC(CLK:= xAlarmEnable AND machine.vJ2_V11_collectorDrainValve.state.inErr, Q=> );	IF R_TRIG_J2_V11_CollectorDrainValveC.Q THEN	xTank_MBErr_CollectorDrainValve_J2_V11_C:= TRUE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vK_V9_cleaningValve.param.initActive			:= FALSE;
machine.vK_V9_cleaningValve.param.ctrl					:= FALSE;
machine.vK_V9_cleaningValve.param.maxTimeIn			:= 2.5;
machine.vK_V9_cleaningValve.param.maxTimeOut			:= 2.5;
machine.vK_V9_cleaningValve.param.timStart				:= 0.0;
machine.vK_V9_cleaningValve.param.timStop				:= 0.0;

machine.vK_V9_cleaningValve.param.speed				:= 0.0;
machine.vK_V9_cleaningValve.sens.disable				:= FALSE;
machine.vK_V9_cleaningValve.sens.in					:= FALSE;

machine.vK_V9_cleaningValve(
	sens:= machine.vK_V9_cleaningValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= TRUE, 
	outEndSensor:= TRUE, 
	param:= machine.vK_V9_cleaningValve.param, 
	state=> );
	
machine.io.out.K_V9_cleaningValve:= machine.vK_V9_cleaningValve.state.out;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vY_V31_RinsingCollectorValve.param.initActive			:= FALSE;
machine.vY_V31_RinsingCollectorValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vY_V31_RinsingCollectorValve.param.maxTimeIn			:= 6.0;
machine.vY_V31_RinsingCollectorValve.param.maxTimeOut			:= 6.0;
machine.vY_V31_RinsingCollectorValve.param.timStart				:= 0.0;
machine.vY_V31_RinsingCollectorValve.param.timStop				:= 0.0;

machine.vY_V31_RinsingCollectorValve.param.speed				:= 0.0;
machine.vY_V31_RinsingCollectorValve.sens.disable				:= FALSE;
machine.vY_V31_RinsingCollectorValve.sens.in					:= FALSE;

machine.vY_V31_RinsingCollectorValve(
	sens:= machine.vY_V31_RinsingCollectorValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoVentingProcedure, 
	inEndSensor:= machine.io.in.Y_V31_Rinse_ValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.Y_V31_Rinse_ValveOpen OR xSafetyOff, 
	param:= machine.vY_V31_RinsingCollectorValve.param, 
	state=> );
	
machine.io.out.Y_V31_RinsingValve:= machine.vY_V31_RinsingCollectorValve.state.out;
(* ###################################################################################################################### *)
R_TRIG_Y_V31_RinseValveO(CLK:= xAlarmEnable AND machine.vY_V31_RinsingCollectorValve.state.outErr, Q=> );	IF R_TRIG_Y_V31_RinseValveO.Q THEN	xTank_MBErr_RinseValveY_V31_O:= TRUE;	END_IF
R_TRIG_Y_V31_RinseValveC(CLK:= xAlarmEnable AND machine.vY_V31_RinsingCollectorValve.state.inErr, Q=> );	IF R_TRIG_Y_V31_RinseValveC.Q THEN	xTank_MBErr_RinseValveY_V31_C:= TRUE;	END_IF


machine.vZ_V32_RinsingCollectorValve.param.initActive			:= FALSE;
machine.vZ_V32_RinsingCollectorValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vZ_V32_RinsingCollectorValve.param.maxTimeIn			:= 6.0;
machine.vZ_V32_RinsingCollectorValve.param.maxTimeOut			:= 6.0;
machine.vZ_V32_RinsingCollectorValve.param.timStart				:= 0.0;
machine.vZ_V32_RinsingCollectorValve.param.timStop				:= 0.0;
(* ###################################################################################################################### *)
machine.vZ_V32_RinsingCollectorValve.param.speed				:= 0.0;
machine.vZ_V32_RinsingCollectorValve.sens.disable				:= FALSE;
machine.vZ_V32_RinsingCollectorValve.sens.in					:= FALSE;
(* ###################################################################################################################### *)
machine.vZ_V32_RinsingCollectorValve(
	sens:= machine.vZ_V32_RinsingCollectorValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoVentingProcedure, 
	inEndSensor:= machine.io.in.Z_V32_Rinse_ValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.Z_V32_Rinse_ValveOpen OR xSafetyOff, 
	param:= machine.vZ_V32_RinsingCollectorValve.param, 
	state=> );

machine.io.out.Z_V32_RinsingValve:= machine.vZ_V32_RinsingCollectorValve.state.out;

R_TRIG_Z_V32_RinseValveO(CLK:= xAlarmEnable AND machine.vZ_V32_RinsingCollectorValve.state.outErr, Q=> );	IF R_TRIG_Z_V32_RinseValveO.Q THEN	xTank_MBErr_RinseValveZ_V32_O:= TRUE;	END_IF
R_TRIG_Z_V32_RinseValveC(CLK:= xAlarmEnable AND machine.vZ_V32_RinsingCollectorValve.state.inErr, Q=> );	IF R_TRIG_Z_V32_RinseValveC.Q THEN	xTank_MBErr_RinseValveZ_V32_C:= TRUE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// FIL-58: formerly worker_tank_valves_AL_OP_RST (valve A, water pump air feed)
IF machine.vA_V1_MainInletValve.state.out AND machine.tankVolume.state.outProductFeeding AND (NOT machine.state.manualMode) THEN
	machine.io.out.AirpressureFeedingWaterpump:= TRUE;
ELSE
	machine.io.out.AirpressureFeedingWaterpump:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vA_V1_MainInletValve.param.initActive			:= FALSE;
machine.vA_V1_MainInletValve.param.ctrl				:= MainValveAirPressureSensor;
machine.vA_V1_MainInletValve.param.maxTimeIn			:= 4.0;
machine.vA_V1_MainInletValve.param.maxTimeOut			:= 4.0;
machine.vA_V1_MainInletValve.param.timStart			:= 0.0;
machine.vA_V1_MainInletValve.param.timStop				:= 0.0;

machine.vA_V1_MainInletValve.param.speed				:= 0.0;
machine.vA_V1_MainInletValve.sens.disable				:= FALSE;
machine.vA_V1_MainInletValve.sens.in					:= FALSE;

machine.vA_V1_MainInletValve(
	sens:= machine.vA_V1_MainInletValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.A_V1_MainInletValveClose OR xSafetyOff, 
	outEndSensor:= machine.io.in.A_V1_MainInletValveOpen OR xSafetyOff,
	param:= machine.vA_V1_MainInletValve.param, 
	state=> );
	
machine.io.out.A_V1_MainInletValve:= machine.vA_V1_MainInletValve.state.out;

R_TRIG_A_V1_InletValve1O(CLK:= xAlarmEnable AND machine.vA_V1_MainInletValve.state.outErr, Q=> );	IF R_TRIG_A_V1_InletValve1O.Q THEN	xTank_MBErr_ProductFeedingValve_A_V1_O:= TRUE;	END_IF
R_TRIG_A_V1_InletValve1C(CLK:= xAlarmEnable AND machine.vA_V1_MainInletValve.state.inErr, Q=> );	IF R_TRIG_A_V1_InletValve1C.Q THEN	xTank_MBErr_ProductFeedingValve_A_V1_C:= TRUE;	END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.vT_V2_CIPValve.param.initActive			:= FALSE;
machine.vT_V2_CIPValve.param.ctrl					:= MainValveAirPressureSensor;
machine.vT_V2_CIPValve.param.maxTimeIn				:= 4.0;
machine.vT_V2_CIPValve.param.maxTimeOut			:= 4.0;
machine.vT_V2_CIPValve.param.timStart				:= 0.0;
machine.vT_V2_CIPValve.param.timStop				:= 0.0;

machine.vT_V2_CIPValve.param.speed					:= 0.0;
machine.vT_V2_CIPValve.sens.disable				:= FALSE;
machine.vT_V2_CIPValve.sens.in						:= FALSE;

machine.vT_V2_CIPValve(
	sens:= machine.vT_V2_CIPValve.sens, 
	active:= machine.state.manualMode OR machine.state.active OR xMB_EmptyingTankAutoClean OR xMB_NozzlesAutoClean, 
	inEndSensor:= machine.io.in.T_V2_CIP_ValveClose OR xSafetyOff OR (NOT machine.config.enableValveT_V2),
	outEndSensor:= machine.io.in.T_V2_CIP_ValveOpen OR xSafetyOff OR (NOT machine.config.enableValveT_V2), 
	param:= machine.vT_V2_CIPValve.param, 
	state=> );
	
machine.io.out.T_V2_CIP_Valve:= machine.vT_V2_CIPValve.state.out;

R_TRIG_T_V2_CIPValveO(CLK:= xAlarmEnable AND machine.vT_V2_CIPValve.state.outErr, Q=> );	IF R_TRIG_T_V2_CIPValveO.Q THEN	xTank_MBErr_CIPValve_T_V2_O:= TRUE;	END_IF
R_TRIG_T_V2_CIPValveC(CLK:= xAlarmEnable AND machine.vT_V2_CIPValve.state.inErr, Q=> );	IF R_TRIG_T_V2_CIPValveC.Q THEN	xTank_MBErr_CIPValve_T_V2_C:= TRUE;	END_IF
