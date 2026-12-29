__METADATA__
{
  "v3Meta": {
    "objectGuid": "c1b83c64-26d6-49b8-8776-70a90352f069",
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
PROGRAM MAN_TANK_VALVES
(*
	Purpose     : Opens/closes buffer tank valves (inlet A, manifold N/O, spray ball I/H, drain D/F, etc.) from HMI manual commands and reports states.
	Called from : POU_Tank_Manual
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_InletValve1_A_V1	:= wMBRun_TankValves.0;
xMBStop_InletValve1_A_V1	:= wMBStop_TankValves.0;

xMB_InletValve1_A_V1:= machine.vA_V1_MainInletValve.state.out;
(* ##################################################################################### *)
IF xMBRun_InletValve1_A_V1 THEN
	xMBRun_InletValve1_A_V1:= FALSE;
	machine.vA_V1_MainInletValve.fastStart ();
	wMBRun_TankValves.0 := FALSE;
END_IF
IF xMBStop_InletValve1_A_V1 THEN
	xMBStop_InletValve1_A_V1:= FALSE;
	machine.vA_V1_MainInletValve.fastStop ();
	wMBStop_TankValves.0 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_N_V25	:= wMBRun_TankValves.1;
xMBStop_ManifoldValve_N_V25	:= wMBStop_TankValves.1;

xMB_ManifoldValve_N_V25:= machine.vN_V25_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_N_V25 THEN
	xMBRun_ManifoldValve_N_V25:= FALSE;
	machine.vN_V25_ManifoldValve.fastStart ();
	wMBRun_TankValves.1 := FALSE;
END_IF
IF xMBStop_ManifoldValve_N_V25 THEN
	xMBStop_ManifoldValve_N_V25:= FALSE;
	machine.vN_V25_ManifoldValve.fastStop ();
	wMBStop_TankValves.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_O_V26	:= wMBRun_TankValves.3;
xMBStop_ManifoldValve_O_V26	:= wMBStop_TankValves.3;

xMB_ManifoldValve_O_V26:= machine.vO_V26_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_O_V26 THEN
	xMBRun_ManifoldValve_O_V26:= FALSE;
	machine.vO_V26_ManifoldValve.fastStart ();
	wMBRun_TankValves.3 := FALSE;
END_IF
IF xMBStop_ManifoldValve_O_V26 THEN
	xMBStop_ManifoldValve_O_V26:= FALSE;
	machine.vO_V26_ManifoldValve.fastStop ();
	wMBStop_TankValves.3 := FALSE;
END_IF	

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_DrainInletValve_D_V6		:= wMBRun_TankValves.4;
xMBStop_DrainInletValve_D_V6	:= wMBStop_TankValves.4;

xMB_DrainInletValve_D_V6:= machine.vD_V6_inletDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_DrainInletValve_D_V6 THEN
	xMBRun_DrainInletValve_D_V6:= FALSE;
	machine.vD_V6_inletDrainValve.fastStart ();
	wMBRun_TankValves.4 := FALSE;
END_IF
IF xMBStop_DrainInletValve_D_V6 THEN
	xMBStop_DrainInletValve_D_V6:= FALSE;
	machine.vD_V6_inletDrainValve.fastStop ();
	wMBStop_TankValves.4 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_OverpressureValve_F_V4		:= wMBRun_TankValves.5;
xMBStop_OverpressureValve_F_V4		:= wMBStop_TankValves.5;

xMB_OverpressureValve_F_V4:= machine.vF_V4_TankDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_OverpressureValve_F_V4 THEN
	xMBRun_OverpressureValve_F_V4:= FALSE;
	machine.vF_V4_TankDrainValve.fastStart ();
	wMBRun_TankValves.5 := FALSE;
END_IF
IF xMBStop_OverpressureValve_F_V4 THEN
	xMBStop_OverpressureValve_F_V4:= FALSE;
	machine.vF_V4_TankDrainValve.fastStop ();
	wMBStop_TankValves.5 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_CleaningManifoldValve_J1_V10		:= wMBRun_TankValves.11;
xMBStop_CleaningManifoldValve_J1_V10		:= wMBStop_TankValves.11;

xMB_CleaningManifoldValve_J1_V10:= machine.vJ1_V10_collectorDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_CleaningManifoldValve_J1_V10 THEN
	xMBRun_CleaningManifoldValve_J1_V10:= FALSE;
	machine.vJ1_V10_collectorDrainValve.fastStart ();
	wMBRun_TankValves.11 := FALSE;
END_IF
IF xMBStop_CleaningManifoldValve_J1_V10 THEN
	xMBStop_CleaningManifoldValve_J1_V10:= FALSE;
	machine.vJ1_V10_collectorDrainValve.fastStop ();
	wMBStop_TankValves.11 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AddValveForCleaning_J2_V11		:= wMBRun_TankValves.12;
xMBStop_AddValveForCleaning_J2_V11		:= wMBStop_TankValves.12;

xMB_AddValveForCleaning_J2_V11:= machine.vJ2_V11_collectorDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_AddValveForCleaning_J2_V11 THEN
	xMBRun_AddValveForCleaning_J2_V11:= FALSE;
	machine.vJ2_V11_collectorDrainValve.fastStart ();
	wMBRun_TankValves.12 := FALSE;
END_IF
IF xMBStop_AddValveForCleaning_J2_V11 THEN
	xMBStop_AddValveForCleaning_J2_V11:= FALSE;
	machine.vJ2_V11_collectorDrainValve.fastStop ();
	wMBStop_TankValves.12 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_P_V27		:= wMBRun_TankValves.13;
xMBStop_ManifoldValve_P_V27		:= wMBStop_TankValves.13;

xMB_ManifoldValve_P_V27:= machine.vP_V27_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_P_V27 THEN
	xMBRun_ManifoldValve_P_V27:= FALSE;
	machine.vP_V27_ManifoldValve.fastStart ();
	wMBRun_TankValves.13 := FALSE;
END_IF
IF xMBStop_ManifoldValve_P_V27 THEN
	xMBStop_ManifoldValve_P_V27:= FALSE;
	machine.vP_V27_ManifoldValve.fastStop ();
	wMBStop_TankValves.13 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_R_V28		:= wMBRun_TankValves.14;
xMBStop_ManifoldValve_R_V28		:= wMBStop_TankValves.14;

xMB_ManifoldValve_R_V28:= machine.vR_V28_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_R_V28 THEN
	xMBRun_ManifoldValve_R_V28:= FALSE;
	machine.vR_V28_ManifoldValve.fastStart ();
	wMBRun_TankValves.14 := FALSE;
END_IF
IF xMBStop_ManifoldValve_R_V28 THEN
	xMBStop_ManifoldValve_R_V28:= FALSE;
	machine.vR_V28_ManifoldValve.fastStop ();
	wMBStop_TankValves.14 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_S_V29		:= wMBRun_TankValves.15;
xMBStop_ManifoldValve_S_V29		:= wMBStop_TankValves.15;

xMB_ManifoldValve_S_V29:= machine.vS_V29_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_S_V29 THEN
	xMBRun_ManifoldValve_S_V29:= FALSE;
	machine.vS_V29_ManifoldValve.fastStart ();
	wMBRun_TankValves.15 := FALSE;
END_IF
IF xMBStop_ManifoldValve_S_V29 THEN
	xMBStop_ManifoldValve_S_V29:= FALSE;
	machine.vS_V29_ManifoldValve.fastStop ();
	wMBStop_TankValves.15 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_Y_V31_Rinsing		:= wMBRun_BufferValves.13;
xMBStop_Y_V31_Rinsing		:= wMBStop_BufferValves.13;

xMB_RinseValve_Y_V31:= machine.vY_V31_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_Y_V31_Rinsing THEN
	xMBRun_Y_V31_Rinsing:= FALSE;
	machine.vY_V31_RinsingCollectorValve.fastStart ();
	wMBRun_BufferValves.13 := FALSE;
END_IF
IF xMBStop_Y_V31_Rinsing THEN
	xMBStop_Y_V31_Rinsing:= FALSE;
	machine.vY_V31_RinsingCollectorValve.fastStop ();
	wMBStop_BufferValves.13 := FALSE;
END_IF
(* ###################################################################################################################### *)
xMBRun_Z_V32_Rinsing		:= wMBRun_BufferValves.14;
xMBStop_Z_V32_Rinsing		:= wMBStop_BufferValves.14;

xMB_RinseValve_Z_V32:= machine.vZ_V32_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_Z_V32_Rinsing THEN
	xMBRun_Z_V32_Rinsing:= FALSE;
	machine.vZ_V32_RinsingCollectorValve.fastStart ();
	wMBRun_BufferValves.14 := FALSE;
END_IF
IF xMBStop_Z_V32_Rinsing THEN
	xMBStop_Z_V32_Rinsing:= FALSE;
	machine.vZ_V32_RinsingCollectorValve.fastStop ();
	wMBStop_BufferValves.14 := FALSE;
END_IF
(* ###################################################################################################################### *)
xMBRun_CIPValve_T_V2		:= wMBRun_BufferValves.15;
xMBStop_CIPValve_T_V2		:= wMBStop_BufferValves.15;

xMB_CIPValve_T_V2:= machine.vT_V2_CIPValve.state.out;
(* ##################################################################################### *)
IF xMBRun_CIPValve_T_V2 THEN
	xMBRun_CIPValve_T_V2:= FALSE;
	machine.vT_V2_CIPValve.fastStart ();
	wMBRun_BufferValves.15 := FALSE;
END_IF
IF xMBStop_CIPValve_T_V2 THEN
	xMBStop_CIPValve_T_V2:= FALSE;
	machine.vT_V2_CIPValve.fastStop ();
	wMBStop_BufferValves.15 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
