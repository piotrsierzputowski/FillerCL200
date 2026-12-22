__METADATA__
{
  "v3Meta": {
    "objectGuid": "576fc6ac-0c4e-4016-b329-085bc6eb27ef",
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
PROGRAM MB_StateAlarm_MFill
(*
	Purpose     : Packs filler alarm flags into Modbus alarm words 41003-41012 for the HMI.
	Called from : POU_Slow
*)
VAR
	Refr_1003: BIT_AS_WORD;
	Refr_1004: BIT_AS_WORD;
	Refr_1005: BIT_AS_WORD;
	Refr_1006: BIT_AS_WORD;
	Refr_1007: BIT_AS_WORD;
	Refr_1008: BIT_AS_WORD;
	Refr_1009: BIT_AS_WORD;
	Refr_1010: BIT_AS_WORD;
	Refr_1011: BIT_AS_WORD;
	Refr_1012: BIT_AS_WORD;
END_VAR
__IMPLEMENTATION__
(* ######################################################################################### *)
(* ######################################################################################### *)
(* ##################################################### *)
(* 41003 *)
Refr_1003(
	B00:= xMBErr_FAULT, 
	B01:= xMBErr_PLC, 
	B02:= xMBErr_NozzleAxis, 
	B03:= xMBErr_NozzlePositioning, 
	B04:= xMBErr_PumpPositioning, 
	B05:= xMBErr_ExternalPump, 
	B06:= FALSE,	// FIL-52: xMBErr_TampTime -> warning wMBWarn0.0
	B07:= xMBErr_LightCurtain, 
	B08:= xMBErr_FillerDoor, 
	B09:= xMBErr_TankFL1_AirPressure, 
	B10:= xMBErr_AirPressure, 
	B11:= xMBErr_TankFL2_AirPressure, 
	B12:= xMBErr_EMRG_STOP, 
	B13:= xMBErr_HMI_No_RDY, 
	B14:= FALSE, 
	B15:= xMBErr_Ext_Err, 
	W=> wMBErr0);

(* ##################################################### *)
(* 41004 *)
(* 41004 *)
Refr_1004(
	B00:= xMBErr_Fal_Trn, 
	B01:= xMBErr_DripTray, 
	B02:= xMBErr_TankOverfill, 
	B03:= xMBErr_ModDoz_NOT_Rdy, 
	B04:= xMBErr_ModDoz_Err, 
	B05:= xMBErr_PozCentr, 
	B06:= xMBErr_Centr, 
	B07:= xMBErr_CollCentrNozzle, 
	B08:= xMBErr_CollCentrNozzle_Pos, 
	B09:= xMBErr_NoLiquid, 
	B10:= FALSE,	// FIL-52: xMBErr_DosingCycle -> warning wMBWarn0.1
	B11:= xMBErr_LiquidSpill, 
	B12:= xMBErr_CentrLightCurtain, 
	B13:= xMBErr_MainAirValveFault, 
	B14:= xMBErr_TankFL1AirValveFault, 
	B15:= xMBErr_TankFL2AirValveFault, 
	W=> wMBErr1);
	
(* ##################################################### *)
(* 41005 *)

(* ##################################################### *)
(* 41005 *)
Refr_1005(
	B00:= xMBErr_SlideVacuumPumpFault, 
	B01:= xMBErr_RotatorVacuumPumpFault, 
	B02:= xMBErr_BreakValveAirPressureFL1, 
	B03:= xMBErr_BreakValveAirPressureFL2, 
	B04:= xMBErr_FestoCPXCommError, 
	B05:= xMBErr_RotatorAxisError, 
	B06:= xMBErr_RotatorTimeoutError, 
	B07:= xMBErr_RotatorTorqueError, 
	B08:= xMBErr_NoCommCPU, 
	B09:= xMBErr_NoLiquid_AutoClean, 
	B10:= xMBErr_PaxApproachSensor, 
	B11:= xMBErr_pseFillerCentr_L, 
	B12:= xMBErr_pseFillerCentr_M, 
	B13:= xMBErr_pseFillerCentr_R, 
	B14:= xMBErr_pseFillerCentr_MissingPwr, 
	B15:= xMBErr_pseFillerCentr_PosDifference, 
	W=> wMBErr2);
	
(* ##################################################### *)
(* 41006 *)
Refr_1006(
	B00:= xMBErr_PushMotorTimeout, 
	B01:= xMBErr_PushMotorSafety, 
	B02:= xMBErr_AxisPaxFeeder, 
	B03:= xMBErr_PushMotorBadPos, 
	B04:= xMMErr_OverloadPaxFeeder, 
	B05:= xMBErr_OutSensPaxFeeder, 
	B06:= xMBErr_OutfeedOverflow, 
	B07:= xMBErr_ServoDV2, 
	B08:= xMMErr_SensNotFoundPaxFeeder, 
	B09:= xMBErr_CapperActive, 
	B10:= xMBErr_CapperPush, 
	B11:= xMBErr_ToMatchPaxes, 
	B12:= xMBErr_BadPosPaxFeeder, 
	B13:= xMBErr_Vacum, 
	B14:= xMBErr_TimeoutPaxFeeder, 
	B15:= xMBErr_PaxBreak, 
	W=> wMBErr3);
	
(* ##################################################### *)
(* 41007 *)
Refr_1007(
	B00:= xMBErr_Nozzle01_Burkert, 
	B01:= xMBErr_Nozzle02_Burkert, 
	B02:= xMBErr_Nozzle03_Burkert, 
	B03:= xMBErr_Nozzle04_Burkert, 
	B04:= xMBErr_Nozzle05_Burkert, 
	B05:= xMBErr_Nozzle06_Burkert, 
	B06:= xMBErr_Nozzle07_Burkert, 
	B07:= xMBErr_Nozzle08_Burkert, 
	B08:= xMBErr_Nozzle09_Burkert, 
	B09:= xMBErr_Nozzle10_Burkert, 
	B10:= xMBErr_Nozzle11_Burkert, 
	B11:= xMBErr_Nozzle12_Burkert, 
	B12:= xMBErr_Nozzle13_Burkert, 
	B13:= xMBErr_Nozzle14_Burkert, 
	B14:= xMBErr_Nozzle15_Burkert, 
	B15:= xMBErr_Nozzle16_Burkert, 
	W=> wMBErr4);
	
(* ##################################################### *)
(* 41008 *)
Refr_1008(
	B00:= xMBErr_Nozzle17_Burkert, 
	B01:= xMBErr_Nozzle18_Burkert, 
	B02:= xMBErr_Nozzle19_Burkert, 
	B03:= xMBErr_Nozzle20_Burkert, 
	B04:= xMBErr_Nozzle21_Burkert, 
	B05:= xMBErr_Nozzle22_Burkert, 
	B06:= xMBErr_Nozzle23_Burkert, 
	B07:= xMBErr_Nozzle24_Burkert, 
	B08:= xMBErr_Nozzle25_Burkert, 
	B09:= xMBErr_Nozzle26_Burkert, 
	B10:= xMBErr_Nozzle27_Burkert, 
	B11:= xMBErr_Nozzle28_Burkert, 
	B12:= xMBErr_Nozzle29_Burkert, 
	B13:= xMBErr_Nozzle30_Burkert, 
	B14:= xMBErr_Nozzle31_Burkert, 
	B15:= xMBErr_Nozzle32_Burkert, 
	W=> wMBErr5);
	
	
(* ##################################################### *)
Refr_1009(
	B00:= xMBErr_Nozzle01_Extended, 
	B01:= xMBErr_Nozzle02_Extended, 
	B02:= xMBErr_Nozzle03_Extended, 
	B03:= xMBErr_Nozzle04_Extended, 
	B04:= xMBErr_Nozzle05_Extended, 
	B05:= xMBErr_Nozzle06_Extended, 
	B06:= xMBErr_Nozzle07_Extended, 
	B07:= xMBErr_Nozzle08_Extended, 
	B08:= xMBErr_Nozzle09_Extended, 
	B09:= xMBErr_Nozzle10_Extended, 
	B10:= xMBErr_Nozzle11_Extended, 
	B11:= xMBErr_Nozzle12_Extended, 
	B12:= xMBErr_Nozzle13_Extended, 
	B13:= xMBErr_Nozzle14_Extended, 
	B14:= xMBErr_Nozzle15_Extended, 
	B15:= xMBErr_Nozzle16_Extended, 
	W=> wMBErr6);

(* ##################################################### *)
(* 41010 *)
Refr_1010(
	B00:= xMBErr_Nozzle17_Extended, 
	B01:= xMBErr_Nozzle18_Extended, 
	B02:= xMBErr_Nozzle19_Extended, 
	B03:= xMBErr_Nozzle20_Extended, 
	B04:= xMBErr_Nozzle21_Extended, 
	B05:= xMBErr_Nozzle22_Extended, 
	B06:= xMBErr_Nozzle23_Extended, 
	B07:= xMBErr_Nozzle24_Extended, 
	B08:= xMBErr_Nozzle25_Extended, 
	B09:= xMBErr_Nozzle26_Extended, 
	B10:= xMBErr_Nozzle27_Extended, 
	B11:= xMBErr_Nozzle28_Extended, 
	B12:= xMBErr_Nozzle29_Extended, 
	B13:= xMBErr_Nozzle30_Extended, 
	B14:= xMBErr_Nozzle31_Extended, 
	B15:= xMBErr_Nozzle32_Extended, 
	W=> wMBErr7);
	
(* ##################################################### *)
(* 41011 *)
Refr_1011(
	B00:= xMBErr_HNozzleDriveAxis, 
	B01:= xMBErr_HNozzleDriveTimeOut, 
	B02:= xMBErr_HNozzleDriveTorque, 
	B03:= xMBErr_HNozzleDriveSafetySensor, 
	B04:= xMBErr_HNozzleDriveCollision, 
	B05:= xMBErr_CommErrorFL1, 
	B06:= xMBErr_CommErrorPDP, 
	B07:= xMBErr_CommErrorMC, 
	B08:= xMBErr_DosingTimeVenting, 
	B09:= xMBErr_NoFlowDuringVenting, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= xMBErr_OtherFillerInWrongPos, 
	B13:= xMBErr_BurkerInitFault, 
	B14:= xMBErr_WorkModeSetFault, 
	B15:= xMBErr_PSERotatorCamera, 
	W=> wMBErr8);
		
(* ##################################################### *)
(* 41012 *)
Refr_1012(
	B00:= xMBErr_CenterDeviceOpenSensor, 
	B01:= xMBErr_CenterDeviceCloseSensor, 
	B02:= xMBErr_LeakDetection, 
	B03:= FALSE,	// FIL-52: xMBErr_FestoCPX -> warning wMBWarn0.2
	B04:= FALSE,	// FIL-52: xMBErr_FestoCPX_Burkert1 -> warning wMBWarn0.3
	B05:= FALSE,	// FIL-52: xMBErr_FestoCPX_Burkert2 -> warning wMBWarn0.4
	B06:= FALSE, 
	B07:= FALSE, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= xMBErr_Tank_HHLevelSesnor, 
	W=> wMBErr9);

(* ##################################################### *)
(* 41013 - FIL-52: warnings, they do not set xMBErr_FAULT / globalAlarm *)
wMBWarn0.0:= xMBErr_TampTime;				// Maximal dosing time exceeded (nozzle)
wMBWarn0.1:= xMBErr_DosingCycle;			// Nozzles cycle time exceeded
wMBWarn0.2:= xMBErr_FestoCPX;				// Festo CPX 380A1 sensors-valves error
wMBWarn0.3:= xMBErr_FestoCPX_Burkert1;		// Festo CPX 392A1 Burkert 1-16 error
wMBWarn0.4:= xMBErr_FestoCPX_Burkert2;		// Festo CPX 392A2 Burkert 17-32 error
wMBWarn0.5:= xTank_MBErr_TempOvr;			// Tank temperature too high
wMBWarn0.6:= xMBErr_LeakSmall;				// FIL-68: small leak of a closed nozzle (number in wMB_LeakNozzleNR)
wMBWarn0.7:= xMBErr_LowDensity;				// FIL-69: possible air in the product (number in wMB_LowDensityNozzleNR)
wMBWarn0.8:= xMBErr_FlowIOL_Comm;			// FIL-69: no IO-Link data from a flowmeter

		
(* ######################################################################################### *)
(* ######################################################################################### *)

(* ######################################################################################### *)
(* ######################################################################################### *)
