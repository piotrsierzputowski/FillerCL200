__METADATA__
{
  "v3Meta": {
    "objectGuid": "2ccb2fa4-878c-4bc2-8eda-09bdc075edbd",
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
PROGRAM MB_PARAM_MFill
(*
	Purpose     : Converts HMI Modbus filler parameter words into option bits, nozzle positions/speeds/ramps, push servo ramps and timing values.
	Called from : POU_Slow
*)
VAR
	g_REAL_TrnPackSpeed: REAL;

	g_REAL_TRN_SPEED_m_s: REAL;
	g_REAL_TIME_START_CHECK_SEP: REAL;
	g_TIME_START_SEP_NO_OUT_SENS: TIME;
	g_REAL_ExitLength: REAL;
	g_REAL_TrnPackSpeed_PackExit: REAL;
	g_REAL_TrnPackSpeed_PackExit_m_s: REAL;
	g_REAL_TIME_PackExitTimeCycleEND: REAL;


	rMaxTime_NozzlePos: REAL;
	rMaxCycleTime_Nozzle: REAL;
	g_R_DryRunCheckTimeON: REAL;
	g_R_DryRunCheckTimeOFF: REAL;
END_VAR
__IMPLEMENTATION__
(* ###################################################################### *)
xMBPar_FillerON				:= wMBPar_Filler.0;
xMBPar_NozzleMode					:= wMBPar_Filler.1;
xMBPar_TrayMode					:= wMBPar_Filler.2;
xMBPar_ExtStart_EN				:= wMBPar_Filler.3;
xMBPar_CycleMode					:= wMBPar_Filler.4;
xMBPar_Pump						:= wMBPar_Filler.6;
xMBPar_CloseNozzles					:= wMBPar_Filler.7;
xMBPar_PumpInit					:= wMBPar_Filler.8;

xMBParam_NozzleSynchro			:= wMBPar_Filler.10;
xMBPar_DosingON					:= wMBPar_Filler.11;
xMBPar_LeakErrON				:= wMBPar_Filler.14;	
xMBPar_LeakDetection			:= wMBPar_Filler.15;

(* ###################################################################### *)
xMB_Capper_ON						:= wMBPar_Options1.0;
xMB_ExtPump_ON					:= wMBPar_Options1.2;
xMB_CentringDevice					:= wMBPar_Options1.7;
xMB_PumpStartStop				:= wMBPar_Options1.9;
xMB_PumpType						:= wMBPar_Options1.11;
xMB_OverflowCloseCycle			:= wMBPar_Options1.12;

(* ###################################################################### *)
xMBPar_MainValveClose_StartStop_ON	:= wMBPar_Options2.3;
xMBPar_CollectorRight				:= wMBPar_Options2.4;
xMBPar_DV1_ExtPump_ON			:= wMBPar_Options2.6;
xMBPar_DV2_ExtPump_ON			:= wMBPar_Options2.7;
		
xMBPar_VacumCleaner_ON			:= wMBPar_Options2.8;
xMBPar_PackageBlow_ON			:= wMBPar_Options2.9;

(* ###################################################################### *)
xMBPar_Suction_ON				:= wMBPar_Options3.1;
xMBPar_CheckPackPAX				:= wMBPar_Options3.2;
xMBPar_PumpCzPozMinMaxON		:= wMBPar_Options3.3;
xMBPar_ExtDevice_Enable			:= wMBPar_Options3.4;
xMBPar_PREHEAT_1_ON		:= wMBPar_Options3.8;
xMBPar_SEALING_1_ON			:= wMBPar_Options3.9;
xMBPar_DryRun_Err				:= wMBPar_Options3.10;
xMBPar_DryRun_Separate		:= wMBPar_Options3.11;
xMBPar_OvrStopCapper				:= wMBPar_Options3.13;
xMBPar_CheckCentrClose			:= wMBPar_Options3.14;
xMBPar_DryRun_ON				:= wMBPar_Options3.15;

(* ###################################################################### *)
xMBPar_DosingDuringNozzleMove	:= wMBPar_Dosing.3;

xMBPar_DosingCorrectionTankLevel	:= wMBPar_Dosing.9;
xMBPar_DosingStopDuringRefill	:= wMBPar_Dosing.10;


(* ###################################################################### *)
xMB_CleanOnWork_ON				:= wMBPar_Verification.0;
xMB_OutCapVerification_ON		:= wMBPar_Verification.2;
xMB_PlatineVerification_ON		:= wMBPar_Verification.4;

(* ###################################################################### *)

xMBPar_PREHEAT_2_ON		:= wMBPar_Sealing2.0;
xMBPar_SEALING_2_ON			:= wMBPar_Sealing2.1;
	
(* ###################################################################### *)
xMBPar_LID_PLACE_1_ON			:= wMBPar_Caps.0;
xMBPar_LID_INSERT_1_ON			:= wMBPar_Caps.1;

(* ###################################################################### *)

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)
rNozzle_PosMin					:= WORD_TO_REAL (wMB_NozzleMinPos);
rNozzle_PosMid1				:= WORD_TO_REAL (wMB_NozzleMiddlePos1);
rNozzle_PosMid2				:= WORD_TO_REAL (wMB_NozzleMiddlePos2);
rNozzle_PosMax					:= WORD_TO_REAL (wMB_NozzleMaxPos);
rNozzle_PosStartDosing			:= WORD_TO_REAL (wMB_PosNozzleStartDosing);
rNozzle_DelayCentr				:= WORD_TO_REAL (wMB_Delay_NOZZLE_CENTR_mm);
rNozzle_SpeedDown				:= WORD_TO_REAL (wMB_NozzleSpeed_Down);
rNozzle_SpeedDosingMain1		:= WORD_TO_REAL (wMB_NozzleSpeedMainDose1);
rNozzle_SpeedDosingMain2		:= WORD_TO_REAL (wMB_NozzleSpeedMainDose2);
rNozzle_SpeedUp					:= WORD_TO_REAL (wMB_NozzleSpeed_Up);

(* ###################################################################### *)
rACC_Up_Nozzle					:= WORD_TO_REAL(wMB_Nozzle_Acc_Up);
rDCC_Up_Nozzle					:= WORD_TO_REAL(wMB_Nozzle_Dcc_Up);
rACC_Down_Nozzle				:= WORD_TO_REAL(wMB_Nozzle_Acc_Down);
rDCC_Down_Nozzle				:= WORD_TO_REAL(wMB_Nozzle_Dcc_Down);

(* ###################################################################### *)

(* ###################################################################### *)
rACC_P							:= WORD_TO_REAL(wMB_ServoPush_Acc) * 100;
rDCC_P							:= WORD_TO_REAL(wMB_ServoPush_Dcc) * 100;

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)

g_TIME_WaitForDosingStart	:= WORD_TO_TIME (wMB_DelayCycleStartSTM*10) + T#2S;

g_TIME_CentringStartDelay	 	:= WORD_TO_TIME (wMB_CentringStartDelay*10);

g_TIME_NoPackTime_SepOut_Filler 	:= WORD_TO_TIME (wMB_TimeNoPackageOutSep*10);
(* @@@ *)


rMaxTime_NozzlePos:= WORD_TO_REAL (wMB_MaxTimeNozzleInit) * 100;
g_TIME_MaxTime_NozzlePos:= REAL_TO_TIME (rMaxTime_NozzlePos);

rMaxCycleTime_Nozzle:= WORD_TO_REAL (wMB_MaxTimeNozzleCycle) * 100;
timMaxTimeNozzleCycle:= REAL_TO_TIME (rMaxCycleTime_Nozzle);

g_TIME_Start_SepIn:= WORD_TO_TIME (wMB_SepIn_Start*10);

(* ###################################################################### *)
(* ###################################################################### *)
g_REAL_TrnPackSpeed:= WORD_TO_REAL (wMB_TRN_Speed_SLOW );


(* ###################################################################### *)
(* ###################################################################### *)
(* Separator IN and OUT *)
(* Calculation of the separator extension time depending on conveyor speed *)
g_REAL_TRN_SPEED_m_s:= g_REAL_TrnPackSpeed/60.0;
IF (g_REAL_TRN_SPEED_m_s>0) THEN
	g_REAL_TIME_START_CHECK_SEP:=  (WORD_TO_REAL(wMB_StartCheckSep)) / g_REAL_TRN_SPEED_m_s;
ELSE
	g_REAL_TIME_START_CHECK_SEP:=  (WORD_TO_REAL(wMB_StartCheckSep)) / 1;
END_IF
g_TIME_START_SEP_NO_OUT_SENS:= REAL_TO_TIME (g_REAL_TIME_START_CHECK_SEP);

IF (g_TIME_START_SEP_NO_OUT_SENS > g_TIME_CheckSepOutTime) THEN
	g_TIME_StartCheckSep:= g_TIME_START_SEP_NO_OUT_SENS-g_TIME_CheckSepOutTime;
ELSE
	g_TIME_StartCheckSep:= T#0s;
END_IF

g_TIME_StopCheckSep:= WORD_TO_TIME (wMB_StopCheckSep*10);

(* ###################################################################### *)
(* ###################################################################### *)
(* Calculation of the package exit time *)
g_REAL_ExitLength:= 1700;
g_REAL_TrnPackSpeed_PackExit:= WORD_TO_REAL (wMB_TRN_Speed_SLOW );
g_REAL_TrnPackSpeed_PackExit_m_s:= g_REAL_TrnPackSpeed_PackExit/600.0;
IF (g_REAL_TrnPackSpeed_PackExit_m_s>0) THEN
	g_REAL_TIME_PackExitTimeCycleEND:=  (g_REAL_ExitLength)/ g_REAL_TrnPackSpeed_PackExit_m_s;
ELSE
	g_REAL_TIME_PackExitTimeCycleEND:=  (g_REAL_ExitLength) / 1;
END_IF

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)

(* ###################################################################### *)
g_TIME_DelayNozzleLift:= WORD_TO_TIME (wMB_DelayNozzleLift*10);
g_TIME_DelayNozzleLiftBeforeCycle:= WORD_TO_TIME (wMB_DelayNozzleLiftBeforeCycle*10);


(* ###################################################################### *)
g_R_DryRunCheckTimeON:= WORD_TO_REAL (wMB_DryRunCheckTimeON) * 100;
g_TIME_DryRunCheckTimeON:= REAL_TO_TIME (g_R_DryRunCheckTimeON);
	
g_R_DryRunCheckTimeOFF:= WORD_TO_REAL (wMB_DryRunCheckTimeOFF) * 100;
g_TIME_DryRunCheckTimeOFF:= REAL_TO_TIME (g_R_DryRunCheckTimeOFF);

g_TIME_LevelSensMinON:= WORD_TO_TIME (wMB_LevelSensMinON*10);
g_TIME_LevelSensMinOFF:= WORD_TO_TIME (wMB_LevelSensMinOFF*10);
g_TIME_LevelSensMaxON:= WORD_TO_TIME (wMB_LevelSensMaxON*10);
g_TIME_LevelSensMaxOFF:= WORD_TO_TIME (wMB_LevelSensMaxOFF*10);

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)


(* ######################################################################################################### *)
(* ########################################################## *)

