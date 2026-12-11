__METADATA__
{
  "v3Meta": {
    "objectGuid": "006c6b41-1630-4dce-8f3c-02c4a3d18c15",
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
PROGRAM ALR_CLR_TANK
VAR
(*	
	a: BOOL;
	g_b_Err2_CLR_0: BOOL;
	g_b_Err2_CLR_1: BOOL;
	g_b_Err2_CLR_2: BOOL;
	g_b_Err2_CLR_3: BOOL;
	g_b_Err2_CLR_4: BOOL;
	g_b_Err2_CLR_5: BOOL;
*)
	RTEMP1: WORD;
	RTEMP1a: WORD;
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err0_CLR <>0) THEN
	(*IF (g_W_Err0_CLR AND 16#FFFF)>0 THEN*)
	IF (g_W_Tank_Err0_CLR.1) THEN		xTank_MBErr_PLC:= FALSE;								g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1111_1111_1101);		END_IF
	IF (g_W_Tank_Err0_CLR.2) THEN		xTank_MBErr_TempOvr:= FALSE;							g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1111_1111_1011);		END_IF
	IF (g_W_Tank_Err0_CLR.3) THEN		xTank_MBErr_CzasGrzania:= FALSE;						g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1111_1111_0111);		END_IF
	IF (g_W_Tank_Err0_CLR.4) THEN		xTank_MBErr_CzasCyklu:= FALSE;							g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1111_1110_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.5) THEN		xTank_MBErr_ZbiornikFull:= FALSE;						g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1111_1101_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.6) THEN		xTank_MBErr_PressureNoStering:= FALSE;					g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1111_1011_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.7) THEN		xTank_MBErr_TimeOut_AirpressurePump:= FALSE;			g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1111_0111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.8) THEN		xTank_MBErr_LeakDetectioMinorPumpAL25MG06:= FALSE;		g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1110_1111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.9) THEN		xTank_MBErr_Mixing_Failure_BMS_AL25MG01:= FALSE;		g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1101_1111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.10) THEN		xTank_MBErr_Mixing_BKC1_AA02_BMS_BKC1_AA02:= FALSE;		g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_1011_1111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.11) THEN																g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1111_0111_1111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.12) THEN		xTank_MBErr_EMRG_STOP:= FALSE;							g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1110_1111_1111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.13) THEN		xTank_MBErr_HMI_No_RDY:= FALSE;							g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1101_1111_1111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.14) THEN																g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#1011_1111_1111_1111);		END_IF
	IF (g_W_Tank_Err0_CLR.15) THEN		xTank_MBErr_Ext_Err:= FALSE;							g_W_Tank_Err0_CLR:= g_W_Tank_Err0_CLR AND ( 2#0111_1111_1111_1111);		END_IF
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err1_CLR <>0) THEN
	IF (g_W_Tank_Err1_CLR.0) THEN	xTank_MBErr_TankLevelSensorOFF	:= FALSE;					g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_1111_1110);		END_IF
	IF (g_W_Tank_Err1_CLR.1) THEN																g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_1111_1101);		END_IF
	IF (g_W_Tank_Err1_CLR.2) THEN	xTank_MBErr_MAX_LEVEL_RINSE_WATERTANK:= FALSE;				g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_1111_1011);		END_IF
	IF (g_W_Tank_Err1_CLR.3) THEN	xTank_MBErr_Alcohol_Over:= FALSE;							g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_1111_0111);		END_IF
	IF (g_W_Tank_Err1_CLR.4) THEN	xTank_MBErr_RinseValveX_O:=FALSE;							g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_1110_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.5) THEN	xTank_MBErr_RinseValveX_C:=FALSE;							g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_1101_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.6) THEN	xTank_MBErr_RinseValveY_O:=FALSE;							g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_1011_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.7) THEN	xTank_MBErr_RinseValveY_C:=FALSE;							g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1111_0111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.8) THEN		xTank_MBErr_ProductFeedingBuffertank_O:= FALSE;			g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1110_1111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.9) THEN		xTank_MBErr_ProductFeedingBuffertank_C:= FALSE;			g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1101_1111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.10) THEN		xTank_MBErr_DrainValveBuffertank_O:= FALSE;				g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_1011_1111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.11) THEN		xTank_MBErr_DrainValveBuffertank_C:= FALSE;				g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1111_0111_1111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.12) THEN		xTank_MBErr_SafteyValveCleaning_O:= FALSE;				g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1110_1111_1111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.13) THEN		xTank_MBErr_SafteyValveCleaning_C:= FALSE;				g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1101_1111_1111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.14) THEN		xTank_MBErr_RinsewaterPressureControlBuffertank_O:= FALSE;		g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#1011_1111_1111_1111);		END_IF
	IF (g_W_Tank_Err1_CLR.15) THEN		xTank_MBErr_RinsewaterPressureControlBuffertank_C:= FALSE;		g_W_Tank_Err1_CLR:= g_W_Tank_Err1_CLR AND ( 2#0111_1111_1111_1111);		END_IF
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err2_CLR <>0) THEN
	IF (g_W_Tank_Err2_CLR.0) THEN	xTank_MBErr_TankDrainValve_I_O:= FALSE;			g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (g_W_Tank_Err2_CLR.1) THEN	xTank_MBErr_TankDrainValve_I_C:= FALSE;			g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (g_W_Tank_Err2_CLR.2) THEN	xTank_MBErr_CIPValve_T_O:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (g_W_Tank_Err2_CLR.3) THEN	xTank_MBErr_CIPValve_T_C:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (g_W_Tank_Err2_CLR.4) THEN	xTank_MBErr_CleaningValve_O_O:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.5) THEN	xTank_MBErr_CleaningValve_O_C:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.6) THEN	xTank_MBErr_CleaningValve_P_O:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.7) THEN	xTank_MBErr_CleaningValve_P_C:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.8) THEN	xTank_MBErr_CleaningValve_R_O:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.9) THEN	xTank_MBErr_CleaningValve_R_C:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.10) THEN	xTank_MBErr_CleaningValve_S_O:= FALSE;	g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.11) THEN	xTank_MBErr_CleaningValve_S_C:= FALSE;	g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.12) THEN	xTank_MBErr_CollectorDrainValve_J1_O:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.13) THEN	xTank_MBErr_CollectorDrainValve_J1_C:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.14) THEN	xTank_MBErr_ProductFeedingValve_A_O:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err2_CLR.15) THEN	xTank_MBErr_ProductFeedingValve_A_C:= FALSE;		g_W_Tank_Err2_CLR:= g_W_Tank_Err2_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err3_CLR <>0) THEN
	IF (g_W_Tank_Err3_CLR.0) THEN	xTank_MBErr_ProductFeedingValve_L_O:= FALSE;		g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (g_W_Tank_Err3_CLR.1) THEN	xTank_MBErr_ProductFeedingValve_L_C:= FALSE;		g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (g_W_Tank_Err3_CLR.2) THEN	xTank_MBErr_InletDrainValve_D_O:= FALSE;			g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (g_W_Tank_Err3_CLR.3) THEN	xTank_MBErr_InletDrainValve_D_C:= FALSE;			g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (g_W_Tank_Err3_CLR.4) THEN	xTank_MBErr_CollectorDrainValve_J2_O:=FALSE;		g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.5) THEN	xTank_MBErr_CollectorDrainValve_J2_C:=FALSE;		g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.6) THEN	xTank_MBErr_ManifoldValve_N_O:=FALSE;				g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.7) THEN	xTank_MBErr_ManifoldValve_N_C:=FALSE;				g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.8) THEN	xTank_MBErr_CollectorDrainValve_H_O:=FALSE;			g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.9) THEN	xTank_MBErr_CollectorDrainValve_H_C:=FALSE;			g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.10) THEN	xTank_MBErr_CollectorDrainValve_I_O:=FALSE;			g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.11) THEN	xTank_MBErr_CollectorDrainValve_I_C:=FALSE;			g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.12) THEN	xTank_MBErr_RinseValveZ_O:=FALSE;					g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.13) THEN	xTank_MBErr_RinseValveZ_C:=FALSE;					g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.14) THEN														g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err3_CLR.15) THEN														g_W_Tank_Err3_CLR:= g_W_Tank_Err3_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err4_CLR <>0) THEN
	IF (g_W_Tank_Err4_CLR.0) THEN	g_b_Tank_MBErr_Nozzle1_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (g_W_Tank_Err4_CLR.1) THEN	g_b_Tank_MBErr_Nozzle1_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (g_W_Tank_Err4_CLR.2) THEN	g_b_Tank_MBErr_Nozzle2_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (g_W_Tank_Err4_CLR.3) THEN	g_b_Tank_MBErr_Nozzle2_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (g_W_Tank_Err4_CLR.4) THEN	g_b_Tank_MBErr_Nozzle3_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.5) THEN	g_b_Tank_MBErr_Nozzle3_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.6) THEN	g_b_Tank_MBErr_Nozzle4_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.7) THEN	g_b_Tank_MBErr_Nozzle4_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.8) THEN	g_b_Tank_MBErr_Nozzle5_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.9) THEN	g_b_Tank_MBErr_Nozzle5_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.10) THEN	g_b_Tank_MBErr_Nozzle6_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.11) THEN	g_b_Tank_MBErr_Nozzle6_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.12) THEN	g_b_Tank_MBErr_Nozzle7_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.13) THEN	g_b_Tank_MBErr_Nozzle7_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.14) THEN	g_b_Tank_MBErr_Nozzle8_Valve_O:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (g_W_Tank_Err4_CLR.15) THEN	g_b_Tank_MBErr_Nozzle8_Valve_C:= FALSE;		g_W_Tank_Err4_CLR:= g_W_Tank_Err4_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF


(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ######################################################################################################### *)
(* ######################################################################################################### *)
