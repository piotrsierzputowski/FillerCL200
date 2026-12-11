__METADATA__
{
  "v3Meta": {
    "objectGuid": "3866fbd2-69fe-47f9-a1a7-a5f6072a429e",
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
PROGRAM MB_REFRESH_Tank
VAR
	R_TRIG_StartKeyPress: R_TRIG;
	g_DINT_CzasCyklu_StepN_Act: DINT;
	g_WORD_CzasCyklu_StepN_Act: WORD;
	g_DINT_CzasCyklu_StepALL_Act: DINT;
	g_WORD_CzasCyklu_StepALL_Act: WORD;
	CIP_Flush	: BOOL;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xTank_MBStr_Clr_Cnt			:= R403050.0;
xTank_MBStr_Clr_Cnt_BAD		:= R403050.1;
xTank_MBStr_START_Rcv		:= R403050.3;
xTank_MBStr_PLC_EN			:= R403050.4;
xTank_MBStr_PLC_DIS			:= R403050.5;
xTank_MBStr_Clr_MaxTimePump	:= R403050.7;

xTank_MBStr_Clr_VolumeALL	:= R403050.13;
xTank_MBStr_START			:= R403050.14;
xTank_MBStr_STOP			:= R403050.15;

(* ###################################################################################################################### *)
xMB_AirpressureFeedingBuffertank:= xOut_AirpressureFeedingBuffertank;
xMB_ProductFeedingBuffertank_O := machine.tankVolume.state.outProductFeeding;
xMB_DrainValveBuffertank_O := machine.tankEmpting.state.drain; 


(* ###################################################################################################################### *)
xTank_MB_PRACA:= xTank_Zn_PRACA;
(* ###################################################################################################################### *)
(* START / STOP *)
IF xTank_MBStr_START OR g_b_StartTankWithMFill THEN
	g_b_StartTankWithMFill:= FALSE;
	xTank_Zn_PRACA:= TRUE;
	xTank_MBStr_START:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	xZn_MaxTime_Pump_STOP:= FALSE;
	
	IF machine.config.factorySim THEN
		machine.vJ1_colectorDrainValve.fastStart ();
		machine.vJ2_colectorDrainValve.fastStart ();
	END_IF
	
	xTank_Zn_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
	
	R403050:= R403050 AND ( 2#1011_1111_1111_1111);
END_IF


IF xTank_MBStr_STOP OR xStopTank THEN
	xTank_Zn_PRACA:= FALSE;
	xStopTank:=FALSE;
	xTANK_Send_MFILL_TankMinLevel:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xTank_MBStr_STOP:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	xZn_MaxTime_Pump_STOP:= FALSE;
	xTank_Zn_MANUAL:= FALSE;
	
	machine.vJ1_colectorDrainValve.fastStop ();
	machine.vJ2_colectorDrainValve.fastStop ();
	
	xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
	
	R403050:= R403050 AND ( 2#0111_1111_1111_1111);
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Przekroczony czas pracy pompy membranowej *)
xMB_TankAirpressureFeedingWaterpump_MaxTimeS:= xZn_MaxTime_Pump_STOP;

IF xTank_MBStr_Clr_MaxTimePump THEN
	xTank_MBStr_Clr_MaxTimePump:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	R403050:= R403050 AND ( 2#1111_1111_0111_1111);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*
(*iOut_AdjValvePressureControlBuffertank:= WORD_TO_INT (wMB_AdjValvePressureControlBuffertank);*)
IF xAdjValvePressureControlBuffertank_SteringEN THEN
	IF xAdjValvePressureControlBuffertank_SteringViaHMI AND (NOT xAdjValvePressureControlBuffertank_SteringViaPLC) THEN
		iOut_AdjValvePressureControl:= iSetPintHMI_AdjValvePressureControlBuffertank;
	ELSIF (NOT xAdjValvePressureControlBuffertank_SteringViaHMI) AND xAdjValvePressureControlBuffertank_SteringViaPLC THEN
		iOut_AdjValvePressureControl:= iSetPintPLC_AdjValvePressureControlBuffertank;
	ELSE
		iOut_AdjValvePressureControl:= 0;
	END_IF
ELSE
	iOut_AdjValvePressureControl:= 0;
END_IF

IF (iOut_AdjValvePressureControl > 15000) THEN
	xMB_AdjValvePressureControlBuffertank:= TRUE;
ELSE
	xMB_AdjValvePressureControlBuffertank:= FALSE;
END_IF

iOut_AdjValvePressureControlBuffertankNO:=  32767 - iOut_AdjValvePressureControl;
// 32767
*)

(*iOut_AdjValvePressureControlBuffertank:= WORD_TO_INT (wMB_AdjValvePressureControlBuffertank);*)
IF xAdjValvePressureControlBuffertank_SteringEN THEN
	IF xAdjValvePressureControlBuffertank_SteringViaHMI AND (NOT xAdjValvePressureControlBuffertank_SteringViaPLC) THEN
		iOut_AdjValvePressureControlBuffertank:= iSetPintHMI_AdjValvePressureControlBuffertank;
	ELSIF (NOT xAdjValvePressureControlBuffertank_SteringViaHMI) AND xAdjValvePressureControlBuffertank_SteringViaPLC THEN
		iOut_AdjValvePressureControlBuffertank:= iSetPintPLC_AdjValvePressureControlBuffertank;
	ELSE
		iOut_AdjValvePressureControlBuffertank:= 0;
	END_IF
ELSE
	iOut_AdjValvePressureControlBuffertank:= 0;
END_IF

IF (iOut_AdjValvePressureControlBuffertank > 15000) THEN
	xMB_AdjValvePressureControlBuffertank:= TRUE;
ELSE
	xMB_AdjValvePressureControlBuffertank:= FALSE;
END_IF
iOut_AdjValvePressureControlBuffertankNO:= iOut_AdjValvePressureControlBuffertank;//32767 - iOut_AdjValvePressureControlBuffertank; //iSliderValve;//
										   
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*
IF xMBStr_START_Rcv THEN
	xMB_START:= FALSE;
	xMBStr_START_Rcv:= FALSE;
	(*R40050:= 0;*)
	R40050:= R40050 AND ( 2#1111_1111_1111_0111);
END_IF
*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*xMB_PWR:= g_b_InA_ESTOP_ACK;*)
(*
(* ###################################### *)
(* Ustawianie znacznika PRACA Enable *)
IF xMBStr_PLC_EN  THEN
	xMBStr_PLC_EN:= FALSE;
	xTank_Zn_PRACA_EN:= TRUE;
	(*R40050:= 0;*)
	R40050:= R40050 AND ( 2#1111_1111_1110_1111);
END_IF;

(* ###################################### *)
(* Kasowanie znacznika PRACA Enable *)
IF xMBStr_PLC_DIS  THEN
	xMBStr_PLC_DIS:= FALSE;
	xTank_Zn_PRACA_EN:= FALSE;
	(*R40050:= 0;*)
	R40050:= R40050 AND ( 2#1111_1111_1101_1111);
END_IF;

(* ###################################### *)

*)
(* ###################################################################################################################### *)
(* Kasowanie okna potwierdzania next step  *)
xMBStop_ConfirmStepWindow:= R403058.15;

IF xMBStop_ConfirmStepWindow THEN
	xMB_ConfirmStepWindow:= FALSE;
	xMBStop_ConfirmStepWindow:= FALSE;
	R403058:= R403058 AND ( 2#0111_1111_1111_1111);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

FL_Pressure	:= wMB_PressureMeasureBuffertank;//%MW3024;
FL_Volume	:= wMB_VolumeMeasureBuffertank;//%MW3025;
FL_Valves1	:= R403042;//%MW3041;
FL_Nozzles1	:= R46009;//%MW6008;
FL_Nozzles2	:= R46010;//%MW6009;
FL_Valves2	:= R403033;//%MW3032;
FL_cleaningstep		:= machine.state.autocleaning_step;
FL_connectionCleaning_step	:= DINT_TO_WORD(machine.connectionCleaning.state.distep);
FL_tank_cleaning_step	:= DINT_TO_WORD(machine.tankCleaning.state.distep);
FL_nozzles_cleaning_step	:= DINT_TO_WORD(machine.nozzlesCleaning.state.distep);
FL_blowing_step	:= DINT_TO_WORD(machine.nozzlesBlowing.state.distep);

IF FillerProcessCom.Command.RequestToCIP THEN
	CIP_Flush := TRUE;
END_IF
IF FillerProcessCom.Command.RequestToFlush THEN
	CIP_Flush := FALSE;
END_IF

IF CIP_Flush THEN
	FL_CIP_remaining_time	:= DINT_TO_WORD(FillerProcessCom.Command.TimeRemainingInCIP);
	FL_CIP_total_stage_time := DINT_TO_WORD(FillerProcessCom.Command.TotalCIPStageTime);
	FL_CIP_actual_stage	:= DINT_TO_WORD(FillerProcessCom.Command.CurrentCIPStage);
	FL_CIP_actual_state	:= DINT_TO_WORD(FillerProcessCom.Command.CIPProcessState);
ELSE
	FL_CIP_remaining_time	:= DINT_TO_WORD(FillerProcessCom.Command.TimeRemainingFlushing);
	FL_CIP_total_stage_time := DINT_TO_WORD(FillerProcessCom.Command.TotalFlushStageTime);
	FL_CIP_actual_stage	:= DINT_TO_WORD(FillerProcessCom.Command.CurrentFlushStage);
	FL_CIP_actual_state	:= DINT_TO_WORD(FillerProcessCom.Command.FlushingProcessState);
END_IF

FL_CIP_signals.0:=FillerProcessCom.Command.RequestToCIP;
FL_CIP_signals.1:=FillerProcessCom.Command.RequestToFlush;
FL_CIP_signals.2:=FillerProcessCom.Command.CIPInProgress;
FL_CIP_signals.3:=FillerProcessCom.Command.FlushInProgress;
FL_CIP_signals.4:=FillerProcessCom.Command.OilFlushReadyToStart;
FL_CIP_signals.5:=FillerProcessCom.Status.OilFlushInProgress;

IF machine.oilFlushing.state.HoldTimer > 0.5 THEN
	FL_OilFlush_HoldTimer:=REAL_TO_WORD(machine.oilFlushing.state.HoldTimer-0.5);
ELSE
	FL_OilFlush_HoldTimer:=REAL_TO_WORD(machine.oilFlushing.state.HoldTimer);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
wMB_Act_NrCycleStep:= wMB_Act_CycleStep;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*g_TIME_CzasCyklu_StepN_Act:= CALC_TIME_TO_END.g_TIME_CzasCyklu_Act;*)
g_DINT_CzasCyklu_StepN_Act:= TIME_TO_DINT (g_TIME_CzasCyklu_StepN_Act);
g_WORD_CzasCyklu_StepN_Act:= DINT_TO_WORD (g_DINT_CzasCyklu_StepN_Act/1000);
wMB_TimeToEndActCycle:= g_WORD_CzasCyklu_StepN_Act;

g_DINT_CzasCyklu_StepALL_Act:= TIME_TO_DINT (g_TIME_CzasCyklu_StepAll_Act);
g_WORD_CzasCyklu_StepALL_Act:= DINT_TO_WORD (g_DINT_CzasCyklu_StepALL_Act/1000);
wMB_TimeToEndALLCycle:= g_WORD_CzasCyklu_StepALL_Act;



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


