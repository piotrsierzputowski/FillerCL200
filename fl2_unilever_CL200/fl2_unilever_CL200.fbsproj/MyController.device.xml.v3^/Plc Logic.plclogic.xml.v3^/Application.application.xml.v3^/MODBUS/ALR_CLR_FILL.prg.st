__METADATA__
{
  "v3Meta": {
    "objectGuid": "cea9ddbb-9d7b-4396-895e-44eec4cb6686",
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
PROGRAM ALR_CLR_FILL
(*
	Purpose     : Clears individual filler alarm flags and their bits when the HMI writes the corresponding alarm-clear request words.
	Called from : ALARMS
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr0_CLR <>0) THEN
	IF (wErr0_CLR.1) THEN		xMBErr_PLC:= FALSE;						wErr0_CLR:= wErr0_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr0_CLR.2) THEN		xMBErr_NozzleAxis:= FALSE;				wErr0_CLR:= wErr0_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr0_CLR.3) THEN		xMBErr_NozzlePositioning:= FALSE;		wErr0_CLR:= wErr0_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr0_CLR.4) THEN		xMBErr_PumpPositioning:= FALSE;			wErr0_CLR:= wErr0_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr0_CLR.5) THEN		xMBErr_ExternalPump:= FALSE;			wErr0_CLR:= wErr0_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr0_CLR.6) THEN		xMBErr_TampTime:= FALSE;				wErr0_CLR:= wErr0_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr0_CLR.7) THEN		xMBErr_LightCurtain:= FALSE;					wErr0_CLR:= wErr0_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr0_CLR.8) THEN		xMBErr_FillerDoor:= FALSE;				wErr0_CLR:= wErr0_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr0_CLR.9) THEN		xMBErr_TankFL1_AirPressure:= FALSE;		wErr0_CLR:= wErr0_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr0_CLR.10) THEN		xMBErr_AirPressure:= FALSE;				wErr0_CLR:= wErr0_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr0_CLR.11) THEN		xMBErr_TankFL2_AirPressure:= FALSE;		wErr0_CLR:= wErr0_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr0_CLR.12) THEN		xMBErr_EMRG_STOP:= FALSE;				wErr0_CLR:= wErr0_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr0_CLR.13) THEN		xMBErr_HMI_No_RDY:= FALSE;				wErr0_CLR:= wErr0_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr0_CLR.14) THEN												wErr0_CLR:= wErr0_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr0_CLR.15) THEN		xMBErr_Ext_Err:= FALSE;					wErr0_CLR:= wErr0_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF


(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr1_CLR <>0) THEN
	IF (wErr1_CLR.0) THEN		xMBErr_Fal_Trn:= FALSE;			wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr1_CLR.1) THEN		xMBErr_DripTray:= FALSE;		wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr1_CLR.2) THEN		xMBErr_TankOverfill:= FALSE;		wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr1_CLR.3) THEN		xMBErr_ModDoz_NOT_Rdy:= FALSE;	wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr1_CLR.4) THEN		xMBErr_ModDoz_Err:= FALSE;		wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr1_CLR.5) THEN		xMBErr_PozCentr:= FALSE;		wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr1_CLR.6) THEN		xMBErr_Centr:= FALSE;			wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr1_CLR.7) THEN		xMBErr_CollCentrNozzle:= FALSE;		wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr1_CLR.8) THEN		xMBErr_CollCentrNozzle_Pos:= FALSE;	wErr1_CLR:= wErr1_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr1_CLR.9) THEN		xMBErr_NoLiquid:= FALSE;		wErr1_CLR:= wErr1_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr1_CLR.10) THEN		xMBErr_DosingCycle:= FALSE;			wErr1_CLR:= wErr1_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr1_CLR.11) THEN		xMBErr_LiquidSpill:= FALSE;	wErr1_CLR:= wErr1_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr1_CLR.12) THEN		xMBErr_CentrLightCurtain:= FALSE;	wErr1_CLR:= wErr1_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr1_CLR.13) THEN		xMBErr_MainAirValveFault:= FALSE;		wErr1_CLR:= wErr1_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr1_CLR.14) THEN		xMBErr_TankFL1AirValveFault:= FALSE;	wErr1_CLR:= wErr1_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr1_CLR.15) THEN		xMBErr_TankFL2AirValveFault:= FALSE;	wErr1_CLR:= wErr1_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr2_CLR <>0) THEN
	IF (wErr2_CLR.0) THEN	xMBErr_SlideVacuumPumpFault:= FALSE;			wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr2_CLR.1) THEN	xMBErr_RotatorVacuumPumpFault:=FALSE;			wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr2_CLR.2) THEN	xMBErr_BreakValveAirPressureFL1:= FALSE;		wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr2_CLR.3) THEN	xMBErr_BreakValveAirPressureFL2:= FALSE;		wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr2_CLR.4) THEN	xMBErr_FestoCPXCommError:=FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr2_CLR.5) THEN	xMBErr_RotatorAxisError:= FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr2_CLR.6) THEN	xMBErr_RotatorTimeoutError:= FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr2_CLR.7) THEN	xMBErr_RotatorTorqueError:= FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr2_CLR.8) THEN	xMBErr_NoCommCPU:=FALSE;						wErr2_CLR:= wErr2_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr2_CLR.9) THEN	xMBErr_NoLiquid_AutoClean:= FALSE;			wErr2_CLR:= wErr2_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr2_CLR.10) THEN	xMBErr_PaxApproachSensor:= FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr2_CLR.11) THEN	xMBErr_pseFillerCentr_L:= FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr2_CLR.12) THEN	xMBErr_pseFillerCentr_M:= FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr2_CLR.13) THEN	xMBErr_pseFillerCentr_R:= FALSE;				wErr2_CLR:= wErr2_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr2_CLR.14) THEN	xMBErr_pseFillerCentr_MissingPwr:= FALSE;		wErr2_CLR:= wErr2_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr2_CLR.15) THEN	xMBErr_pseFillerCentr_PosDifference:= FALSE;	wErr2_CLR:= wErr2_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr3_CLR <>0) THEN
	IF (wErr3_CLR.0) THEN		xMBErr_PushMotorTimeout:= FALSE;		wErr3_CLR:= wErr3_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr3_CLR.1) THEN		xMBErr_PushMotorSafety:= FALSE;			wErr3_CLR:= wErr3_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr3_CLR.2) THEN		xMBErr_AxisPaxFeeder:= FALSE;			wErr3_CLR:= wErr3_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr3_CLR.3) THEN		xMBErr_PushMotorBadPos:= FALSE;			wErr1_CLR:= wErr1_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr3_CLR.4) THEN		xMMErr_OverloadPaxFeeder:= FALSE;		wErr3_CLR:= wErr3_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr3_CLR.5) THEN		xMBErr_OutSensPaxFeeder:= FALSE;		wErr3_CLR:= wErr3_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr3_CLR.6) THEN		xMBErr_OutfeedOverflow:= FALSE;			wErr3_CLR:= wErr3_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr3_CLR.7) THEN		xMBErr_ServoDV2:= FALSE;				wErr3_CLR:= wErr3_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr3_CLR.8) THEN		xMMErr_SensNotFoundPaxFeeder:= FALSE;	wErr3_CLR:= wErr3_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr3_CLR.9) THEN		xMBErr_CapperActive:= FALSE;			wErr3_CLR:= wErr3_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr3_CLR.10) THEN		xMBErr_CapperPush:= FALSE;				wErr3_CLR:= wErr3_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr3_CLR.11) THEN		xMBErr_ToMatchPaxes:= FALSE;			wErr3_CLR:= wErr3_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr3_CLR.12) THEN		xMBErr_BadPosPaxFeeder:= FALSE;			wErr3_CLR:= wErr3_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr3_CLR.13) THEN		xMBErr_Vacum:= FALSE;				wErr3_CLR:= wErr3_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr3_CLR.14) THEN		xMBErr_TimeoutPaxFeeder:= FALSE;		wErr3_CLR:= wErr3_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr3_CLR.15) THEN		xMBErr_PaxBreak:= FALSE;				wErr3_CLR:= wErr3_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
IF (wErr4_CLR <>0) THEN
	IF (wErr4_CLR.0) THEN		xMBErr_Nozzle01_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr4_CLR.1) THEN		xMBErr_Nozzle02_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr4_CLR.2) THEN		xMBErr_Nozzle03_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr4_CLR.3) THEN		xMBErr_Nozzle04_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr4_CLR.4) THEN		xMBErr_Nozzle05_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr4_CLR.5) THEN		xMBErr_Nozzle06_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr4_CLR.6) THEN		xMBErr_Nozzle07_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr4_CLR.7) THEN		xMBErr_Nozzle08_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr4_CLR.8) THEN		xMBErr_Nozzle09_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr4_CLR.9) THEN		xMBErr_Nozzle10_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr4_CLR.10) THEN		xMBErr_Nozzle11_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr4_CLR.11) THEN		xMBErr_Nozzle12_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr4_CLR.12) THEN		xMBErr_Nozzle13_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr4_CLR.13) THEN		xMBErr_Nozzle14_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr4_CLR.14) THEN		xMBErr_Nozzle15_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr4_CLR.15) THEN		xMBErr_Nozzle16_Burkert:= FALSE;		wErr4_CLR:= wErr4_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
IF (wErr5_CLR <>0) THEN
	IF (wErr5_CLR.0) THEN		xMBErr_Nozzle17_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr5_CLR.1) THEN		xMBErr_Nozzle18_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr5_CLR.2) THEN		xMBErr_Nozzle19_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr5_CLR.3) THEN		xMBErr_Nozzle20_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr5_CLR.4) THEN		xMBErr_Nozzle21_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr5_CLR.5) THEN		xMBErr_Nozzle22_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr5_CLR.6) THEN		xMBErr_Nozzle23_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr5_CLR.7) THEN		xMBErr_Nozzle24_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr5_CLR.8) THEN		xMBErr_Nozzle25_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr5_CLR.9) THEN		xMBErr_Nozzle26_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr5_CLR.10) THEN		xMBErr_Nozzle27_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr5_CLR.11) THEN		xMBErr_Nozzle28_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr5_CLR.12) THEN		xMBErr_Nozzle29_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr5_CLR.13) THEN		xMBErr_Nozzle30_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr5_CLR.14) THEN		xMBErr_Nozzle31_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr5_CLR.15) THEN		xMBErr_Nozzle32_Burkert:= FALSE;		wErr5_CLR:= wErr5_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr6_CLR <>0) THEN
	IF (wErr6_CLR.0) THEN		xMBErr_Nozzle01_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr6_CLR.1) THEN		xMBErr_Nozzle02_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr6_CLR.2) THEN		xMBErr_Nozzle03_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr6_CLR.3) THEN		xMBErr_Nozzle04_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr6_CLR.4) THEN		xMBErr_Nozzle05_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr6_CLR.5) THEN		xMBErr_Nozzle06_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr6_CLR.6) THEN		xMBErr_Nozzle07_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr6_CLR.7) THEN		xMBErr_Nozzle08_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr6_CLR.8) THEN		xMBErr_Nozzle09_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr6_CLR.9) THEN		xMBErr_Nozzle10_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr6_CLR.10) THEN		xMBErr_Nozzle11_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr6_CLR.11) THEN		xMBErr_Nozzle12_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr6_CLR.12) THEN		xMBErr_Nozzle13_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr6_CLR.13) THEN		xMBErr_Nozzle14_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr6_CLR.14) THEN		xMBErr_Nozzle15_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr6_CLR.15) THEN		xMBErr_Nozzle16_Extended:= FALSE;		wErr6_CLR:= wErr6_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr7_CLR <>0) THEN
	IF (wErr7_CLR.0) THEN		xMBErr_Nozzle17_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr7_CLR.1) THEN		xMBErr_Nozzle18_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr7_CLR.2) THEN		xMBErr_Nozzle19_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr7_CLR.3) THEN		xMBErr_Nozzle20_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr7_CLR.4) THEN		xMBErr_Nozzle21_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr7_CLR.5) THEN		xMBErr_Nozzle22_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr7_CLR.6) THEN		xMBErr_Nozzle23_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr7_CLR.7) THEN		xMBErr_Nozzle24_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr7_CLR.8) THEN		xMBErr_Nozzle25_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr7_CLR.9) THEN		xMBErr_Nozzle26_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr7_CLR.10) THEN		xMBErr_Nozzle27_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr7_CLR.11) THEN		xMBErr_Nozzle28_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr7_CLR.12) THEN		xMBErr_Nozzle29_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr7_CLR.13) THEN		xMBErr_Nozzle30_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr7_CLR.14) THEN		xMBErr_Nozzle31_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr7_CLR.15) THEN		xMBErr_Nozzle32_Extended:= FALSE;		wErr7_CLR:= wErr7_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF


(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr8_CLR <>0) THEN
	IF (wErr8_CLR.0) THEN		xMBErr_HNozzleDriveAxis:= FALSE;		wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr8_CLR.1) THEN		xMBErr_HNozzleDriveTimeOut:= FALSE;		wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr8_CLR.2) THEN		xMBErr_HNozzleDriveTorque:= FALSE;		wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr8_CLR.3) THEN		xMBErr_HNozzleDriveSafetySensor:= FALSE;wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr8_CLR.4) THEN		xMBErr_HNozzleDriveCollision:= FALSE;	wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr8_CLR.5) THEN		xMBErr_CommErrorFL1 		:= FALSE;	wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr8_CLR.6) THEN		xMBErr_CommErrorPDP			:= FALSE;	wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr8_CLR.7) THEN		xMBErr_CommErrorMC			:= FALSE;	wErr8_CLR:= wErr8_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr8_CLR.8) THEN		xMBErr_DosingTimeVenting:= FALSE;		wErr8_CLR:= wErr8_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr8_CLR.9) THEN		xMBErr_NoFlowDuringVenting:= FALSE;		wErr8_CLR:= wErr8_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr8_CLR.10) THEN		xMBErr_HNozzleDriveCollision:= FALSE;	wErr8_CLR:= wErr8_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr8_CLR.11) THEN		xMBErr_HNozzleDriveCollision:= FALSE;	wErr8_CLR:= wErr8_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr8_CLR.12) THEN		xMBErr_OtherFillerInWrongPos:= FALSE;	wErr8_CLR:= wErr8_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr8_CLR.13) THEN		xMBErr_BurkerInitFault:= FALSE;			wErr8_CLR:= wErr8_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr8_CLR.14) THEN		xMBErr_WorkModeSetFault:= FALSE;		wErr8_CLR:= wErr8_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr8_CLR.15) THEN		xMBErr_PSERotatorCamera:= FALSE;			wErr8_CLR:= wErr8_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF


(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErr9_CLR <>0) THEN
	IF (wErr9_CLR.0) THEN		xMBErr_CenterDeviceOpenSensor:= FALSE;		wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErr9_CLR.1) THEN		xMBErr_CenterDeviceCloseSensor:= FALSE;		wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErr9_CLR.2) THEN		xMBErr_LeakDetection:= FALSE;				wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErr9_CLR.3) THEN		xMBErr_FestoCPX:= FALSE;					wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErr9_CLR.4) THEN		xMBErr_FestoCPX_Burkert1:=FALSE;			wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErr9_CLR.5) THEN		xMBErr_FestoCPX_Burkert2:=FALSE;			wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErr9_CLR.6) THEN			wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErr9_CLR.7) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErr9_CLR.8) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErr9_CLR.9) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErr9_CLR.10) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErr9_CLR.11) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErr9_CLR.12) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErr9_CLR.13) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErr9_CLR.14) THEN													wErr9_CLR:= wErr9_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErr9_CLR.15) THEN		xMBErr_Tank_HHLevelSesnor:= FALSE;			wErr9_CLR:= wErr9_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

(* ######################################################################################################### *)
(* FIL-52: warnings wMBWarn0 *)
IF (wWarn0_CLR <>0) THEN
	IF (wWarn0_CLR.0) THEN		xMBErr_TampTime:= FALSE;				wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wWarn0_CLR.1) THEN		xMBErr_DosingCycle:= FALSE;				wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wWarn0_CLR.2) THEN		xMBErr_FestoCPX:= FALSE;				wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wWarn0_CLR.3) THEN		xMBErr_FestoCPX_Burkert1:= FALSE;		wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wWarn0_CLR.4) THEN		xMBErr_FestoCPX_Burkert2:= FALSE;		wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wWarn0_CLR.5) THEN		xTank_MBErr_TempOvr:= FALSE;			wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wWarn0_CLR.6) THEN		xMBErr_LeakSmall:= FALSE;				wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wWarn0_CLR.7) THEN		xMBErr_LowDensity:= FALSE;				wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wWarn0_CLR.8) THEN		xMBErr_FlowIOL_Comm:= FALSE;			wWarn0_CLR:= wWarn0_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	wWarn0_CLR:= 0;
END_IF



(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)


