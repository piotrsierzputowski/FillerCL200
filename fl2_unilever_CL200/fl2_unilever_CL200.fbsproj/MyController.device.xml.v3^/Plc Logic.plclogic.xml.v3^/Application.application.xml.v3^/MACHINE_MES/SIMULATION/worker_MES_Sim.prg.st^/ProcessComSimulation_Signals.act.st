__METADATA__
{
  "v3Meta": {
    "objectGuid": "2a499aa6-e9d0-4420-b46f-83a1786b407f",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF machine.tankVolume.state.tankActlevel > rSetPointHighMAX_VolumeMeasureBuffertank THEN
	FillerProcessCom.Status.SideBowlLevelHiHi := FALSE;
ELSE
	FillerProcessCom.Status.SideBowlLevelHiHi := TRUE;
END_IF

FillerProcessCom.Status.SpeedBPM:=REAL_TO_DINT(machine.performanceFiller.status.tenCycles);

IF (*machine.tankVolume.state.outProductFeeding AND*) FillerProcessCom.Command.RequestToPig THEN
	FillerProcessCom.Status.FillerReadyForPig:=TRUE;
ELSE
	FillerProcessCom.Status.FillerReadyForPig:=FALSE;
END_IF

FillerProcessCom.Status.FillerReadyForProduct:= machine.tankVolume.state.outProductFeeding AND
												machine.vA_MainInletValve.state.out AND machine.vA_MainInletValve.state.outOK;

FillerProcessCom.Status.EStopActive:=machine.safetyStatus.fillerRDY;

CIP_DrainValveOpen := TRUE;
(* ########################################################################### *)
// CIP station heartbeat, toggles every 1 s; xSimHeartbeatLost = test of the communication loss
TON_SimHeartbeat(IN:= NOT TON_SimHeartbeat.Q AND NOT xSimHeartbeatLost, PT:= T#1S);
IF TON_SimHeartbeat.Q THEN
	xSimHeartbeat:= NOT xSimHeartbeat;
END_IF
FillerProcessCom.Command.Heartbeat:= xSimHeartbeat;

(* ###################################################################################################################### *)
FillerProcessCom.Command.CIPDestination := 1;
IF FillerProcessCom.Command.CIPDestination = 1 THEN
	CIP_Inputs.CIP_Ready:=TRUE;
ELSE
	CIP_Inputs.CIP_Ready:=FALSE;
END_IF

(* CIP station simulator - test of the auto cleaning without the CIP station.
   Answers ReadyForCIP of the filler with the CIP -> Filler signals of Filler_Integration.xlsx:
   CipInProgress, CipStageTotalTime, CipTimeRemaining (counts down), CIP_End after the last CIP stage; CIP_BlowReady always TRUE.
   The filler splits every CIP stage time into connection / tank / nozzles cleaning (worker_autoCleaning).
   Stage time: the nozzles share of the stage must hold the whole nozzles cleaning from HMI (x rSimNozzleReserve), at least tSimCipStageTimeMin.
   Settings (online): tSimCipStageTimeMin, rSimNozzleReserve, iSimCipStages, tSimCipStageGap.
   Filler drops ReadyForCIP (stop, error, end of blowing) -> simulator back to idle. *)
IF NOT CIP_Outputs.CIP_ready THEN
	stepStage := 0;
END_IF

CASE stepStage OF
	
	0:	// idle, wait for the filler ready for CIP
		xSimCipInProgress := FALSE;
		diSimCipState := 1;
		diSimCipStage := 0;
		diSimStageTotal := 0;
		diSimTimeRemaining := 0;
		xSimCipEnd := FALSE;
		iSimCipStageAct := 0;
		TON_SimCleaning(IN:=FALSE);
		TON_SimCleaningDelay(IN:=FALSE);
		IF CIP_Outputs.CIP_ready THEN
			stepStage := 10;
		END_IF
		
	10:	// start of the next CIP stage
		iSimCipStageAct := iSimCipStageAct + 1;
		xSimCipInProgress := TRUE;
		diSimCipState := 4; //CIP Running
		diSimCipStage := LIMIT(2, iSimCipStageAct + 1, 5); //2 hot rinse, 3 wash, 4 cold rinse, 5 sanitize
		// nozzles cleaning time from HMI (FB_CLEAN_NOZZLES): 4 manifold sections + nozzles one by one / by 8 (all at once: sections only)
		rSimNozzleCleanTime := 4.0 * machine.nozzlesCleaning.param.timeManifoldCleaning;
		CASE machine.nozzlesCleaning.param.CleaningNozzlesGroup OF
			1:	rSimNozzleCleanTime := rSimNozzleCleanTime + 4.0 * (machine.nozzlesCleaning.param.timeNozzlesOpen + machine.nozzlesCleaning.param.timeNozzleDelayClose);
			2:	; //all nozzles open until the stage end
		ELSE
			rSimNozzleCleanTime := rSimNozzleCleanTime + INT_TO_REAL(machine.config.iNozzleNumbers) *
				(machine.nozzlesCleaning.param.timeNozzlesOpen + machine.nozzlesCleaning.param.timeNozzleDelayClose);
		END_CASE
		rSimNozzleShare := 100.0 - worker_autoCleaning.rCipSplitBypass - worker_autoCleaning.rCipSplitTank;
		IF rSimNozzleShare >= 1.0 THEN
			tSimCipStageTime := MAX(tSimCipStageTimeMin, REAL_TO_TIME(rSimNozzleCleanTime * rSimNozzleReserve * 100.0 / rSimNozzleShare * 1000.0));
		ELSE
			tSimCipStageTime := tSimCipStageTimeMin;
		END_IF
		diSimStageTotal := TIME_TO_DINT(tSimCipStageTime) / 1000; //[s]
		diSimTimeRemaining := diSimStageTotal;
		TON_SimCleaning(IN:=FALSE);
		stepStage := 20;
		
	20:	// CIP stage running, time remaining counts down
		TON_SimCleaning(IN:=TRUE, PT:=tSimCipStageTime);
		diSimTimeRemaining := diSimStageTotal - TIME_TO_DINT(TON_SimCleaning.ET) / 1000;
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(IN:=FALSE);
			diSimTimeRemaining := 0;
			IF iSimCipStageAct < iSimCipStages THEN
				stepStage := 30;
			ELSE
				stepStage := 40;
			END_IF
		END_IF
		
	30:	// pause between CIP stages (no time remaining)
		diSimTimeRemaining := 0;
		TON_SimCleaningDelay(IN:=TRUE, PT:=tSimCipStageGap);
		IF TON_SimCleaningDelay.Q THEN
			TON_SimCleaningDelay(IN:=FALSE);
			stepStage := 10;
		END_IF
		
	40:	// CIP end: filler drains (wMB_AutoClean_DrainTime) and blows, then drops ReadyForCIP
		diSimCipStage := 7; //End
		diSimTimeRemaining := 0;
		xSimCipEnd := TRUE;
		
END_CASE

// CIP station -> filler, every cycle
FillerProcessCom.Command.CIPInProgress := xSimCipInProgress;
FillerProcessCom.Command.CIPProcessState := diSimCipState;
FillerProcessCom.Command.CurrentCIPStage := diSimCipStage;
FillerProcessCom.Command.TotalCIPStageTime := diSimStageTotal;
FillerProcessCom.Command.TimeRemainingInCIP := diSimTimeRemaining;
CIP_Inputs.CIP_End := xSimCipEnd;
CIP_Inputs.CIP_BlowReady := TRUE; //always: FB_CLEAN_NOZZLES (end of every CIP stage) and FB_BLOW_NOZZLES wait for it

CIP_Inputs.CIP_Purge_ready := TRUE;
CIP_Inputs.CIP_running:= TRUE;
CIP_Inputs.CIP_Return_pump_running:=TRUE; //CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING
CIP_Inputs.CIP_Route_ok:=TRUE; //CIP_TKR_TO_FLL_1.RT_ROUTE_OK
CIP_Inputs.CIP_State := FillerProcessCom.Command.CIPProcessState;
	CIP_Inputs.CIP_total_time:=FillerProcessCom.Command.TotalCIPStageTime;
	CIP_Inputs.CIP_remaining_time_stage:=FillerProcessCom.Command.TimeRemainingInCIP;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

FillerProcessCom.Status.FillerReadyForCIP:= CIP_Outputs.CIP_ready;
FillerProcessCom.Status.FillerReadyForFlush:= CIP_Outputs.CIP_ready;
FillerProcessCom.Status.RequestToPurgeToTote:= CIP_Outputs.CIP_purge_request;
FillerProcessCom.Status.RequestToOpenDrainValve:= CIP_Outputs.CIP_open_drain;

FillerProcessCom.Status.RunPermissive := (machine.tankVolume.state.outProductFeeding AND 
											machine.vA_MainInletValve.state.out AND	machine.vA_MainInletValve.state.outOK) OR
												CIP_Outputs.CIP_Ready;

FillerProcessCom.Status.TankLevel := REAL_TO_DINT(machine.tankVolume.state.tankActlevel);

FillerProcessCom.Status.ProductionSetpoint:=REAL_TO_DINT(rSetPointMIN_VolumeMeasureBuffertank)*100;
(* ###################################################################################################################### *)

FillerProcessCom.Status.InletDrainValveOpen:=machine.vD_inletDrainValve.state.outOK;
FillerProcessCom.Status.InletDrainValveClosed:=machine.vD_inletDrainValve.state.inOK;
FillerProcessCom.Status.InletDrainValveFaulted:=machine.vD_inletDrainValve.state.inErr OR machine.vD_inletDrainValve.state.outErr ;

FillerProcessCom.Status.MainInletValveOpen:=machine.vA_MainInletValve.state.outOK;
FillerProcessCom.Status.MainInletValveClosed:=machine.vA_MainInletValve.state.inOK;
FillerProcessCom.Status.MainInletValveFaulted:=machine.vA_MainInletValve.state.inErr OR machine.vA_MainInletValve.state.outErr ;

FillerProcessCom.Status.SideSprayballValveOpen:=machine.vI_sprayBollsValve.state.outOK;
FillerProcessCom.Status.SideSprayballValveClosed:=machine.vI_sprayBollsValve.state.inOK;
FillerProcessCom.Status.SideSprayballValveFaulted:=machine.vI_sprayBollsValve.state.inErr OR machine.vI_sprayBollsValve.state.outErr ;

FillerProcessCom.Status.SprayballValveOpen:=machine.vH_sprayBollsValve.state.outOK;
FillerProcessCom.Status.SprayballValveClosed:=machine.vH_sprayBollsValve.state.inOK;
FillerProcessCom.Status.SprayballValveFaulted:=machine.vH_sprayBollsValve.state.inErr OR machine.vH_sprayBollsValve.state.outErr ;

FillerProcessCom.Status.CIPValveOpen:=machine.vT_CIPValve.state.outOK;
FillerProcessCom.Status.CIPValveClosed:=machine.vT_CIPValve.state.inOK;
FillerProcessCom.Status.CIPValveFaulted:=machine.vT_CIPValve.state.inErr OR machine.vT_CIPValve.state.outErr ;

