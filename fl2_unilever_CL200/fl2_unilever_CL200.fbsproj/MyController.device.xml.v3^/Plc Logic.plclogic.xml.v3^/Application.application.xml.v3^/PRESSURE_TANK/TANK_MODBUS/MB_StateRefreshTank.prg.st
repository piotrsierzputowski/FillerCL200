__METADATA__
{
  "v3Meta": {
    "objectGuid": "49fb7a09-acd3-400a-82ca-cac341302b5f",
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
PROGRAM MB_StateRefreshTank
(*
	Purpose     : Packs buffer tank status, valve, pump and option bits into Modbus status words for the HMI.
	Called from : POU_Tank_Slow
*)
VAR
	Refr_001: BIT_AS_WORD;
	Refr_002: BIT_AS_WORD;
	Refr_008: BIT_AS_WORD;
	Refr_009: BIT_AS_WORD;
	Refr_010: BIT_AS_WORD;
	Refr_014: BIT_AS_WORD;
	Refr_029: BIT_AS_WORD;
	Refr_030: BIT_AS_WORD;
	Refr_031: BIT_AS_WORD;
	Refr_032: BIT_AS_WORD;
	Refr_033: BIT_AS_WORD;
	
	Refr_0342: BIT_AS_WORD;	
	
	Refr_5xx: BIT_AS_WORD;
END_VAR
__IMPLEMENTATION__
(* ############################################################ *)

(* 40001 *)
Refr_001(
	B00:= xTank_MB_RUN, 
	B01:= FALSE, 
	B02:= xTank_MB_START, 
	B03:= xTank_MB_AUTO_MAN, 
	B04:= xTank_MB_STOP, 
	B05:= xTank_MB_PWR, 
	B06:= xTank_MB_PWR_ESTOP_QUARD, 
	B07:= FALSE, 
	B08:= xTank_MB_LowLevel, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_TankState);

(* ############################################################ *)
(* 403002 *)
(* ############################################################ *)
(* 403008 *)
Refr_008(
	B00:= xTank_MB_MANUAL, 
	B01:= xMB_AirpressureFeedingWaterpump, 
	B02:= xMB_ESTOP_ACK_BMS, 
	B03:= xMB_Mixing_RealeaseFiller_BMS, 
	B04:= xMB_MixingBMSHighHighlevelFiller, 
	B05:= xMB_AirpressureFeedingBuffertank, 
	B06:= xMB_ReleaseHypoPump, 
	B07:= xMB_ReleaseFillonlyPump, 
	B08:= xMB_PumpSlow, 
	B09:= xMB_PumpFast, 
	B10:= xMB_BurkertConfigurating, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_TankStateManual);
	
(* ############################################################ *)
(* 403009 *)
Refr_009(
	B00:= xMB_TankVolumeMin_EndCycleMode, 
	B01:= xMB_TankVolumeMin_LevelMin, 
	B02:= xMB_TankPressure_OFF, 
	B03:= xMB_FF_DrainValveBuffertank, 
	B04:= xMB_FF_ProductFeedingBuffertank, 
	B05:= xMB_FF_AirpressureFeedingBuffertank, 
	B06:= FALSE, 
	B07:= xMB_TankAirpressureFeedingWaterpump_MaxTime, 
	B08:= xMB_TankAirpressureFeedingWaterpump_MaxTimeS, 
	B09:= xMB_ManDrainValveBuffertank, 
	B10:= xMB_SimEndBatch, 
	B11:= xMB_CollectorDrainValve, 
	B12:= FALSE, 
	B13:= xMB_SafetyValve, 
	B14:= FALSE, 
	B15:= xMB_ConfirmStepWindow, 
	W=> wMB_TankStateOptions);

(* ############################################################ *)
(* 403010 *)
Refr_010(
	B00:= xMB_ContainerEmpty, 
	B01:= FALSE, 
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
	B14:= xMB_AdjValvePressureControlBuffertank, 
	B15:= FALSE, 
	W=> wMB_TankStateContainer);

(* ############################################################ *)
(* 403014 *)
Refr_014(
	B00:= FALSE, 
	B01:= FALSE, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= FALSE, 
	B06:= FALSE, 
	B07:= xMB_DosingSpeedValve, 
	B08:= xMB_RefillPumpValve, 
	B09:= xMB_WashingPearValve, 
	B10:= xMB_PropCleaningValve, 
	B11:= xMB_SprayballH11, 
	B12:= xMB_SprayballH12, 
	B13:= xMB_SprayballH13, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_TankStateAuxValves);



(* ############################################################ *)
(* 403029 *)
Refr_029(
	B00:= xMB_HIGH_MAX_LEVEL, 
	B01:= FALSE, 
	B02:= FALSE, 
	B03:= FALSE, 
	B04:= FALSE, 
	B05:= xMB_LeakDetectionPump, 
	B06:= xMB_FeedbackHypoPump, 
	B07:= xMB_FeedbackFillonlyPump, 
	B08:= xMB_LeakDetectioMinorPump, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_TankStatePumps);

(* ############################################################ *)
(* 403030 *)
Refr_030(
	B00:= xMB_ProductFeedingBuffertank_O, 
	B01:= xMB_DrainValveBuffertank_O, 
	B02:= xMB_SafetyValveCleaning_O, 
	B03:= xMB_RinsewaterPressureControlBuffertank_O, 
	B04:= xMB_PressureReliefValvePump_O, 
	B05:= xMB_SanitationSprayball_O, 
	B06:= xMB_ProductPumpMinor_O, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_TankStateBufferValvesOpen);

(* ############################################################ *)
(* 403031 *)
Refr_031(
	B00:= xMB_ProductFeedingBuffertank_C, 
	B01:= xMB_DrainValveBuffertank_C, 
	B02:= xMB_SafetyValveCleaning_C, 
	B03:= xMB_RinsewaterPressureControlBuffertank_C, 
	B04:= xMB_PressureReliefValvePump_C, 
	B05:= xMB_SanitationSprayball_C, 
	B06:= xMB_ProductPumpMinor_C, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE,
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMB_TankStateBufferValvesClosed);

	
(* ############################################################ *)
(* 403032 *)
Refr_032(
	B00:= FALSE, 
	B01:= FALSE, 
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
	W=> wMB_TankStateReserved);

(* ############################################################ *)
(* 403033 *)
Refr_033(
	B00:= FALSE, 
	B01:= FALSE, 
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
	B12:= xMB_RinseValve_X,//xMB_CLEAN_AUTO_TANK_ONLY, 
	B13:= xMB_RinseValve_Y, 
	B14:= xMB_RinseValve_Z, 
	B15:= xMB_CIPValve_T, 
	W=> wMB_TankStateRinseValves);


(* ############################################################ *)
(* 403033 *)
Refr_0342(
	B00:= xMB_InletValve1_A, 
	B01:= xMB_ManifoldValve_N, 
	B02:= xMB_SprayballValve_I,
	B03:= xMB_ManifoldValve_O, 
	B04:= xMB_DrainInletValve_D, //xMB_MainTankInletValve_D, 
	B05:= xMB_OverpressureValve_F, 
	B06:= xMB_SprayballManifoldValve_H, 
	B07:= machine.vK_cleaningValve.state.out, 
	B08:= machine.io.out.AirpressureFeedingBuffertank, 
	B09:= xMB_CIPValve_T, 
	B10:= machine.io.out.NozzleSealingCleanValve, 
	B11:= xMB_CleaningManifoldValve_J1, 
	B12:= xMB_AddValveForCleaning_J2, 
	B13:= xMB_ManifoldValve_P, 
	B14:= xMB_ManifoldValve_R, 
	B15:= xMB_ManifoldValve_S, 
	W=> wMB_TankStateValves);	
	
(* ############################################################ *)	

(* ############################################################ *)
