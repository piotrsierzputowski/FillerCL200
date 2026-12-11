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
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_InletValve1_A	:= R403072.0;
xMBStop_InletValve1_A	:= R403073.0;

xMB_InletValve1_A:= machine.vA_MainInletValve.state.out;
(* ##################################################################################### *)
IF xMBRun_InletValve1_A THEN
	xMBRun_InletValve1_A:= FALSE;
	machine.vA_MainInletValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_1111_1110);
END_IF
IF xMBStop_InletValve1_A THEN
	xMBStop_InletValve1_A:= FALSE;
	machine.vA_MainInletValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_1111_1110);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_N	:= R403072.1;
xMBStop_ManifoldValve_N	:= R403073.1;

xMB_ManifoldValve_N:= machine.vN_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_N THEN
	xMBRun_ManifoldValve_N:= FALSE;
	machine.vN_ManifoldValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_1111_1101);
END_IF
IF xMBStop_ManifoldValve_N THEN
	xMBStop_ManifoldValve_N:= FALSE;
	machine.vN_ManifoldValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_1111_1101);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SprayballValve_I	:= R403072.2;
xMBStop_SprayballValve_I	:= R403073.2;

xMB_SprayballValve_I:= machine.vI_sprayBollsValve.state.out;
(* ##################################################################################### *)
IF xMBRun_SprayballValve_I THEN
	xMBRun_SprayballValve_I:= FALSE;
	 machine.vI_sprayBollsValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_1111_1011);
END_IF
IF xMBStop_SprayballValve_I THEN
	xMBStop_SprayballValve_I:= FALSE;
	 machine.vI_sprayBollsValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_1111_1011);
END_IF 

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_O	:= R403072.3;
xMBStop_ManifoldValve_O	:= R403073.3;

xMB_ManifoldValve_O:= machine.vO_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_O THEN
	xMBRun_ManifoldValve_O:= FALSE;
	machine.vO_ManifoldValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_1111_0111);
END_IF
IF xMBStop_ManifoldValve_O THEN
	xMBStop_ManifoldValve_O:= FALSE;
	machine.vO_ManifoldValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_1111_0111);
END_IF	

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_DrainInletValve_D		:= R403072.4;
xMBStop_DrainInletValve_D	:= R403073.4;

xMB_DrainInletValve_D:= machine.vD_inletDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_DrainInletValve_D THEN
	xMBRun_DrainInletValve_D:= FALSE;
	machine.vD_inletDrainValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_1110_1111);
END_IF
IF xMBStop_DrainInletValve_D THEN
	xMBStop_DrainInletValve_D:= FALSE;
	machine.vD_inletDrainValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_1110_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_OverpressureValve_F		:= R403072.5;
xMBStop_OverpressureValve_F		:= R403073.5;

xMB_OverpressureValve_F:= machine.vF_TankDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_OverpressureValve_F THEN
	xMBRun_OverpressureValve_F:= FALSE;
	machine.vF_TankDrainValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_1101_1111);
END_IF
IF xMBStop_OverpressureValve_F THEN
	xMBStop_OverpressureValve_F:= FALSE;
	machine.vF_TankDrainValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_1101_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SprayballManifoldValve_H		:= R403072.6;
xMBStop_SprayballManifoldValve_H	:= R403073.6;

xMB_SprayballManifoldValve_H:= machine.vH_sprayBollsValve.state.out;
(* ##################################################################################### *)
IF xMBRun_SprayballManifoldValve_H THEN
	xMBRun_SprayballManifoldValve_H:= FALSE;
	machine.vH_sprayBollsValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_1011_1111);
END_IF
IF xMBStop_SprayballManifoldValve_H THEN
	xMBStop_SprayballManifoldValve_H:= FALSE;
	machine.vH_sprayBollsValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_1011_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*xMBRun_SprayballValve_H11		:= R403072.7;
xMBStop_SprayballValve_H11		:= R403073.7;

xMB_SprayballValve_H11:= machine.vH11_sprayBollValve1.state.out;
(* ##################################################################################### *)
IF xMBRun_SprayballValve_H11 THEN
	xMBRun_SprayballValve_H11:= FALSE;
	machine.vH11_sprayBollValve1.fastStart ();
	R403072:= R403072 AND ( 2#1111_1111_0111_1111);
END_IF
IF xMBStop_SprayballValve_H11 THEN
	xMBStop_SprayballValve_H11:= FALSE;
	machine.vH11_sprayBollValve1.fastStop ();
	R403073:= R403073 AND ( 2#1111_1111_0111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SprayballValve_H12		:= R403072.8;
xMBStop_SprayballValve_H12		:= R403073.8;

xMB_SprayballValve_H12:= machine.vH12_sprayBollValve2.state.out;
(* ##################################################################################### *)
IF xMBRun_SprayballValve_H12 THEN
	xMBRun_SprayballValve_H12:= FALSE;
	machine.vH12_sprayBollValve2.fastStart ();
	R403072:= R403072 AND ( 2#1111_1110_1111_1111);
END_IF
IF xMBStop_SprayballValve_H12 THEN
	xMBStop_SprayballValve_H12:= FALSE;
	machine.vH12_sprayBollValve2.fastStop ();
	R403073:= R403073 AND ( 2#1111_1110_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SprayballValve_H13		:= R403072.9;
xMBStop_SprayballValve_H13		:= R403073.9;

xMB_SprayballValve_H13:= machine.vH13_sprayBollValve3.state.out;
(* ##################################################################################### *)
IF xMBRun_SprayballValve_H13 THEN
	xMBRun_SprayballValve_H13:= FALSE;
	machine.vH13_sprayBollValve3.fastStart ();
	R403072:= R403072 AND ( 2#1111_1101_1111_1111);
END_IF
IF xMBStop_SprayballValve_H13 THEN
	xMBStop_SprayballValve_H13:= FALSE;
	machine.vH13_sprayBollValve3.fastStop ();
	R403073:= R403073 AND ( 2#1111_1101_1111_1111);
END_IF

*)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*xMBRun_MainDrainValve_I			:= R403072.10;
xMBStop_MainDrainValve_I		:= R403073.10;

xMB_MainDrainValve_I:= machine.vI_MainDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_MainDrainValve_I THEN
	xMBRun_MainDrainValve_I:= FALSE;
	machine.vI_MainDrainValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_1011_1111_1111);
END_IF
IF xMBStop_MainDrainValve_I THEN
	xMBStop_MainDrainValve_I:= FALSE;
	machine.vI_MainDrainValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_1011_1111_1111);
END_IF*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_CleaningManifoldValve_J1		:= R403072.11;
xMBStop_CleaningManifoldValve_J1		:= R403073.11;

xMB_CleaningManifoldValve_J1:= machine.vJ1_colectorDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_CleaningManifoldValve_J1 THEN
	xMBRun_CleaningManifoldValve_J1:= FALSE;
	machine.vJ1_colectorDrainValve.fastStart ();
	R403072:= R403072 AND ( 2#1111_0111_1111_1111);
END_IF
IF xMBStop_CleaningManifoldValve_J1 THEN
	xMBStop_CleaningManifoldValve_J1:= FALSE;
	machine.vJ1_colectorDrainValve.fastStop ();
	R403073:= R403073 AND ( 2#1111_0111_1111_1111);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AddValveForCleaning_J2		:= R403072.12;
xMBStop_AddValveForCleaning_J2		:= R403073.12;

xMB_AddValveForCleaning_J2:= machine.vJ2_colectorDrainValve.state.out;
(* ##################################################################################### *)
IF xMBRun_AddValveForCleaning_J2 THEN
	xMBRun_AddValveForCleaning_J2:= FALSE;
	machine.vJ2_colectorDrainValve.fastStart ();
	R403072:= R403072 AND ( 2#1110_1111_1111_1111);
END_IF
IF xMBStop_AddValveForCleaning_J2 THEN
	xMBStop_AddValveForCleaning_J2:= FALSE;
	machine.vJ2_colectorDrainValve.fastStop ();
	R403073:= R403073 AND ( 2#1110_1111_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_P		:= R403072.13;
xMBStop_ManifoldValve_P		:= R403073.13;

xMB_ManifoldValve_P:= machine.vP_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_P THEN
	xMBRun_ManifoldValve_P:= FALSE;
	machine.vP_ManifoldValve.fastStart ();
	R403072:= R403072 AND ( 2#1101_1111_1111_1111);
END_IF
IF xMBStop_ManifoldValve_P THEN
	xMBStop_ManifoldValve_P:= FALSE;
	machine.vP_ManifoldValve.fastStop ();
	R403073:= R403073 AND ( 2#1101_1111_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_R		:= R403072.14;
xMBStop_ManifoldValve_R		:= R403073.14;

xMB_ManifoldValve_R:= machine.vR_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_R THEN
	xMBRun_ManifoldValve_R:= FALSE;
	machine.vR_ManifoldValve.fastStart ();
	R403072:= R403072 AND ( 2#1011_1111_1111_1111);
END_IF
IF xMBStop_ManifoldValve_R THEN
	xMBStop_ManifoldValve_R:= FALSE;
	machine.vR_ManifoldValve.fastStop ();
	R403073:= R403073 AND ( 2#1011_1111_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ManifoldValve_S		:= R403072.15;
xMBStop_ManifoldValve_S		:= R403073.15;

xMB_ManifoldValve_S:= machine.vS_ManifoldValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ManifoldValve_S THEN
	xMBRun_ManifoldValve_S:= FALSE;
	machine.vS_ManifoldValve.fastStart ();
	R403072:= R403072 AND ( 2#0111_1111_1111_1111);
END_IF
IF xMBStop_ManifoldValve_S THEN
	xMBStop_ManifoldValve_S:= FALSE;
	machine.vS_ManifoldValve.fastStop ();
	R403073:= R403073 AND ( 2#0111_1111_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_XRinsing		:= R403070.12;
xMBStop_XRinsing		:= R403071.12;

xMB_RinseValve_X:= machine.vX_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_XRinsing THEN
	xMBRun_XRinsing:= FALSE;
	machine.vX_RinsingCollectorValve.fastStart ();
	R403070:= R403070 AND ( 2#1110_1111_1111_1111);
END_IF
IF xMBStop_XRinsing THEN
	xMBStop_XRinsing:= FALSE;
	machine.vX_RinsingCollectorValve.fastStop ();
	R403071:= R403071 AND ( 2#1110_1111_1111_1111);
END_IF
(* ###################################################################################################################### *)
xMBRun_YRinsing		:= R403070.13;
xMBStop_YRinsing		:= R403071.13;

xMB_RinseValve_Y:= machine.vY_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_YRinsing THEN
	xMBRun_YRinsing:= FALSE;
	machine.vY_RinsingCollectorValve.fastStart ();
	R403070:= R403070 AND ( 2#1101_1111_1111_1111);
END_IF
IF xMBStop_YRinsing THEN
	xMBStop_YRinsing:= FALSE;
	machine.vY_RinsingCollectorValve.fastStop ();
	R403071:= R403071 AND ( 2#1101_1111_1111_1111);
END_IF
(* ###################################################################################################################### *)
xMBRun_ZRinsing		:= R403070.14;
xMBStop_ZRinsing		:= R403071.14;

xMB_RinseValve_Z:= machine.vZ_RinsingCollectorValve.state.out;
(* ##################################################################################### *)
IF xMBRun_ZRinsing THEN
	xMBRun_ZRinsing:= FALSE;
	machine.vZ_RinsingCollectorValve.fastStart ();
	R403070:= R403070 AND ( 2#1011_1111_1111_1111);
END_IF
IF xMBStop_ZRinsing THEN
	xMBStop_ZRinsing:= FALSE;
	machine.vZ_RinsingCollectorValve.fastStop ();
	R403071:= R403071 AND ( 2#1011_1111_1111_1111);
END_IF
(* ###################################################################################################################### *)
xMBRun_CIPValve_T		:= R403070.15;
xMBStop_CIPValve_T		:= R403071.15;

xMB_CIPValve_T:= machine.vT_CIPValve.state.out;
(* ##################################################################################### *)
IF xMBRun_CIPValve_T THEN
	xMBRun_CIPValve_T:= FALSE;
	machine.vT_CIPValve.fastStart ();
	R403070:= R403070 AND ( 2#0111_1111_1111_1111);
END_IF
IF xMBStop_CIPValve_T THEN
	xMBStop_CIPValve_T:= FALSE;
	machine.vT_CIPValve.fastStop ();
	R403071:= R403071 AND ( 2#0111_1111_1111_1111);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
