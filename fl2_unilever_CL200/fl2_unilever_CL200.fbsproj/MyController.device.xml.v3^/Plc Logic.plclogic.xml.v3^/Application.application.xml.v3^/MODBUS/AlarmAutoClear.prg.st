__METADATA__
{
  "v3Meta": {
    "objectGuid": "40f2c707-b076-487f-84a4-00e8b419947e",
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
PROGRAM AlarmAutoClear
(*
	Purpose     : Resets all HMI alarm-clear words and filler alarm flags (machine, centring, tank, pax feeder, Burkert nozzle errors) in one call.
	Called from : AlarmsFiller_400004, DRV_RESET, DRV_STOP_ALL, FB_ACTUATOR, FB_Init_Sercos_PLC, MAN_AX_NOZZLES,
	              MAN_AX_PUSH_POS, MAN_TANK_CLEAN, MAN_WORK_MFILL, MB_SendAlarm, MOTIONS_INIT, MOTIONS_PWR, POU_Main,
	              POU_Tank_Main, SR_Main, WORK_CTRL_ESTOP, WORK_CTRL_LEVEL, WORK_TANK_AUTO, WORK_TANK_DRIVES,
	              WORK_TST_DOSING, work_ethIP_mc_in, work_ethIP_mc_out, worker_Filler_PackML_U2, worker_MES_Sim,
	              worker_Filler_PML_station_ctrl, worker_PackOS, worker_alrArray, worker_autoVenting, worker_ethip_params,
	              worker_festo_in, worker_festo_out, worker_filler, worker_flowmeter, worker_machine,
	              worker_modbusMaster, worker_nozzle_for_clean, worker_Filler_packTagStCtrl, worker_positioner_valves,
	              worker_production, worker_safety_hmi
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
(* ######################################################################################################### *)
wErr0_CLR:= 0;
wErr1_CLR:= 0;
wErr2_CLR:= 0;
wErr3_CLR:= 0;
wErr5_CLR:= 0;
wErr6_CLR:= 0;
wErr7_CLR:= 0;
wErr8_CLR:= 0;
wErr9_CLR:= 0;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBErr_PLC					:= FALSE;
xMBErr_NozzleAxis					:= FALSE;
xMBErr_NozzlePositioning				:= FALSE;
xMBErr_PumpPositioning				:= FALSE;
xMBErr_ExternalPump			:= FALSE;
xMBErr_TampTime			:= FALSE;
xMBErr_LightCurtain				:= FALSE;
xMBErr_FillerDoor			:= FALSE;
xMBErr_TankFL1_AirPressure				:= FALSE;
xMBErr_TankFL2_AirPressure				:= FALSE;
xMBErr_AirPressure				:= FALSE;
xMBErr_EMRG_STOP				:= FALSE;
xMBErr_HMI_No_RDY			:= FALSE;
xMBErr_Ext_Err				:= FALSE;

(* ######################################################################################### *)
xMBErr_Fal_Trn				:= FALSE;
xMBErr_DripTray				:= FALSE;
xMBErr_TankOverfill			:= FALSE;
xMBErr_ModDoz_NOT_Rdy		:= FALSE;
xMBErr_ModDoz_Err			:= FALSE;
xMBErr_PozCentr				:= FALSE;
xMBErr_Centr					:= FALSE;
xMBErr_CollCentrNozzle			:= FALSE;
xMBErr_CollCentrNozzle_Pos		:= FALSE;
xMBErr_NoLiquid			:= FALSE;
xMBErr_DosingCycle				:= FALSE;
xMBErr_LiquidSpill			:= FALSE;
xMBErr_CentrLightCurtain			:= FALSE;
xMBErr_MainAirValveFault			:= FALSE;
xMBErr_TankFL1AirValveFault			:= FALSE;
xMBErr_TankFL2AirValveFault			:= FALSE;

(* ######################################################################################### *)
(* ######################################################################################### *)
xMBErr_BreakValveAirPressureFL1	:= FALSE;
xMBErr_BreakValveAirPressureFL2	:= FALSE;
xMBErr_NoCommCPU				:= FALSE;
xMBErr_NoLiquid_AutoClean		:= FALSE;
xMBErr_pseFillerCentr_L				:= FALSE;
xMBErr_pseFillerCentr_M				:= FALSE;
xMBErr_pseFillerCentr_R				:= FALSE;
xMBErr_FestoCPXCommError		:= FALSE;
xMBErr_RotatorAxisError			:= FALSE;
xMBErr_RotatorTimeoutError		:= FALSE;
xMBErr_RotatorTorqueError		:= FALSE;
xMBErr_pseFillerCentr_MissingPwr:= FALSE;
xMBErr_pseFillerCentr_PosDifference:= FALSE;

(* ######################################################################################### *)
xMBErr_PushMotorTimeout	    	:= FALSE;
xMBErr_PushMotorSafety			:= FALSE;
xMBErr_AxisPaxFeeder			:= FALSE;
xMBErr_PushMotorBadPos			:= FALSE;
xMMErr_OverloadPaxFeeder		:= FALSE;
xMBErr_OutSensPaxFeeder			:= FALSE;
xMBErr_OutfeedOverflow			:= FALSE;
xMBErr_ServoDV2					:= FALSE;
xMMErr_SensNotFoundPaxFeeder	:= FALSE;
xMBErr_CapperActive				:= FALSE;
xMBErr_CapperPush				:= FALSE;
xMBErr_ToMatchPaxes				:= FALSE;
xMBErr_BadPosPaxFeeder			:= FALSE;
xMBErr_Vacum					:= FALSE;
xMBErr_TimeoutPaxFeeder			:= FALSE;
xMBErr_PaxBreak					:= FALSE;

(* ######################################################################################### *)

xMBErr_Nozzle01_Burkert		:= FALSE;
xMBErr_Nozzle02_Burkert		:= FALSE;
xMBErr_Nozzle03_Burkert		:= FALSE;
xMBErr_Nozzle04_Burkert		:= FALSE;
xMBErr_Nozzle05_Burkert		:= FALSE;
xMBErr_Nozzle06_Burkert		:= FALSE;
xMBErr_Nozzle07_Burkert		:= FALSE;
xMBErr_Nozzle08_Burkert		:= FALSE;
xMBErr_Nozzle09_Burkert		:= FALSE;
xMBErr_Nozzle10_Burkert		:= FALSE;
xMBErr_Nozzle11_Burkert		:= FALSE;
xMBErr_Nozzle12_Burkert		:= FALSE;
xMBErr_Nozzle13_Burkert		:= FALSE;
xMBErr_Nozzle14_Burkert		:= FALSE;
xMBErr_Nozzle15_Burkert		:= FALSE;
xMBErr_Nozzle16_Burkert		:= FALSE;
	
(* ######################################################################################### *)
	
xMBErr_Nozzle17_Burkert		:= FALSE;
xMBErr_Nozzle18_Burkert		:= FALSE;
xMBErr_Nozzle19_Burkert		:= FALSE;
xMBErr_Nozzle20_Burkert		:= FALSE;
xMBErr_Nozzle21_Burkert		:= FALSE;
xMBErr_Nozzle22_Burkert		:= FALSE;
xMBErr_Nozzle23_Burkert		:= FALSE;
xMBErr_Nozzle24_Burkert		:= FALSE;
xMBErr_Nozzle25_Burkert		:= FALSE;
xMBErr_Nozzle26_Burkert		:= FALSE;
xMBErr_Nozzle27_Burkert		:= FALSE;
xMBErr_Nozzle28_Burkert		:= FALSE;
xMBErr_Nozzle29_Burkert		:= FALSE;
xMBErr_Nozzle30_Burkert		:= FALSE;
xMBErr_Nozzle31_Burkert		:= FALSE;
xMBErr_Nozzle32_Burkert		:= FALSE;

(* ######################################################################################### *)

(* ######################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ######################################################################################### *)
(* ######################################################################################### *)
xMBErr_Nozzle01_Extended		:= FALSE;
xMBErr_Nozzle02_Extended		:= FALSE;
xMBErr_Nozzle03_Extended		:= FALSE;
xMBErr_Nozzle04_Extended		:= FALSE;
xMBErr_Nozzle05_Extended		:= FALSE;
xMBErr_Nozzle06_Extended		:= FALSE;
xMBErr_Nozzle07_Extended		:= FALSE;
xMBErr_Nozzle08_Extended		:= FALSE;
xMBErr_Nozzle09_Extended		:= FALSE;
xMBErr_Nozzle10_Extended		:= FALSE;
xMBErr_Nozzle11_Extended		:= FALSE;
xMBErr_Nozzle12_Extended		:= FALSE;
xMBErr_Nozzle13_Extended		:= FALSE;
xMBErr_Nozzle14_Extended		:= FALSE;
xMBErr_Nozzle15_Extended		:= FALSE;
xMBErr_Nozzle16_Extended		:= FALSE;

(* ######################################################################################### *)
xMBErr_Nozzle17_Extended		:= FALSE;
xMBErr_Nozzle18_Extended		:= FALSE;
xMBErr_Nozzle19_Extended		:= FALSE;
xMBErr_Nozzle20_Extended		:= FALSE;
xMBErr_Nozzle21_Extended		:= FALSE;
xMBErr_Nozzle22_Extended		:= FALSE;
xMBErr_Nozzle23_Extended		:= FALSE;
xMBErr_Nozzle24_Extended		:= FALSE;
xMBErr_Nozzle25_Extended		:= FALSE;
xMBErr_Nozzle26_Extended		:= FALSE;
xMBErr_Nozzle27_Extended		:= FALSE;
xMBErr_Nozzle28_Extended		:= FALSE;
xMBErr_Nozzle29_Extended		:= FALSE;
xMBErr_Nozzle30_Extended		:= FALSE;
xMBErr_Nozzle31_Extended		:= FALSE;
xMBErr_Nozzle32_Extended		:= FALSE;

(* ######################################################################################### *)
xMBErr_HNozzleDriveAxis			:= FALSE;
xMBErr_HNozzleDriveTimeOut		:= FALSE;
xMBErr_HNozzleDriveTorque		:= FALSE;
xMBErr_HNozzleDriveSafetySensor	:= FALSE;
xMBErr_HNozzleDriveCollision	:= FALSE;
xMBErr_CommErrorFL1 			:= FALSE;
xMBErr_CommErrorPDP				:= FALSE;
xMBErr_CommErrorMC				:= FALSE;
xMBErr_CommErrorCAP1			:= FALSE;
xMBErr_CommErrorCAP2			:= FALSE;
xMBErr_DosingTimeVenting		:= FALSE;
xMBErr_NoFlowDuringVenting		:= FALSE;
xMBErr_OtherFillerInWrongPos	:= FALSE;
xMBErr_BurkerInitFault			:= FALSE;
xMBErr_WorkModeSetFault			:= FALSE;
xMBErr_PSERotatorCamera			:= FALSE;

(* ######################################################################################### *)
xMBErr_CenterDeviceOpenSensor	:= FALSE;
xMBErr_CenterDeviceCloseSensor	:= FALSE;
xMBErr_LeakDetection			:= FALSE;
xMBErr_LeakSmall				:= FALSE;
xMBErr_LowDensity				:= FALSE;
xMBErr_FlowIOL_Comm				:= FALSE;
xMBErr_FestoCPX					:= FALSE;
xMBErr_FestoCPX_Burkert1		:= FALSE;
xMBErr_FestoCPX_Burkert2		:= FALSE;
(* ###################################################################################################################### *)
xMBErr_Tank_HHLevelSesnor		:= FALSE;

(* ######################################################################################################### *)

(* ######################################################################################################### *)
