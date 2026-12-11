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
	B00:= xMB_PRACA, 
	B01:= xMB_Z7_Active, 
	B02:= xMB_START, 
	B03:= xMB_DOOR1, 
	B04:= xMB_DOOR2, 
	B05:= xMB_PWR, 
	B06:= xMB_Tank_Empty, 
	B07:= xMB_Ovr_Nal, 
	B08:= xMB_Ovr_Zakr, 
	B09:= xMB_OpWait, 
	B10:= xMB_Kolejka, 
	B11:= xMB_Max_Czas_Pompy_Zewn, 
	B12:= xMB_STOP, 
	B13:= xMB_ExtStart_EN, 
	B14:= xMB_NozzleColision, 
	B15:= xMB_InitDrives, 
	W=> R40001);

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
	B11:= xMB_ESTOP_NotRealesed, 
	B12:= xMB_GUARD_Opened, 
	B13:= xMB_FormatChange, 
	B14:= xMB_TransparentMode, 
	B15:= xMB_START_HMI, 
	W=> R40002);
	
(* ############################################################ *)
(* 40008 *)
Refr_008(
	B00:= xMB_MANUAL, 
	B01:= xMB_Odp_Start, 
	B02:= xMB_Odp_Stop, 
	B03:= xMB_AutoVentingStart, 
	B04:= xMB_AutoVentingStop, 
	B05:= xMB_SepWeNal, 
	//B06:= machine.TankBuffer.state.tankRunPause OR machine.tankVolume.state.tankRunPause,    //xMB_Pompa_PAUZA, 
	//B07:= machine.TankBuffer.state.tankRunWork OR machine.tankVolume.state.tankRunWork,   //xMB_Pompa_PRACA, 
	B06:= machine.tankVolume.state.tankRunPause,    //xMB_Pompa_PAUZA, 
	B07:= machine.tankVolume.state.tankRunWork,   //xMB_Pompa_PRACA, 
	B08:= xMB_SepWyNal, 
	B09:= xMB_TRN, 
	B10:= xMB_Wyl_GD_EN, 
	B11:= xMB_Centr_GD_EN, 
	B12:= xMB_SepWyNal_2, 
	B13:= xMB_Ryn, 
	B14:= xMB_INIT_Start, 
	B15:= xMB_INIT_Stop, 
	W=> R40008);


	
(* ############################################################ *)
(* 40009 *)
Refr_009(
	B00:= xMB_Wyl_Home_Start, 
	B01:= xMB_Wyl_Home_Stop, 
	B02:= xMB_Wyl_Poz_Max, 
	B03:= xMB_Wyl_Poz_Posr2, 
	B04:= xMB_Wyl_Poz_Min, 
	B05:= xMB_Centr, 
	B06:= xMB_Azot, 
	B07:= xMB_Rozdz, 
	B08:= xMB_Zaw_Ssanie, 
	B09:= xMB_Zaw_Tloczenie, 
	B10:= xMB_MZ_Sil_Glowicy, 
	B11:= xMB_RESET_NAP, 
	B12:= xMB_CzSep_ON, 
	B13:= xMB_MainZawor1, 
	B14:= xMB_Wyl_Poz_Posr1, 
	B15:= xMB_MainZawor2, 
	W=> R40009);
	
(* ############################################################ *)
(* 40010 *)
Refr_010(
	B00:= xMB_SilPrzep_Home_Start, 
	B01:= xMB_SilPrzep_Home_Stop, 
	B02:= xMB_SilPrzep_Cykl, 
	B03:= xMB_Trn_Home_Start, 
	B04:= xMB_Trn_Home_Stop, 
	B05:= xMB_Trn_Cykl, 
	B06:= xMB_Trn_Fast, 
	B07:= xMB_Cleaning, 
	B08:= xMB_Mieszadlo, 
	B09:= xMB_CENTR_Home_Start, 
	B10:= xMB_CENTR_Home_Stop, 
	B11:= xMB_CENTR_Poz_Ocz, 
	B12:= xMB_CENTR_Poz_Chw, 
	B13:= xMB_DOOR_DIS, 
	B14:= xMB_Pompa_1_PAUZA, 
	B15:= xMB_Pompa_1_PRACA, 
	W=> R40010);

	
	
(* ############################################################ *)
(* 40014 *)
Refr_014(
	B00:= xMB_Odsysanie_EZ1, 
	B01:= xMB_Odsysanie_EZ2, 
	B02:= xMB_Odsysanie_EZ3, 
	B03:= xMB_ExtDeviceWork, 
	B04:= xMBSt_RotatorsSetingZero, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= xMB_BlokadaSuchoBieguState, 
	B12:= xMB_STAT_PRZERWA_PAX, 
	B13:= xMB_AutoFillerTest, 
	B14:= xMB_FillerTestCycleRunning, 
	B15:= FALSE, 
	W=> R40014);
	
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
	W=> R40015);
	
(* ############################################################ *)
(* 40016 *)
Refr_016(
	B00:= xMB_EZ_Wylewka1, 
	B01:= xMB_EZ_Wylewka2, 
	B02:= xMB_EZ_Wylewka3, 
	B03:= xMB_EZ_Wylewka4, 
	B04:= xMB_EZ_Wylewka5, 
	B05:= xMB_EZ_Wylewka6, 
	B06:= xMB_DV1_CyklTestowy, 
	B07:= xMB_DV2_CyklTestowy, 
	B08:= xMB_DV1_OdpowCykl, 
	B09:= xMB_DV2_OdpowCykl, 
	B10:= xMB_DV5_CyklTestowy, 
	B11:= xMB_DV6_CyklTestowy, 
	B12:= xMB_CleanOnWork, 
	B13:= xMB_Sanityzacja, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> R40016);

(* ############################################################ *)
(* 40017 *)
Refr_017(
	B00:= FALSE, 
	B01:= xMB_VacumCleaner, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= xMB_DV1_Odp_Start, 
	B06:= xMB_DV1_Odp_Stop, 
	B07:= xMB_DV1_Mycie, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= xMB_Homing_Run_DV1, 
	B11:= xMB_Homing_End_DV1, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= xMB_DV2_Odp_Start, 
	W=> R40017);
	
(* ############################################################ *)
(* 40018 *)
Refr_018(
	B00:= xMB_DV2_Odp_Stop, 
	B01:= xMB_DV2_Mycie, 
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
	W=> R40018);

	
(* ############################################################ *)
(* 40019 *)
Refr_019(
	B00:= xMB_EZ_SepPrzygrzewanie1, 
	B01:= xMB_EZ_SilPrzygrzewanie1, 
	B02:= xMB_EZ_CentrPrzygrzewanie1, 
	B03:= xMB_EZ_ProzniaPrzygrzewanie1, 
	B04:= xMB_EZ_SilPodPrzygrzewanie1, 
	B05:= FALSE, 
	B06:= xMB_EZ_SepZgrzewanie1, 
	B07:= xMB_EZ_SilZgrzewanie1, 
	B08:= xMB_Pompa_2_PAUZA, 
	B09:= xMB_Pompa_2_PRACA, 
	B10:= xMB_EZ_SepZasyp, 
	B11:= xMB_StartZasyp, 
	B12:= FALSE, 
	B13:= xMB_EndTank, 
	B14:= FALSE, 
	B15:= xMB_Err_Max_CzasZark_Z5, 
	W=> R40019);
	
	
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
	W=> R40022);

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
	W=> R40023);
	

(* ############################################################ *)
(* 40024 *)
Refr_024(
	B00:= xMB_EZ_Doz1, 
	B01:= xMB_EZ_Doz2, 
	B02:= xMB_EZ_Rozdz1, 
	B03:= xMB_EZ_Rozdz2, 
	B04:= xMB_EZ_ZaworIN_1, 
	B05:= xMB_EZ_ZaworIN_2, 
	B06:= xMB_EZ_WylewkiDoMycia, 
	B07:= xMB_EZ_PrzelewR, 
	B08:= machine.state.pickPlaceMCSimulation, 
	B09:= machine.state.pickPlaceMCInterface, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= xMB_EmptingPipeAfterFinish, 
	B15:= xMB_CancelOrder, 
	W=> R40024);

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
	B15:= xMB_TrawersingCycleMax, 
	W=> R40025);

	
(* ############################################################ *)
(* 40045 *)
Refr_045(
	B00:= xMB_EmptyingTankAutoClean OR machine.tankEmpting.state.running, 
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
	W=> R40045);
	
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
	W=> R40046);
	
	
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
	W=> R41233);
	
	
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
	W=> R41235);
	
	
(* ############################################################ *)
(* 40076 *)
(*
Refr_049(
	B00:= xMB_EZ_SepPrzygrzewanie2, 
	B01:= xMB_EZ_SilPrzygrzewanie2, 
	B02:= xMB_EZ_CentrPrzygrzewanie2, 
	B03:= xMB_EZ_ProzniaPrzygrzewanie2, 
	B04:= xMB_EZ_SilPodPrzygrzewanie2, 
	B05:= FALSE, 
	B06:= xMB_EZ_SepZgrzewanie2, 
	B07:= xMB_EZ_SilZgrzewanie2, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= xMB_EZ_Sep_NakWieczk1, 
	B11:= xMB_EZ_Sil_NakWieczk1, 
	B12:= xMB_EZ_Centr_NakWieczk1, 
	B13:= xMB_EZ_Proznia_NakWieczk1, 
	B14:= xMB_EZ_SilPod_NakWieczk1, 
	B15:= xMB_EZ_Sep_WbWieczk1, 
	W=> R40049);
*)	
	
(* ############################################################ *)
(*
(* 401230 *)
Refr_1230(
	B00:= FALSE, 
	B01:= FALSE, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= FALSE, 
	B06:= xMB_SEP_CTRL_CAP, 
	B07:= xMB_Reject, 
	B08:= xMB_RejectConveyor, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> R41230);
*)
(* ######################################################################################### *)
	
(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)
