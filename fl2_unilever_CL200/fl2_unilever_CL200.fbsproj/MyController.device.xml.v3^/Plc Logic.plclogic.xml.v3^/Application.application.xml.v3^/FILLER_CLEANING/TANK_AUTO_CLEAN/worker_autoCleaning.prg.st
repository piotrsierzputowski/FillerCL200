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
	TON_PumpBlowTime			: TON;
	xTestFeed: BOOL;
	inx				: INT;
	
	idxPumpBlowCycle : INT:=0;
	
	TON_WaitForPressureOff   : TON;

	// Filler splits the CIP stage time between its cleaning stages (Filler_Integration.xlsx, sheet "CIP sequence")
	rCipSplitBypass		: REAL := 30.0;	// [%] connection (bypass) cleaning
	rCipSplitTank		: REAL := 30.0;	// [%] tank (sprayballs) cleaning, the rest of the stage = nozzles cleaning
	rCipStageElapsed	: REAL;			// [%] elapsed part of the current CIP stage

	TON_DrainAfterCipEnd	: TON;		// drain after CIP_End, time from HMI (wMB_AutoClean_DrainTime)
	TON_CollectorRelease	: TON;		// alarm: J1, J2 open 10 s before the sealing is released
	timDrainAfterCipEnd		: TIME;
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
	xMB_AutoCleaning:= TRUE;
	xMBRun_AutoCleaning:= FALSE;
	wMBRun_Cleaning.5 := FALSE;
END_IF

IF xMBStop_AutoCleaning THEN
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

IF distep_AutoCleaning = E_AutoCleaningStep.IDLE OR distep_AutoCleaning = E_AutoCleaningStep.SELECT_STAGE OR distep_AutoCleaning = E_AutoCleaningStep.DRAIN_OPEN_ALL OR distep_AutoCleaning = E_AutoCleaningStep.DRAIN_CLOSE_ALL THEN
	CIP_Outputs.CIP_ready_next_stage:=TRUE;
END_IF

(* ###################################################################################################################### *)
(* Filler cleaning stage from CIP stage time: elapsed part of the stage = (CipStageTotalTime - CipTimeRemaining) / CipStageTotalTime.
   0 .. rCipSplitBypass                 -> connection (bypass) cleaning
   rCipSplitBypass .. + rCipSplitTank   -> tank (sprayballs) cleaning
   rest of the stage                    -> nozzles cleaning
   No stage when CIP is not in progress, the stage time is over or CIP_End is received. *)
IF FillerProcessCom.Command.CIPInProgress AND (NOT CIP_Inputs.CIP_End) AND
	FillerProcessCom.Command.TimeRemainingInCIP > 0 AND FillerProcessCom.Command.TotalCIPStageTime > 0 THEN
	rCipStageElapsed := DINT_TO_REAL(FillerProcessCom.Command.TotalCIPStageTime - FillerProcessCom.Command.TimeRemainingInCIP) * 100.0
						/ DINT_TO_REAL(FillerProcessCom.Command.TotalCIPStageTime);
	CIP_BypassCleaning_stage	:= rCipStageElapsed < rCipSplitBypass;
	CIP_TankCleaning_stage		:= rCipStageElapsed >= rCipSplitBypass AND rCipStageElapsed < (rCipSplitBypass + rCipSplitTank);
	CIP_NozzlesCleaning_stage	:= rCipStageElapsed >= (rCipSplitBypass + rCipSplitTank);
ELSE
	rCipStageElapsed			:= 0.0;
	CIP_BypassCleaning_stage	:= FALSE;
	CIP_TankCleaning_stage		:= FALSE;
	CIP_NozzlesCleaning_stage	:= FALSE;
END_IF

// Drain time after CIP_End from HMI [s], 0 = default 30 s
IF wMB_AutoClean_DrainTime = 0 THEN
	timDrainAfterCipEnd := T#30S;
ELSE
	timDrainAfterCipEnd := UDINT_TO_TIME(WORD_TO_UDINT(wMB_AutoClean_DrainTime) * 1000);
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
// Every cleaning stage (connection, tank, nozzles) returns here. CIP_End -> drain (time from HMI) -> blowing.
IF CIP_Inputs.CIP_End THEN
	TON_DrainAfterCipEnd(IN:=FALSE);
	distep_AutoCleaning:= E_AutoCleaningStep.DRAIN_OPEN_ALL;
ELSIF CIP_BypassCleaning_stage THEN
	distep_AutoCleaning := E_AutoCleaningStep.CONNECTION_PREPARE;
ELSIF CIP_TankCleaning_stage THEN
	distep_AutoCleaning:= E_AutoCleaningStep.TANK_PREPARE;
ELSIF CIP_NozzlesCleaning_stage THEN
	distep_AutoCleaning:= E_AutoCleaningStep.NOZZLES_PREPARE;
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

TON_DrainAfterCipEnd(IN:=TRUE, PT:=timDrainAfterCipEnd);
IF TON_DrainAfterCipEnd.Q THEN
	TON_DrainAfterCipEnd(IN:=FALSE);
	distep_AutoCleaning:= E_AutoCleaningStep.DRAIN_CLOSE_ALL;
ELSIF (NOT xMB_AutoCleaning) THEN
	TON_DrainAfterCipEnd(IN:=FALSE);
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	TON_DrainAfterCipEnd(IN:=FALSE);
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
	TON_DrainAfterCipEnd(IN:=FALSE);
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

IF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR;	
ELSE
	distep_AutoCleaning:= E_AutoCleaningStep.BLOWING_START;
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
// J1, J2 stay open: collector pressure release in STOP_WAIT_PRESSURE before the sealing is released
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

// collector pressure release: J1, J2 open 10 s and until the cleaning FBs finished their own release; no emergency: at once
TON_WaitForPressureOff (IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF (TON_WaitForPressureOff.Q AND (NOT machine.nozzlesCleaning.state.collectorRelease) AND (NOT machine.tankEmptying.state.collectorRelease))
	OR (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= E_AutoCleaningStep.STOP_SEALING_VALVE;	
END_IF

(* ################################################# *)
E_AutoCleaningStep.STOP_SEALING_VALVE:
machine.sealingCleanValve.fastStop ();
machine.vJ1_collectorDrainValve.fastStop();
machine.vJ2_collectorDrainValve.fastStop();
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
machine.vI_sprayBollsValve.fastStop();
machine.vN_ManifoldValve.fastStop();
machine.vK_cleaningValve.faststop();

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

// Alarm with emergency OK and sealing on: release the collector pressure first. No emergency: everything at once.
TON_CollectorRelease(IN:= FALSE);
IF machine.state.emergencyDelayed AND machine.sealingCleanValve.state.out THEN
	distep_AutoCleaning:= E_AutoCleaningStep.ERROR_COLLECTOR_RELEASE;
ELSE
	machine.vJ1_collectorDrainValve.faststop();
	machine.vJ2_collectorDrainValve.fastStop();
	machine.sealingCleanValve.fastStop();
	distep_AutoCleaning:= E_AutoCleaningStep.IDLE;
END_IF

(* ################################################# *)
E_AutoCleaningStep.ERROR_COLLECTOR_RELEASE:
// nozzles closed, J1, J2 open 10 s and until the cleaning FBs finished their own release, then sealing and J off
FOR inx:= 1 TO 32 DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR
machine.vJ1_collectorDrainValve.fastStart();
machine.vJ2_collectorDrainValve.fastStart();

TON_CollectorRelease(IN:= TRUE, PT:= T#10S);
IF (TON_CollectorRelease.Q AND (NOT machine.nozzlesCleaning.state.collectorRelease) AND (NOT machine.tankEmptying.state.collectorRelease))
	OR (NOT machine.state.emergencyDelayed) THEN
	TON_CollectorRelease(IN:= FALSE);
	machine.vJ1_collectorDrainValve.faststop();
	machine.vJ2_collectorDrainValve.fastStop();
	machine.sealingCleanValve.fastStop();
	distep_AutoCleaning:= E_AutoCleaningStep.IDLE;
END_IF


END_CASE
