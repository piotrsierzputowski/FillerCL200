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
(*
	Purpose     : Handles buffer tank HMI commands (start/stop, counters, pump max time), pressure control valve setpoint source and tank status words to HMI/FL.
	Called from : POU_Tank_Slow
*)
VAR
	R_TRIG_StartKeyPress: R_TRIG;
	g_DINT_CycleTime_StepN_Act: DINT;
	g_WORD_CycleTime_StepN_Act: WORD;
	g_DINT_CycleTime_StepALL_Act: DINT;
	g_WORD_CycleTime_StepALL_Act: WORD;
	CIP_Flush	: BOOL;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xTank_MBStr_Clr_Cnt			:= wMBStr_TankClearAck.0;
xTank_MBStr_Clr_Cnt_BAD		:= wMBStr_TankClearAck.1;
xTank_MBStr_START_Rcv		:= wMBStr_TankClearAck.3;
xTank_MBStr_PLC_EN			:= wMBStr_TankClearAck.4;
xTank_MBStr_PLC_DIS			:= wMBStr_TankClearAck.5;
xTank_MBStr_Clr_MaxTimePump	:= wMBStr_TankClearAck.7;

xTank_MBStr_Clr_VolumeALL	:= wMBStr_TankClearAck.13;
xTank_MBStr_START			:= wMBStr_TankClearAck.14;
xTank_MBStr_STOP			:= wMBStr_TankClearAck.15;

(* ###################################################################################################################### *)
xMB_AirpressureFeedingBuffertank:= machine.io.out.AirpressureFeedingBuffertank;
xMB_ProductFeedingBuffertank_O := machine.tankVolume.state.outProductFeeding;
xMB_DrainValveBuffertank_O := machine.tankEmptying.state.drain; 


(* ###################################################################################################################### *)
xTank_MB_RUN:= xTank_Flag_RUN;
(* ###################################################################################################################### *)
(* START / STOP *)
IF xTank_MBStr_START OR g_b_StartTankWithMFill THEN
	g_b_StartTankWithMFill:= FALSE;
	xTank_Flag_RUN:= TRUE;
	xTank_MBStr_START:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	xFlag_MaxTime_Pump_STOP:= FALSE;
	
	IF machine.config.factorySim THEN
		machine.vJ1_collectorDrainValve.fastStart ();
		machine.vJ2_collectorDrainValve.fastStart ();
	END_IF
	
	xTank_Flag_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	
	wMBStr_TankClearAck.14 := FALSE;
END_IF


IF xTank_MBStr_STOP OR xStopTank THEN
	xTank_Flag_RUN:= FALSE;
	xStopTank:=FALSE;
	xTANK_Send_MFILL_TankMinLevel:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xTank_MBStr_STOP:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	xFlag_MaxTime_Pump_STOP:= FALSE;
	xTank_Flag_MANUAL:= FALSE;
	
	machine.vJ1_collectorDrainValve.fastStop ();
	machine.vJ2_collectorDrainValve.fastStop ();
	
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	
	wMBStr_TankClearAck.15 := FALSE;
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Diaphragm pump running time exceeded *)
xMB_TankAirpressureFeedingWaterpump_MaxTimeS:= xFlag_MaxTime_Pump_STOP;

IF xTank_MBStr_Clr_MaxTimePump THEN
	xTank_MBStr_Clr_MaxTimePump:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	wMBStr_TankClearAck.7 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

IF xAdjValvePressureControlBuffertank_ControlEN THEN
	IF xAdjValvePressureControlBuffertank_ControlViaHMI AND (NOT xAdjValvePressureControlBuffertank_ControlViaPLC) THEN
		machine.io.out.AdjValvePressureControlBuffertank:= iSetPintHMI_AdjValvePressureControlBuffertank;
	ELSIF (NOT xAdjValvePressureControlBuffertank_ControlViaHMI) AND xAdjValvePressureControlBuffertank_ControlViaPLC THEN
		machine.io.out.AdjValvePressureControlBuffertank:= iSetPintPLC_AdjValvePressureControlBuffertank;
	ELSE
		machine.io.out.AdjValvePressureControlBuffertank:= 0;
	END_IF
ELSE
	machine.io.out.AdjValvePressureControlBuffertank:= 0;
END_IF

IF (machine.io.out.AdjValvePressureControlBuffertank > 15000) THEN
	xMB_AdjValvePressureControlBuffertank:= TRUE;
ELSE
	xMB_AdjValvePressureControlBuffertank:= FALSE;
END_IF
machine.io.out.AdjValvePressureControlBuffertankNO:= machine.io.out.AdjValvePressureControlBuffertank;//32767 - machine.io.out.AdjValvePressureControlBuffertank; //iSliderValve;//
										   
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Clear window 'confirm next step'  *)
xMBStop_ConfirmStepWindow:= wMBStop_TankOptions.15;

IF xMBStop_ConfirmStepWindow THEN
	xMB_ConfirmStepWindow:= FALSE;
	xMBStop_ConfirmStepWindow:= FALSE;
	wMBStop_TankOptions.15 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

FL_Pressure	:= wMB_PressureMeasureBuffertank;
FL_Volume	:= wMB_VolumeMeasureBuffertank;
FL_Valves1	:= wMB_TankStateValves;
FL_Nozzles1	:= wMBDos_NozzleOut01_16;
FL_Nozzles2	:= wMBDos_NozzleOut17_32;
FL_Valves2	:= wMB_TankStateRinseValves;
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
g_DINT_CycleTime_StepN_Act:= TIME_TO_DINT (g_TIME_CycleTime_StepN_Act);
g_WORD_CycleTime_StepN_Act:= DINT_TO_WORD (g_DINT_CycleTime_StepN_Act/1000);
wMB_TimeToEndActCycle:= g_WORD_CycleTime_StepN_Act;

g_DINT_CycleTime_StepALL_Act:= TIME_TO_DINT (g_TIME_CycleTime_StepAll_Act);
g_WORD_CycleTime_StepALL_Act:= DINT_TO_WORD (g_DINT_CycleTime_StepALL_Act/1000);
wMB_TimeToEndALLCycle:= g_WORD_CycleTime_StepALL_Act;



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


