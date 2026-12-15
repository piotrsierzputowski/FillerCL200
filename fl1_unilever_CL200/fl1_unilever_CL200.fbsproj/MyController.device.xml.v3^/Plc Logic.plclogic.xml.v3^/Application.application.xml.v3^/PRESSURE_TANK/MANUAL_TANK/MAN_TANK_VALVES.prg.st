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
xMBRun_InletValve1_A	:= wMBRun_TankValves.0;
xMBStop_InletValve1_A	:= wMBStop_TankValves.0;

xMB_InletValve1_A:= machine.vA_MainInletValve.state.out;
(* ##################################################################################### *)
IF xMBRun_InletValve1_A THEN
	xMBRun_InletValve1_A:= FALSE;
	machine.vA_MainInletValve.fastStart ();
	wMBRun_TankValves.0 := FALSE;
END_IF
IF xMBStop_InletValve1_A THEN
	xMBStop_InletValve1_A:= FALSE;
	machine.vA_MainInletValve.fastStop ();
	wMBStop_TankValves.0 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_N	:= wMBRun_TankValves.1;
xMBStop_ManifoldValve_N	:= wMBStop_TankValves.1;

xMB_ManifoldValve_N:= machine.vN_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_N THEN
	xMBRun_ManifoldValve_N:= FALSE;
	machine.vN_ManifoldValve.fastStart ();
	wMBRun_TankValves.1 := FALSE;
END_IF
IF xMBStop_ManifoldValve_N THEN
	xMBStop_ManifoldValve_N:= FALSE;
	machine.vN_ManifoldValve.fastStop ();
	wMBStop_TankValves.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SprayballValve_I	:= wMBRun_TankValves.2;
xMBStop_SprayballValve_I	:= wMBStop_TankValves.2;

xMB_SprayballValve_I:= machine.vI_sprayBollsValve.state.out;
(* ##################################################################################### *)
IF xMBRun_SprayballValve_I THEN
	xMBRun_SprayballValve_I:= FALSE;
	 machine.vI_sprayBollsValve.fastStart ();
	wMBRun_TankValves.2 := FALSE;
END_IF
IF xMBStop_SprayballValve_I THEN
	xMBStop_SprayballValve_I:= FALSE;
	 machine.vI_sprayBollsValve.fastStop ();
	wMBStop_TankValves.2 := FALSE;
END_IF 

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_O	:= wMBRun_TankValves.3;
xMBStop_ManifoldValve_O	:= wMBStop_TankValves.3;

xMB_ManifoldValve_O:= machine.vO_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_O THEN
	xMBRun_ManifoldValve_O:= FALSE;
	machine.vO_ManifoldValve.fastStart ();
	wMBRun_TankValves.3 := FALSE;
END_IF
IF xMBStop_ManifoldValve_O THEN
	xMBStop_ManifoldValve_O:= FALSE;
	machine.vO_ManifoldValve.fastStop ();
	wMBStop_TankValves.3 := FALSE;
END_IF	

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_DrainInletValve_D		:= wMBRun_TankValves.4;
xMBStop_DrainInletValve_D	:= wMBStop_TankValves.4;

xMB_DrainInletValve_D:= machine.vD_inletDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_DrainInletValve_D THEN
	xMBRun_DrainInletValve_D:= FALSE;
	machine.vD_inletDrainValve.fastStart ();
	wMBRun_TankValves.4 := FALSE;
END_IF
IF xMBStop_DrainInletValve_D THEN
	xMBStop_DrainInletValve_D:= FALSE;
	machine.vD_inletDrainValve.fastStop ();
	wMBStop_TankValves.4 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_OverpressureValve_F		:= wMBRun_TankValves.5;
xMBStop_OverpressureValve_F		:= wMBStop_TankValves.5;

xMB_OverpressureValve_F:= machine.vF_TankDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_OverpressureValve_F THEN
	xMBRun_OverpressureValve_F:= FALSE;
	machine.vF_TankDrainValve.fastStart ();
	wMBRun_TankValves.5 := FALSE;
END_IF
IF xMBStop_OverpressureValve_F THEN
	xMBStop_OverpressureValve_F:= FALSE;
	machine.vF_TankDrainValve.fastStop ();
	wMBStop_TankValves.5 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SprayballManifoldValve_H		:= wMBRun_TankValves.6;
xMBStop_SprayballManifoldValve_H	:= wMBStop_TankValves.6;

xMB_SprayballManifoldValve_H:= machine.vH_sprayBollsValve.state.out;
(* ##################################################################################### *)
IF xMBRun_SprayballManifoldValve_H THEN
	xMBRun_SprayballManifoldValve_H:= FALSE;
	machine.vH_sprayBollsValve.fastStart ();
	wMBRun_TankValves.6 := FALSE;
END_IF
IF xMBStop_SprayballManifoldValve_H THEN
	xMBStop_SprayballManifoldValve_H:= FALSE;
	machine.vH_sprayBollsValve.fastStop ();
	wMBStop_TankValves.6 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_CleaningManifoldValve_J1		:= wMBRun_TankValves.11;
xMBStop_CleaningManifoldValve_J1		:= wMBStop_TankValves.11;

xMB_CleaningManifoldValve_J1:= machine.vJ1_collectorDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_CleaningManifoldValve_J1 THEN
	xMBRun_CleaningManifoldValve_J1:= FALSE;
	machine.vJ1_collectorDrainValve.fastStart ();
	wMBRun_TankValves.11 := FALSE;
END_IF
IF xMBStop_CleaningManifoldValve_J1 THEN
	xMBStop_CleaningManifoldValve_J1:= FALSE;
	machine.vJ1_collectorDrainValve.fastStop ();
	wMBStop_TankValves.11 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AddValveForCleaning_J2		:= wMBRun_TankValves.12;
xMBStop_AddValveForCleaning_J2		:= wMBStop_TankValves.12;

xMB_AddValveForCleaning_J2:= machine.vJ2_collectorDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_AddValveForCleaning_J2 THEN
	xMBRun_AddValveForCleaning_J2:= FALSE;
	machine.vJ2_collectorDrainValve.fastStart ();
	wMBRun_TankValves.12 := FALSE;
END_IF
IF xMBStop_AddValveForCleaning_J2 THEN
	xMBStop_AddValveForCleaning_J2:= FALSE;
	machine.vJ2_collectorDrainValve.fastStop ();
	wMBStop_TankValves.12 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_P		:= wMBRun_TankValves.13;
xMBStop_ManifoldValve_P		:= wMBStop_TankValves.13;

xMB_ManifoldValve_P:= machine.vP_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_P THEN
	xMBRun_ManifoldValve_P:= FALSE;
	machine.vP_ManifoldValve.fastStart ();
	wMBRun_TankValves.13 := FALSE;
END_IF
IF xMBStop_ManifoldValve_P THEN
	xMBStop_ManifoldValve_P:= FALSE;
	machine.vP_ManifoldValve.fastStop ();
	wMBStop_TankValves.13 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_R		:= wMBRun_TankValves.14;
xMBStop_ManifoldValve_R		:= wMBStop_TankValves.14;

xMB_ManifoldValve_R:= machine.vR_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_R THEN
	xMBRun_ManifoldValve_R:= FALSE;
	machine.vR_ManifoldValve.fastStart ();
	wMBRun_TankValves.14 := FALSE;
END_IF
IF xMBStop_ManifoldValve_R THEN
	xMBStop_ManifoldValve_R:= FALSE;
	machine.vR_ManifoldValve.fastStop ();
	wMBStop_TankValves.14 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_S		:= wMBRun_TankValves.15;
xMBStop_ManifoldValve_S		:= wMBStop_TankValves.15;

xMB_ManifoldValve_S:= machine.vS_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_S THEN
	xMBRun_ManifoldValve_S:= FALSE;
	machine.vS_ManifoldValve.fastStart ();
	wMBRun_TankValves.15 := FALSE;
END_IF
IF xMBStop_ManifoldValve_S THEN
	xMBStop_ManifoldValve_S:= FALSE;
	machine.vS_ManifoldValve.fastStop ();
	wMBStop_TankValves.15 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_XRinsing		:= wMBRun_BufferValves.12;
xMBStop_XRinsing		:= wMBStop_BufferValves.12;

xMB_RinseValve_X:= machine.vX_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_XRinsing THEN
	xMBRun_XRinsing:= FALSE;
	machine.vX_RinsingCollectorValve.fastStart ();
	wMBRun_BufferValves.12 := FALSE;
END_IF
IF xMBStop_XRinsing THEN
	xMBStop_XRinsing:= FALSE;
	machine.vX_RinsingCollectorValve.fastStop ();
	wMBStop_BufferValves.12 := FALSE;
END_IF
(* ###################################################################################################################### *)
xMBRun_YRinsing		:= wMBRun_BufferValves.13;
xMBStop_YRinsing		:= wMBStop_BufferValves.13;

xMB_RinseValve_Y:= machine.vY_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_YRinsing THEN
	xMBRun_YRinsing:= FALSE;
	machine.vY_RinsingCollectorValve.fastStart ();
	wMBRun_BufferValves.13 := FALSE;
END_IF
IF xMBStop_YRinsing THEN
	xMBStop_YRinsing:= FALSE;
	machine.vY_RinsingCollectorValve.fastStop ();
	wMBStop_BufferValves.13 := FALSE;
END_IF
(* ###################################################################################################################### *)
xMBRun_ZRinsing		:= wMBRun_BufferValves.14;
xMBStop_ZRinsing		:= wMBStop_BufferValves.14;

xMB_RinseValve_Z:= machine.vZ_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ZRinsing THEN
	xMBRun_ZRinsing:= FALSE;
	machine.vZ_RinsingCollectorValve.fastStart ();
	wMBRun_BufferValves.14 := FALSE;
END_IF
IF xMBStop_ZRinsing THEN
	xMBStop_ZRinsing:= FALSE;
	machine.vZ_RinsingCollectorValve.fastStop ();
	wMBStop_BufferValves.14 := FALSE;
END_IF
(* ###################################################################################################################### *)
xMBRun_CIPValve_T		:= wMBRun_BufferValves.15;
xMBStop_CIPValve_T		:= wMBStop_BufferValves.15;

xMB_CIPValve_T:= machine.vT_CIPValve.state.out;
(* ##################################################################################### *)
IF xMBRun_CIPValve_T THEN
	xMBRun_CIPValve_T:= FALSE;
	machine.vT_CIPValve.fastStart ();
	wMBRun_BufferValves.15 := FALSE;
END_IF
IF xMBStop_CIPValve_T THEN
	xMBStop_CIPValve_T:= FALSE;
	machine.vT_CIPValve.fastStop ();
	wMBStop_BufferValves.15 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
