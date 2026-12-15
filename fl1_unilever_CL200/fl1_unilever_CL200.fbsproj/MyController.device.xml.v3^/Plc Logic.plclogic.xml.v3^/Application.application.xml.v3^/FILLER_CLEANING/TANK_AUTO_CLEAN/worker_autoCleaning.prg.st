__METADATA__
{
  "v3Meta": {
    "objectGuid": "88a7a9e0-f078-41cf-aa08-c12d968af18a",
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
PROGRAM worker_autoCleaning
(*
	Purpose     : Runs the automatic CIP cleaning sequence of buffer tank and nozzles on HMI command, with CIP handshake signals.
	Called from : POU_Tank_Main
*)
VAR
	distep_AutoCleaning			: E_AutoCleaningStep:= E_AutoCleaningStep.IDLE;	
	TON_NozzleOpenDelay			: TON;
	TON_NozzleCloseDelay		: TON;
	TON_EndBlowingTime			: TON;
	TON_WaitForEndDrain: TON;
	TON_PumpBlowTime			: TON;
	xTestFeed: BOOL;
	inx				: INT;
	
	idxPumpBlowCycle : INT:=0;
	
	TON_WaitForPressureOff   : TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
machine.state.clearing:= xMB_EmptyingTankAutoClean OR xMB_PressureTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoCleaning; 
machine.state.autocleaning_step:=DINT_TO_INT(distep_AutoCleaning);
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AutoCleaning				:= wMBRun_Cleaning.5;
xMBStop_AutoCleaning			:= wMBStop_Cleaning.5;

IF xMBRun_AutoCleaning THEN
	xMB_NozzlesAutoVenting:= FALSE;
	xMB_AutoCleaning:= TRUE;
	xMBRun_AutoCleaning:= FALSE;
	wMBRun_Cleaning.5 := FALSE;
END_IF

IF xMBStop_AutoCleaning THEN
	xMB_NozzlesAutoVenting:= FALSE;
	xMB_AutoCleaning:= FALSE;
	xMBStop_AutoCleaning:= FALSE;
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
	wMBStop_Cleaning.5 := FALSE;
END_IF

IF distep_AutoCleaning = E_AutoCleaningStep.DRAIN_OPEN_ALL THEN
	xMB_DrainAutoClean:= TRUE;
ELSE
	xMB_DrainAutoClean:=FALSE;
END_IF

xMB_NozzlesState:=FALSE;
FOR inx:=1 TO 32 DO
	IF fillerMachine.nozzles[inx].opened THEN
		xMB_NozzlesState:=TRUE;
	END_IF
END_FOR
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

IF xMB_AutoCleaning AND 
	(distep_AutoCleaning > E_AutoCleaningStep.CHECK_CLEANING_POS) AND
	(distep_AutoCleaning < E_AutoCleaningStep.FINISH_RESET) AND
	(NOT machine.state.nozzleOnCleaningPos) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;		
END_IF



IF machine.tankPressure.state.xStart AND NOT machine.tankPressure.state.xPressureValueOk AND
	(xMB_AutoCleaning OR xMB_AutoVentingStart OR xMBRun_EmptyingTankAutoClean) THEN
	xMB_PressureNotOk := TRUE;
ELSE
	xMB_PressureNotOk := FALSE;
END_IF

IF distep_AutoCleaning = E_AutoCleaningStep.IDLE OR distep_AutoCleaning = E_AutoCleaningStep.SELECT_STAGE OR distep_AutoCleaning = E_AutoCleaningStep.CHECK_TIME_REMAINING OR distep_AutoCleaning = E_AutoCleaningStep.CHECK_PROCESS_STATE OR distep_AutoCleaning = E_AutoCleaningStep.DRAIN_OPEN_ALL OR distep_AutoCleaning = E_AutoCleaningStep.DRAIN_CLOSE_ALL THEN
	CIP_Outputs.CIP_ready_next_stage:=TRUE;
END_IF
(* ################################################# *)
(* ################################################# *)
CASE distep_AutoCleaning OF

(* ####################################################################################### *)
(* ################################################# *)
E_AutoCleaningStep.IDLE:
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;

IF xMB_AutoCleaning THEN
	//??
	xTank_Flag_RUN:= FALSE;
	xTANK_Send_MFILL_TankMinLevel:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xTank_MBStr_STOP:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	xFlag_MaxTime_Pump_STOP:= FALSE;
	xTank_Flag_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	machine.vA_MainInletValve.faststop();


	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	machine.tankPressure.drive.stop ();
	machine.tankPressure.drive.releasePressure();
	xCleaningProcedureDone:= FALSE;
	distep_AutoCleaning:= E_AutoCleaningStep.NOZZLE_CLEAN_INIT;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.NOZZLE_CLEAN_INIT:
machine.nozzlePosCleaning.drive.init ();
distep_AutoCleaning:= E_AutoCleaningStep.NOZZLE_CLEAN_START;

(* ################################################# *)
E_AutoCleaningStep.NOZZLE_CLEAN_START:
machine.nozzlePosCleaning.drive.start ();
distep_AutoCleaning:= E_AutoCleaningStep.NOZZLE_CLEAN_WAIT;

(* ################################################# *)
E_AutoCleaningStep.NOZZLE_CLEAN_WAIT:
IF machine.nozzlePosCleaning.state.done THEN
	distep_AutoCleaning:= E_AutoCleaningStep.CHECK_CLEANING_POS;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.CHECK_CLEANING_POS:
IF machine.state.nozzleOnCleaningPos THEN
	CIP_Outputs.CIP_ready := TRUE;
	distep_AutoCleaning:= E_AutoCleaningStep.SELECT_STAGE;
ELSE
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
END_IF

(* ################################################# *)
E_AutoCleaningStep.SELECT_STAGE:
IF FillerProcessCom.Command.RequestToCIP AND FillerProcessCom.Command.TimeRemainingInCIP >0 THEN
	IF CIP_BypassCleaning_stage THEN
		distep_AutoCleaning := E_AutoCleaningStep.CONNECTION_PREPARE;
	ELSIF CIP_TankCleaning_stage THEN 
		distep_AutoCleaning:= E_AutoCleaningStep.TANK_PREPARE;
	ELSIF CIP_NozzlesCleaning_stage THEN 
		distep_AutoCleaning:= E_AutoCleaningStep.NOZZLES_PREPARE;
	ELSIF CIP_Drain_Stage THEN
		distep_AutoCleaning:= E_AutoCleaningStep.DRAIN_OPEN_ALL;
	END_IF
			
ELSIF FillerProcessCom.Command.RequestToFlush AND (FillerProcessCom.Command.TimeRemainingFlushing) >0 THEN
	IF CIP_BypassCleaning_stage THEN
		distep_AutoCleaning := E_AutoCleaningStep.CONNECTION_PREPARE;
	ELSIF CIP_TankCleaning_stage THEN 
		distep_AutoCleaning:= E_AutoCleaningStep.TANK_PREPARE;
	ELSIF CIP_NozzlesCleaning_stage THEN 
		distep_AutoCleaning:= E_AutoCleaningStep.NOZZLES_PREPARE;
	ELSIF CIP_Drain_Stage THEN
		distep_AutoCleaning:= E_AutoCleaningStep.DRAIN_OPEN_ALL;
	END_IF
ELSIF CIP_Inputs.CIP_End THEN
	distep_AutoCleaning:= E_AutoCleaningStep.BLOWING_START;
END_IF

IF (NOT xMB_AutoCleaning) THEN
		distep_AutoCleaning:= E_AutoCleaningStep.STOP;
	ELSIF (NOT machine.state.emergencyDelayed) THEN
		distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
	ELSIF machine.state.globalAlarm THEN
		distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* #################################################################### *)
(* ################################################# *)
E_AutoCleaningStep.EMPTYING_PREPARE:
 //Tank emptying
distep_AutoCleaning:= E_AutoCleaningStep.EMPTYING_START;

(* ################################################# *)
E_AutoCleaningStep.EMPTYING_START:
machine.tankEmptying.drive.startEmptying ();
IF machine.tankEmptying.state.running THEN
	distep_AutoCleaning:= E_AutoCleaningStep.EMPTYING_WAIT;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.EMPTYING_WAIT:
IF machine.tankEmptying.state.done THEN
	distep_AutoCleaning:= E_AutoCleaningStep.EMPTYING_STOP;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.EMPTYING_STOP:
machine.tankEmptying.drive.stop ();
distep_AutoCleaning:= E_AutoCleaningStep.CONNECTION_PREPARE;

(* #################################################################### *)
(* ################################################# *)
E_AutoCleaningStep.CONNECTION_PREPARE:
// Cleaning of the tank supply connection
distep_AutoCleaning:= E_AutoCleaningStep.CONNECTION_START;

(* ################################################# *)
E_AutoCleaningStep.CONNECTION_START:
machine.connectionCleaning.drive.startClean ();
IF machine.connectionCleaning.state.running THEN
	distep_AutoCleaning:= E_AutoCleaningStep.CONNECTION_WAIT;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.CONNECTION_WAIT:
IF machine.connectionCleaning.state.done THEN
	distep_AutoCleaning:= E_AutoCleaningStep.CONNECTION_STOP;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.CONNECTION_STOP:
machine.connectionCleaning.drive.stop ();
distep_AutoCleaning:= E_AutoCleaningStep.SELECT_STAGE;

(* #################################################################### *)
(* ################################################# *)
E_AutoCleaningStep.TANK_PREPARE:
// Tank cleaning 
distep_AutoCleaning:= E_AutoCleaningStep.TANK_START;

(* ################################################# *)
E_AutoCleaningStep.TANK_START:
machine.tankCleaning.drive.startClean();
IF machine.tankCleaning.state.running THEN
	distep_AutoCleaning:= E_AutoCleaningStep.TANK_WAIT;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.TANK_WAIT:
IF machine.tankCleaning.state.done THEN
	distep_AutoCleaning:= E_AutoCleaningStep.TANK_STOP;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.TANK_STOP:
machine.tankCleaning.drive.stop();
distep_AutoCleaning:= E_AutoCleaningStep.SELECT_STAGE;

(* #################################################################### *)
(* ################################################# *)
E_AutoCleaningStep.NOZZLES_PREPARE:// Nozzle cleaning
distep_AutoCleaning:= E_AutoCleaningStep.NOZZLES_START;

(* ################################################# *)
E_AutoCleaningStep.NOZZLES_START:
machine.nozzlesCleaning.drive.startClean();
IF machine.nozzlesCleaning.state.running THEN
	distep_AutoCleaning:= E_AutoCleaningStep.NOZZLES_WAIT;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.NOZZLES_WAIT:
IF machine.nozzlesCleaning.state.done THEN
	distep_AutoCleaning:= E_AutoCleaningStep.NOZZLES_STOP;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.NOZZLES_STOP:
machine.nozzlesCleaning.drive.stop();
distep_AutoCleaning:= E_AutoCleaningStep.SELECT_STAGE;

(* #################################################################### *)
E_AutoCleaningStep.WAIT_TIME_END:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	TON_WaitForEndDrain(IN:=FALSE);
	distep_AutoCleaning:= E_AutoCleaningStep.COMM_DELAY;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* #################################################################### *)
E_AutoCleaningStep.COMM_DELAY:
//delay for communication rrefresh
TON_WaitForEndDrain(IN:=TRUE,PT:=T#1200MS);
IF TON_WaitForEndDrain.Q THEN
	TON_WaitForEndDrain(IN:=FALSE);
	distep_AutoCleaning:= E_AutoCleaningStep.CHECK_TIME_REMAINING;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* #################################################################### *)
E_AutoCleaningStep.CHECK_TIME_REMAINING:

IF FillerProcessCom.Command.TimeRemainingFlushing > 1 OR FillerProcessCom.Command.TimeRemainingInCIP > 1 THEN
	TON_WaitForEndDrain(IN:=FALSE);
	distep_AutoCleaning:= E_AutoCleaningStep.CHECK_PROCESS_STATE;
ELSIF FillerProcessCom.Command.CurrentFlushStage=5 OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.END_PROCESS THEN //Flush Air blow

	distep_AutoCleaning:= E_AutoCleaningStep.BLOWING_START;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_AutoCleaningStep.CHECK_PROCESS_STATE:

IF (FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) AND
	(FillerProcessCom.Command.CIPProcessState <> 9 AND FillerProcessCom.Command.FlushingProcessState <> 9) AND
	(FillerProcessCom.Command.CIPProcessState <> 10 AND FillerProcessCom.Command.FlushingProcessState <> 10) THEN //Flush or CIP Stopped
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
	CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE;
ELSIF FillerProcessCom.Command.CurrentFlushStage = 5 
		OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.END_PROCESS THEN //Flush Air blow

	distep_AutoCleaning:= E_AutoCleaningStep.BLOWING_START;
	CIP_Outputs.CIP_open_drain:=FALSE;
ELSIF FillerProcessCom.Command.CurrentFlushStage = 2 
		OR FillerProcessCom.Command.CurrentFlushStage = 4  
		OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.DRAIN THEN //Draning stages
			CIP_Outputs.CIP_open_drain:=TRUE;
			CIP_Outputs.CIP_blow_request:=FALSE;
	distep_AutoCleaning:= E_AutoCleaningStep.DRAIN_OPEN_ALL;
ELSIF FillerProcessCom.Command.CurrentFlushStage = 1 
		OR FillerProcessCom.Command.CurrentFlushStage = 3  
		OR (FillerProcessCom.Command.CurrentCIPStage >= FillerProcess_CIP_STAGE.AIR_BLOW AND FillerProcessCom.Command.CurrentCIPStage <= FillerProcess_CIP_STAGE.SANITIZE) THEN //Draning stages
			distep_AutoCleaning:= E_AutoCleaningStep.SELECT_STAGE;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF


(* ################################################# *)
E_AutoCleaningStep.BLOWING_START: //BLOWING
machine.nozzlesBlowing.drive.startBlowing();
IF machine.nozzlesBlowing.state.running THEN
	distep_AutoCleaning:= E_AutoCleaningStep.BLOWING_WAIT;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.BLOWING_WAIT:
IF machine.nozzlesBlowing.state.done THEN
	distep_AutoCleaning:= E_AutoCleaningStep.BLOWING_STOP;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.BLOWING_STOP:
machine.nozzlesBlowing.drive.stop();
(*IF (FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) AND
	(FillerProcessCom.Command.CIPProcessState <> 9 AND FillerProcessCom.Command.FlushingProcessState <> 9) AND
	(FillerProcessCom.Command.CIPProcessState <> 10 AND FillerProcessCom.Command.FlushingProcessState <> 10)*)
	(*(FillerProcessCom.Command.CIPProcessState = 1 AND FillerProcessCom.Command.FlushingProcessState = 1) THEN*)
//	(FillerProcessCom.Command.CIPProcessState = 1) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;

IF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* #################################################################### *)
E_AutoCleaningStep.DRAIN_OPEN_ALL:
CIP_Outputs.CIP_ready:=TRUE;
machine.vF_TankDrainValve.fastStart();
machine.vD_inletDrainValve.fastStart();
machine.vN_ManifoldValve.fastStart();
machine.vO_ManifoldValve.fastStart();
machine.vP_ManifoldValve.fastStart();
machine.vR_ManifoldValve.fastStart();
machine.vS_ManifoldValve.fastStart();
machine.vJ1_collectorDrainValve.fastStart();
machine.vJ2_collectorDrainValve.fastStart();
machine.vA_MainInletValve.fastStart();
machine.vT_CIPValve.fastStart();
machine.vH_sprayBollsValve.fastStart();
machine.vI_sprayBollsValve.fastStart();
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= TRUE;
	fillerMachine.nozzles[inx].close:= FALSE;	
END_FOR

IF NOT CIP_Drain_Stage THEN
		distep_AutoCleaning:= E_AutoCleaningStep.DRAIN_CLOSE_ALL;
(*ELSIF FillerProcessCom.Command.CurrentFlushStage=1 
		OR FillerProcessCom.Command.CurrentFlushStage=3 
		OR FillerProcessCom.Command.CurrentFlushStage=5 
		OR FillerProcessCom.Command.CurrentCIPStage = 7 
		OR (FillerProcessCom.Command.CurrentCIPStage >= 1 AND FillerProcessCom.Command.CurrentCIPStage <= 5) THEN//CIP_Inputs.CIP_End THEN //Flush Air blow
	distep_AutoCleaning:= E_AutoCleaningStep.DRAIN_CLOSE_ALL;
	//CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE;*)
ELSIF (NOT xMB_AutoCleaning) THEN
			distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* #################################################################### *)
E_AutoCleaningStep.DRAIN_CLOSE_ALL:
machine.vF_TankDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();
machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vJ1_collectorDrainValve.fastStop();
machine.vJ2_collectorDrainValve.fastStop();
machine.vA_MainInletValve.fastStop();
machine.vT_CIPValve.fastStop();
machine.vH_sprayBollsValve.fastStop();
machine.vI_sprayBollsValve.fastStop();
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

(*IF (FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) AND
	(FillerProcessCom.Command.CIPProcessState <> 9 AND FillerProcessCom.Command.FlushingProcessState <> 9) AND
	(FillerProcessCom.Command.CIPProcessState <> 10 AND FillerProcessCom.Command.FlushingProcessState <> 10) THEN //Flush or CIP Stopped
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
	CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE; 
ELS*)
IF NOT CIP_Drain_Stage THEN
		distep_AutoCleaning:= E_AutoCleaningStep.SELECT_STAGE;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)

///ToDo clean up everything under

(* #################################################################### *)
E_AutoCleaningStep.FINISH_RESET:
machine.tankPressure.drive.stop();
machine.tankPressure.drive.releasePressure();

CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;
CIP_Outputs.CIP_blow_request:=FALSE;

xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_ConnectionTankAutoClean	:= FALSE;
xMB_RefillingTank			:= FALSE;

machine.sealingCleanValve.fastStop ();

xCleaningProcedureDone:= TRUE;
machine.vA_MainInletValve.faststop();
machine.vD_inletDrainValve.faststop();
machine.vF_TankDrainValve.faststop();
machine.vH_sprayBollsValve.faststop();
machine.vI_sprayBollsValve.fastStop();
machine.vJ1_collectorDrainValve.faststop();
machine.vJ2_collectorDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();

machine.vK_cleaningValve.faststop();

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vT_CIPValve.fastStop();

machine.state.lastDraining:= FALSE;

machine.tankEmptying.drive.stop ();
machine.connectionCleaning.drive.stop ();
machine.tankCleaning.drive.stop ();
machine.nozzlesCleaning.drive.stop ();
machine.nozzlesBlowing.drive.stop ();

FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

xMB_In_DS_CipActive := FALSE;

distep_AutoCleaning:= E_AutoCleaningStep.IDLE;

(* #################################################################### *)
(* #################################################################### *)
(* ################################################# *)
E_AutoCleaningStep.STOP:
machine.tankPressure.drive.stop();
machine.tankPressure.drive.releasePressure();

CIP_Outputs.CIP_purge_request:=FALSE;
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;
CIP_Outputs.CIP_blow_request:=FALSE;

xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_ConnectionTankAutoClean	:= FALSE;
xMB_RefillingTank			:= FALSE;


machine.vA_MainInletValve.faststop();
machine.vD_inletDrainValve.faststop();
machine.vF_TankDrainValve.faststop();
machine.vH_sprayBollsValve.faststop();
machine.vI_sprayBollsValve.fastStop();
machine.vJ1_collectorDrainValve.faststop();
machine.vJ2_collectorDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();
machine.vK_cleaningValve.faststop();
machine.vT_CIPValve.fastStop();
machine.state.lastDraining:= FALSE;

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vT_CIPValve.fastStop();

machine.tankEmptying.drive.stop ();
machine.connectionCleaning.drive.stop ();
machine.tankCleaning.drive.stop ();
machine.nozzlesCleaning.drive.stop ();
machine.nozzlesBlowing.drive.stop ();

FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR
distep_AutoCleaning:= E_AutoCleaningStep.STOP_TIMER_RESET;

(* ################################################# *)
E_AutoCleaningStep.STOP_TIMER_RESET:
TON_WaitForPressureOff (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForPressureOff.Q) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP_WAIT_PRESSURE;
END_IF

(* ################################################# *)
E_AutoCleaningStep.STOP_WAIT_PRESSURE:
machine.vF_TankDrainValve.fastStart();
machine.vJ1_collectorDrainValve.fastStart();
machine.vJ2_collectorDrainValve.fastStart();
machine.vN_ManifoldValve.fastStart();

machine.vO_ManifoldValve.fastStart();
machine.vP_ManifoldValve.fastStart();
machine.vR_ManifoldValve.fastStart();
machine.vS_ManifoldValve.fastStart();

TON_WaitForPressureOff (IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_WaitForPressureOff.Q THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP_SEALING_VALVE;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.STOP_SEALING_VALVE:
machine.sealingCleanValve.fastStop ();
distep_AutoCleaning:= E_AutoCleaningStep.STOP_CLOSE_NOZZLES;	


(* ################################################# *)
E_AutoCleaningStep.STOP_CLOSE_NOZZLES:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_NozzleCloseDelay.Q) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP_WAIT_NOZZLES;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.STOP_WAIT_NOZZLES:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

TON_NozzleOpenDelay(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF TON_NozzleOpenDelay.Q THEN
	distep_AutoCleaning:= E_AutoCleaningStep.NOZZLE_CLEAN_BACK_INIT;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.NOZZLE_CLEAN_BACK_INIT:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

machine.vF_TankDrainValve.fastStop();
machine.vJ1_collectorDrainValve.fastStop();
machine.vJ2_collectorDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();

machine.nozzlePosCleaning.drive.init ();
distep_AutoCleaning:= E_AutoCleaningStep.NOZZLE_CLEAN_BACK;

(* ################################################# *)
E_AutoCleaningStep.NOZZLE_CLEAN_BACK:
machine.nozzlePosCleaning.drive.back ();
distep_AutoCleaning:= E_AutoCleaningStep.NOZZLE_CLEAN_BACK_WAIT;

(* ################################################# *)
E_AutoCleaningStep.NOZZLE_CLEAN_BACK_WAIT:
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP_DONE;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_AutoCleaningStep.STOP_DONE:
distep_AutoCleaning:= E_AutoCleaningStep.IDLE;



(* ################################################# *)
E_AutoCleaningStep.ERROR:
FOR inx:= 1 TO 32 DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_ConnectionTankAutoClean	:= FALSE;
xMB_RefillingTank			:= FALSE;

machine.vA_MainInletValve.faststop();
machine.vD_tankDirectInput.faststop();	
machine.vD_inletDrainValve.faststop();
machine.vF_TankDrainValve.faststop();
machine.vH_sprayBollsValve.faststop();
machine.vJ1_collectorDrainValve.faststop();
machine.vK_cleaningValve.faststop();
machine.sealingCleanValve.fastStop();

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vT_CIPValve.fastStop();

CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;
CIP_Outputs.CIP_blow_request:=FALSE;

machine.tankEmptying.drive.stop ();
machine.connectionCleaning.drive.stop ();
machine.tankCleaning.drive.stop ();
machine.nozzlesCleaning.drive.stop ();
machine.nozzlesBlowing.drive.stop ();

FOR inx:= 1 TO 32 DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR
distep_AutoCleaning:= E_AutoCleaningStep.IDLE;


END_CASE
