__METADATA__
{
  "v3Meta": {
    "objectGuid": "7c654788-7a78-4f3e-80c3-fc9f758bd0ee",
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
PROGRAM MB_StateRefresh_MFill
(*
	Purpose     : Packs filler status and alarm flags into Modbus state words (40001 onward) for the HMI.
	Called from : POU_Slow
*)
VAR
	Refr_001: BIT_AS_WORD;
	Refr_002: BIT_AS_WORD;
	Refr_008: BIT_AS_WORD;
	Refr_009: BIT_AS_WORD; 
	Refr_010: BIT_AS_WORD;
	Refr_014: BIT_AS_WORD;
	Refr_015: BIT_AS_WORD;
	Refr_016: BIT_AS_WORD;
	Refr_017: BIT_AS_WORD;
	Refr_018: BIT_AS_WORD;
	Refr_019: BIT_AS_WORD;
	Refr_022: BIT_AS_WORD;
	Refr_023: BIT_AS_WORD;
	Refr_024: BIT_AS_WORD;
	Refr_025: BIT_AS_WORD;
	Refr_045: BIT_AS_WORD;
	Refr_046: BIT_AS_WORD;
	Refr_049: BIT_AS_WORD;
	Refr_1230: BIT_AS_WORD;
	Refr_1233: BIT_AS_WORD;
	Refr_1235: BIT_AS_WORD;	
END_VAR
__IMPLEMENTATION__
(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)
(* 40001 *)
Refr_001(
	B00:= xMB_RUN, 
	B01:= xMB_Z7_Active, 
	B02:= xMB_START, 
	B03:= xMB_DOOR1, 
	B04:= xMB_DOOR2, 
	B05:= xMB_PWR, 
	B06:= xMB_Tank_Empty, 
	B07:= xMB_Ovr_Nal, 
	B08:= xMB_Ovr_Capper, 
	B09:= xMB_OpWait, 
	B10:= xMB_Queue, 
	B11:= xMB_MaxTime_ExtPump, 
	B12:= xMB_STOP, 
	B13:= xMB_ExtStart_EN, 
	B14:= xMB_NozzleColision, 
	B15:= xMB_InitDrives, 
	W=> wMB_StateMachine);

(* ############################################################ *)
(* 40002 *)
Refr_002(
	B00:= xMB_BurkertConfigurating, 
	B01:= FALSE, 
	B02:= FALSE, 
	B03:= xMBErr_FromZ2, 
	B04:= xMB_PressureNotOk, 
	B05:= xMB_LineControlPurgeNotReady, 
	B06:= xMB_NoCommWithCPU, 
	B07:= xMB_StopTankEmptying, 
	B08:= ETH_Cap1ToFl.estopStatus AND ETH_Cap1ToFl.guardStatus, 
	B09:= machine.safetyStatus.fillerRDY AND machine.safetyStatus.multicarrierRDY, 
	B10:= ETH_PDPToFl_estopStatus AND ETH_PDPToFl_guardStatus, 
	B11:= xMB_ESTOP_NotReleased, 
	B12:= xMB_GUARD_Opened, 
	B13:= xMB_FormatChange, 
	B14:= xMB_TransparentMode, 
	B15:= xMB_START_HMI, 
	W=> wMB_StateSafety);
	
(* ############################################################ *)
(* 40008 *)
Refr_008(
	B00:= xMB_MANUAL, 
	B01:= xMB_Vent_Start, 
	B02:= xMB_Vent_Stop, 
	B03:= xMB_AutoVentingStart, 
	B04:= xMB_AutoVentingStop, 
	B05:= xMB_SepInFiller, 
	B06:= machine.tankVolume.state.tankRunPause,    //xMB_Pump_PAUSE, 
	B07:= machine.tankVolume.state.tankRunWork,   //xMB_Pump_RUN, 
	B08:= xMB_SepOutFiller, 
	B09:= xMB_TRN, 
	B10:= xMB_Nozzle_GD_EN, 
	B11:= xMB_Centr_GD_EN, 
	B12:= xMB_SepOutFiller_2, 
	B13:= xMB_Ryn, 
	B14:= xMB_INIT_Start, 
	B15:= xMB_INIT_Stop, 
	W=> wMB_StateManual1);


	
(* ############################################################ *)
(* 40009 *)
Refr_009(
	B00:= xMB_Nozzle_Home_Start, 
	B01:= xMB_Nozzle_Home_Stop, 
	B02:= xMB_Nozzle_Pos_Max, 
	B03:= xMB_Nozzle_Pos_Mid2, 
	B04:= xMB_Nozzle_Pos_Min, 
	B05:= xMB_Centr, 
	B06:= xMB_Nitrogen, 
	B07:= xMB_Diverter, 
	B08:= xMB_Valve_Suction, 
	B09:= xMB_Valve_Delivery, 
	B10:= xMB_MZ_CylHead, 
	B11:= xMB_RESET_DRIVES, 
	B12:= xMB_SepSens_ON, 
	B13:= xMB_MainValve1, 
	B14:= xMB_Nozzle_Pos_Mid1, 
	B15:= xMB_MainValve2, 
	W=> wMB_StateManual2);
	
(* ############################################################ *)
(* 40010 *)
Refr_010(
	B00:= xMB_PusherCyl_Home_Start, 
	B01:= xMB_PusherCyl_Home_Stop, 
	B02:= xMB_PusherCyl_Cycle, 
	B03:= xMB_Trn_Home_Start, 
	B04:= xMB_Trn_Home_Stop, 
	B05:= xMB_Trn_Cycle, 
	B06:= xMB_Trn_Fast, 
	B07:= xMB_Cleaning, 
	B08:= xMB_Mixer, 
	B09:= xMB_CENTR_Home_Start, 
	B10:= xMB_CENTR_Home_Stop, 
	B11:= xMB_CENTR_Pos_Wait, 
	B12:= xMB_CENTR_Pos_Grip, 
	B13:= xMB_DOOR_DIS, 
	B14:= xMB_Pump_1_PAUSE, 
	B15:= xMB_Pump_1_RUN, 
	W=> wMB_StateManual3);

	
	
(* ############################################################ *)
(* 40014 *)
Refr_014(
	B00:= xMB_Suction_EZ1, 
	B01:= xMB_Suction_EZ2, 
	B02:= xMB_Suction_EZ3, 
	B03:= xMB_ExtDeviceWork, 
	B04:= xMBSt_RotatorsSetingZero, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= xMB_DryRunBlockState, 
	B12:= xMB_STAT_BREAK_PAX, 
	B13:= xMB_AutoFillerTest, 
	B14:= xMB_FillerTestCycleRunning, 
	B15:= FALSE, 
	W=> wMB_StateOptions);
	
(* ############################################################ *)
(* 40015 *)
Refr_015(
	B00:= wMBInfoClean_ConfirmContainerProductRecycleConnected, 
	B01:= wMBInfoClean_ConfirmContainerDirtyWaterConnected, 
	B02:= xMB_UNS_Block, 
	B03:= xMB_VentingRequest, 
	B04:= FALSE, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= xMB_FirstPush, 
	B11:= xMB_CenterPseMoveConfirm, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= xMB_FirstCycle, 
	B15:= xMB_EndOfLiquid, 
	W=> wMB_StatePopups);
	
(* ############################################################ *)
(* 40016 *)
Refr_016(
	B00:= xMB_EZ_Nozzle1, 
	B01:= xMB_EZ_Nozzle2, 
	B02:= xMB_EZ_Nozzle3, 
	B03:= xMB_EZ_Nozzle4, 
	B04:= xMB_EZ_Nozzle5, 
	B05:= xMB_EZ_Nozzle6, 
	B06:= xMB_DV1_TestCycle, 
	B07:= xMB_DV2_TestCycle, 
	B08:= xMB_DV1_VentCycle, 
	B09:= xMB_DV2_VentCycle, 
	B10:= xMB_DV5_TestCycle, 
	B11:= xMB_DV6_TestCycle, 
	B12:= xMB_CleanOnWork, 
	B13:= xMB_Sanitation, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_StateNozzleValves);

(* ############################################################ *)
(* 40017 *)
Refr_017(
	B00:= FALSE, 
	B01:= xMB_VacumCleaner, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= xMB_DV1_Vent_Start, 
	B06:= xMB_DV1_Vent_Stop, 
	B07:= xMB_DV1_Cleaning, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= xMB_Homing_Run_DV1, 
	B11:= xMB_Homing_End_DV1, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= xMB_DV2_Vent_Start, 
	W=> wMB_StateDV1);
	
(* ############################################################ *)
(* 40018 *)
Refr_018(
	B00:= xMB_DV2_Vent_Stop, 
	B01:= xMB_DV2_Cleaning, 
	B02:= FALSE, 
	B03:= xMB_PackBlow, 
	B04:= xMB_Homing_Run_DV2, 
	B05:= xMB_Homing_End_DV2, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_StateDV2);

	
(* ############################################################ *)
(* 40019 *)
Refr_019(
	B00:= xMB_EZ_SepPreheat1, 
	B01:= xMB_EZ_CylPreheat1, 
	B02:= xMB_EZ_CentrPreheat1, 
	B03:= xMB_EZ_VacuumPreheat1, 
	B04:= xMB_EZ_CylLiftPreheat1, 
	B05:= FALSE, 
	B06:= xMB_EZ_SepSealing1, 
	B07:= xMB_EZ_CylSealing1, 
	B08:= xMB_Pump_2_PAUSE, 
	B09:= xMB_Pump_2_RUN, 
	B10:= xMB_EZ_SepFeed, 
	B11:= xMB_StartFeed, 
	B12:= FALSE, 
	B13:= xMB_EndTank, 
	B14:= FALSE, 
	B15:= xMB_Err_MaxCapperTime_Z5, 
	W=> wMB_StateSealing);
	
	
(* ############################################################ *)
Refr_022(
	B00:= xMBHoldUp_All, 
	B01:= xMBHoldUp_NoPackage, 
	B02:= xMBHoldUp_Overflow, 
	B03:= xMBHoldUp_TankLowLevel, 
	B04:= xMBHoldUp_TankPressureOutRange, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_StateHoldUp);

(* ############################################################ *)
(* 40023 *)
Refr_023(
	B00:= FALSE, 
	B01:= FALSE, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= FALSE, 
	B06:= xMBEndProd, 
	B07:= xMB_StartProduction, 
	B08:= FALSE(*Filler1_Command.MaterialInterlock*), 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_StateProduction);
	

(* ############################################################ *)
(* 40024 *)
Refr_024(
	B00:= xMB_EZ_Doz1, 
	B01:= xMB_EZ_Doz2, 
	B02:= xMB_EZ_Diverter1, 
	B03:= xMB_EZ_Diverter2, 
	B04:= xMB_EZ_ValveIN_1, 
	B05:= xMB_EZ_ValveIN_2, 
	B06:= xMB_EZ_NozzlesToCleaning, 
	B07:= xMB_EZ_OverflowR, 
	B08:= machine.state.pickPlaceMCSimulation, 
	B09:= machine.state.pickPlaceMCInterface, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= xMB_EmptyingPipeAfterFinish, 
	B15:= xMB_CancelOrder, 
	W=> wMB_StateValves);

(* ############################################################ *)
(* 40025 *)
Refr_025(
	B00:= xMB_FrontDoor1, 
	B01:= xMB_FrontDoor2, 
	B02:= xMB_FrontDoor3, 
	B03:= xMB_RearDoor1, 
	B04:= xMB_RearDoor2, 
	B05:= xMB_RearDoor3, 
	B06:= xMB_EstopSwitch1, 
	B07:= xMB_EstopSwitch2, 
	B08:= xMB_EstopSwitch3, 
	B09:= xMB_EstopSwitch4, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= xMB_OutPaxFeederNotEmpty, 
	B15:= xMB_TraversingCycleMax, 
	W=> wMB_StateDoorsEstop);

	
(* ############################################################ *)
(* 40045 *)
Refr_045(
	B00:= xMB_EmptyingTankAutoClean OR machine.tankEmptying.state.running, 
	B01:= xMB_ConnectionTankAutoClean OR machine.connectionCleaning.state.running, 
	B02:= xMB_PressureTankAutoClean OR machine.tankCleaning.state.running, 
	B03:= xMB_NozzlesAutoClean OR machine.nozzlesCleaning.state.running, 
	B04:= xMB_BlowingAutoClean OR machine.nozzlesBlowing.state.running, 
	B05:= xMB_AutoCleaning,
	B06:= xMB_SimpleTestCleaning,//xMB_RefillingTank, 
	B07:= xMB_SlowConveyorsAll, 
	B08:= xMB_In_DS_FillingActive, 
	B09:= xMB_In_DS_CipActive, 
	B10:= xMB_In_DS_LastCycle, 
	B11:= xMB_In_DS_DrainActive, 
	B12:= xMB_NozzlesState, 
	B13:= xMB_DrainAutoClean, 
	B14:= xMB_OilFlush, 
	B15:= FALSE, 
	W=> wMB_StateCleaning);
	
(* ############################################################ *)
Refr_046(
	B00:= xMB_InLoopRefillingTank, 
	B01:= xMB_InLoopTankCleaning, 
	B02:= xMB_InLoopDraining, 
	B03:= xMB_InLoopNozzlesCleaning, 
	B04:= FALSE, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_StateCleaningInLoop);
	
	
(* ######################################################################################### *)
(* ######################################################################################### *)	
(* ############################################################ *)
Refr_1233(
	B00:= FALSE, 
	B01:= FALSE, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= xMB_EZ_NozzleSealingCleanValve, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_StateSealingCleanValve);
	
	
(* ############################################################ *)
(* ############################################################ *)
(* 401230 *)
Refr_1235(
	B00:= xMB_ATEX_Ready, 
	B01:= xMB_ATEX_Fault, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_StateAtex);
	
	
(* ############################################################ *)
(* 40076 *)
	
(* ############################################################ *)
(* ######################################################################################### *)
	
(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)
