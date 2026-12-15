__METADATA__
{
  "v3Meta": {
    "objectGuid": "2255a69d-62e0-4f4b-948c-95c572880503",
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
PROGRAM MB_StateAlarmTank
(*
	Purpose     : Packs buffer tank alarm flags into Modbus alarm words 403003 onward for the HMI.
	Called from : POU_Tank_Slow
*)
VAR
	Refr_03: BIT_AS_WORD;
	Refr_04: BIT_AS_WORD;
	Refr_05: BIT_AS_WORD;
	Refr_06: BIT_AS_WORD;
	Refr_07: BIT_AS_WORD;
	
END_VAR
__IMPLEMENTATION__
(* ######################################################################################### *)
(* ######################################################################################### *)
(* ##################################################### *)

(* 403003 *)
Refr_03(
	B00:= xTank_MBErr_FAULT, 
	B01:= xTank_MBErr_PLC, 
	B02:= xTank_MBErr_TempOvr, 
	B03:= xTank_MBErr_HeatingTime, 
	B04:= xTank_MBErr_CycleTime, 
	B05:= xTank_MBErr_TankFull, 
	B06:= xTank_MBErr_PressureNoControl, 
	B07:= xTank_MBErr_TimeOut_AirpressurePump, 
	B08:= xTank_MBErr_LeakDetectioMinorPumpAL25MG06, 
	B09:= xTank_MBErr_Mixing_Failure_BMS_AL25MG01, 
	B10:= xTank_MBErr_Mixing_BKC1_AA02_BMS_BKC1_AA02, 
	B11:= FALSE, 
	B12:= xTank_MBErr_EMRG_STOP, 
	B13:= xTank_MBErr_HMI_No_RDY, 
	B14:= FALSE, 
	B15:= xTank_MBErr_Ext_Err, 
	W=> g_W_Tank_MBErr0);
	
(* ######################################################################################### *)
(* ##################################################### *)
(* 403004 *)
Refr_04(
	B00:= xTank_MBErr_TankLevelSensorOFF, 
	B01:= FALSE, 
	B02:= xTank_MBErr_MAX_LEVEL_RINSE_WATERTANK, 
	B03:= xTank_MBErr_Alcohol_Over, 
	B04:= xTank_MBErr_RinseValveX_O, 
	B05:= xTank_MBErr_RinseValveX_C, 
	B06:= xTank_MBErr_RinseValveY_O, 
	B07:= xTank_MBErr_RinseValveY_C, 
	B08:= xTank_MBErr_ProductFeedingBuffertank_O, 
	B09:= xTank_MBErr_ProductFeedingBuffertank_C, 
	B10:= xTank_MBErr_DrainValveBuffertank_O, 
	B11:= xTank_MBErr_DrainValveBuffertank_C, 
	B12:= xTank_MBErr_SafetyValveCleaning_O, 
	B13:= xTank_MBErr_SafetyValveCleaning_C, 
	B14:= xTank_MBErr_RinsewaterPressureControlBuffertank_O, 
	B15:= xTank_MBErr_RinsewaterPressureControlBuffertank_C, 
	W=> g_W_Tank_MBErr1);

(* ######################################################################################### *)
(* ##################################################### *)
(* ##################################################### *)
Refr_05(
	B00:= xTank_MBErr_TankDrainValve_I_O, 
	B01:= xTank_MBErr_TankDrainValve_I_C, 
	B02:= xTank_MBErr_CIPValve_T_O, 
	B03:= xTank_MBErr_CIPValve_T_C, 
	B04:= xTank_MBErr_CleaningValve_O_O, 
	B05:= xTank_MBErr_CleaningValve_O_C, 
	B06:= xTank_MBErr_CleaningValve_P_O, 
	B07:= xTank_MBErr_CleaningValve_P_C, 
	B08:= xTank_MBErr_CleaningValve_R_O, 
	B09:= xTank_MBErr_CleaningValve_R_C, 
	B10:= xTank_MBErr_CleaningValve_S_O, 
	B11:= xTank_MBErr_CleaningValve_S_C, 
	B12:= xTank_MBErr_CollectorDrainValve_J1_O, 
	B13:= xTank_MBErr_CollectorDrainValve_J1_C, 
	B14:= xTank_MBErr_ProductFeedingValve_A_O, 
	B15:= xTank_MBErr_ProductFeedingValve_A_C, 
	W=> g_W_Tank_MBErr2);
	

	
(* ######################################################################################### *)
(* ##################################################### *)
(* 403006 *)
Refr_06(
	B00:= xTank_MBErr_ProductFeedingValve_L_O, 
	B01:= xTank_MBErr_ProductFeedingValve_L_C, 
	B02:= xTank_MBErr_InletDrainValve_D_O, 
	B03:= xTank_MBErr_InletDrainValve_D_C, 
	B04:= xTank_MBErr_CollectorDrainValve_J2_O, 
	B05:= xTank_MBErr_CollectorDrainValve_J2_C, 
	B06:= xTank_MBErr_ManifoldValve_N_O, 
	B07:= xTank_MBErr_ManifoldValve_N_C, 
	B08:= xTank_MBErr_CollectorDrainValve_H_O, 
	B09:= xTank_MBErr_CollectorDrainValve_H_C, 
	B10:= xTank_MBErr_CollectorDrainValve_I_O, 
	B11:= xTank_MBErr_CollectorDrainValve_I_C, 
	B12:= xTank_MBErr_RinseValveZ_O, 
	B13:= xTank_MBErr_RinseValveZ_C, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> g_W_Tank_MBErr3);


	
(* ######################################################################################### *)
(* ##################################################### *)
(* 403007 *)
Refr_07(
	B00:= g_b_Tank_MBErr_Nozzle1_Valve_O, 
	B01:= g_b_Tank_MBErr_Nozzle1_Valve_C, 
	B02:= g_b_Tank_MBErr_Nozzle2_Valve_O, 
	B03:= g_b_Tank_MBErr_Nozzle2_Valve_C, 
	B04:= g_b_Tank_MBErr_Nozzle3_Valve_O, 
	B05:= g_b_Tank_MBErr_Nozzle3_Valve_C, 
	B06:= g_b_Tank_MBErr_Nozzle4_Valve_O, 
	B07:= g_b_Tank_MBErr_Nozzle4_Valve_C, 
	B08:= g_b_Tank_MBErr_Nozzle5_Valve_O, 
	B09:= g_b_Tank_MBErr_Nozzle5_Valve_C, 
	B10:= g_b_Tank_MBErr_Nozzle6_Valve_O, 
	B11:= g_b_Tank_MBErr_Nozzle6_Valve_C, 
	B12:= g_b_Tank_MBErr_Nozzle7_Valve_O, 
	B13:= g_b_Tank_MBErr_Nozzle7_Valve_C, 
	B14:= g_b_Tank_MBErr_Nozzle8_Valve_O, 
	B15:= g_b_Tank_MBErr_Nozzle8_Valve_C, 
	W=> g_W_Tank_MBErr4);


(* ######################################################################################### *)
(* ######################################################################################### *)
	
(* ######################################################################################### *)
(* ######################################################################################### *)
	


(* ######################################################################################### *)
(* ######################################################################################### *)
