__METADATA__
{
  "v3Meta": {
    "objectGuid": "56e2bed0-340b-4c57-9b39-3be65d268627",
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
PROGRAM worker_nozzles_cleaning
(*
	Purpose     : Starts/stops automatic nozzle cleaning from HMI: moves nozzles to cleaning position, opens sealing valve and runs the cleaning FB.
	Called from : POU_Tank_Main
*)
VAR
	distep_AutoClean		: E_NozzlesWorkerStep:= E_NozzlesWorkerStep.IDLE;
	TON_WaitCollectorRelease	: TON;	// END: wait for the collector pressure release of FB_CLEAN_NOZZLES before the sealing is released
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_NozzlesAutoClean		:= wMBRun_Cleaning.3;
xMBStop_NozzlesAutoClean	:= wMBStop_Cleaning.3;

IF xMBRun_NozzlesAutoClean THEN
	IF (NOT xTank_Flag_RUN) AND NOT(xMB_AutoCleaning) THEN
		xMB_NozzlesAutoClean:= TRUE;
	END_IF
	xMBRun_NozzlesAutoClean:= FALSE;
	wMBRun_Cleaning.3 := FALSE;
END_IF

IF xMBStop_NozzlesAutoClean THEN
	xMB_NozzlesAutoClean:= FALSE;
	xMBStop_NozzlesAutoClean:= FALSE;
	wMBStop_Cleaning.3 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_AutoClean OF

(* ####################################################################################### *)
(* ################################################# *)
E_NozzlesWorkerStep.IDLE:
IF xMB_NozzlesAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_AutoClean:= E_NozzlesWorkerStep.NOZZLE_CLEAN_INIT;	
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.NOZZLE_CLEAN_INIT:
machine.nozzlePosCleaning.drive.init ();
distep_AutoClean:= E_NozzlesWorkerStep.NOZZLE_CLEAN_START;

(* ################################################# *)
E_NozzlesWorkerStep.NOZZLE_CLEAN_START:
machine.nozzlePosCleaning.drive.start ();
distep_AutoClean:= E_NozzlesWorkerStep.NOZZLE_CLEAN_WAIT;

(* ################################################# *)
E_NozzlesWorkerStep.NOZZLE_CLEAN_WAIT:
IF machine.nozzlePosCleaning.state.done THEN
	machine.sealingCleanValve.fastStart();
	distep_AutoClean:= E_NozzlesWorkerStep.CLEAN_START;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;	
ELSIF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoClean:= E_NozzlesWorkerStep.END;	
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.CLEAN_START:
machine.nozzlesCleaning.drive.startClean();
IF machine.nozzlesCleaning.state.running THEN
	distep_AutoClean:= E_NozzlesWorkerStep.CLEAN_WAIT;
ELSIF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoClean:= E_NozzlesWorkerStep.END;	
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.CLEAN_WAIT:
IF machine.nozzlesCleaning.state.done THEN
	distep_AutoClean:= E_NozzlesWorkerStep.CLEAN_STOP;
ELSIF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoClean:= E_NozzlesWorkerStep.END;	
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.CLEAN_STOP:
machine.nozzlesCleaning.drive.stop();
distep_AutoClean:= E_NozzlesWorkerStep.CHECK_TIME_REMAINING;

(* #################################################################### *)
E_NozzlesWorkerStep.CHECK_TIME_REMAINING:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	distep_AutoClean:= E_NozzlesWorkerStep.CHECK_CIP_END;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;	
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.CHECK_CIP_END:
IF CIP_Inputs.CIP_End THEN 
	distep_AutoClean:= E_NozzlesWorkerStep.SEALING_VALVE_CLOSE;
ELSIF (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) AND  CIP_Inputs.CIP_running THEN
	distep_AutoClean:= E_NozzlesWorkerStep.CLEAN_START;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
	distep_AutoClean:= E_NozzlesWorkerStep.END;	
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.SEALING_VALVE_CLOSE:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	distep_AutoClean:= E_NozzlesWorkerStep.NOZZLE_CLEAN_BACK;
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.NOZZLE_CLEAN_BACK:
machine.nozzlePosCleaning.drive.back ();
distep_AutoClean:= E_NozzlesWorkerStep.NOZZLE_CLEAN_BACK_WAIT;

(* ################################################# *)
E_NozzlesWorkerStep.NOZZLE_CLEAN_BACK_WAIT:
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_AutoClean:= E_NozzlesWorkerStep.PASS_330;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoClean:= E_NozzlesWorkerStep.END;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoClean:= E_NozzlesWorkerStep.END;
END_IF

(* ################################################# *)
E_NozzlesWorkerStep.PASS_330:
distep_AutoClean:= E_NozzlesWorkerStep.END;

(* ################################################# *)
E_NozzlesWorkerStep.END:

CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;


xMB_TankPressure_OFF:= FALSE;
xMB_NozzlesAutoClean:= FALSE;
machine.nozzlesCleaning.drive.stop();

// Stop / alarm: FB_CLEAN_NOZZLES keeps J1, J2 open 10 s (state.collectorRelease) - the sealing is released after it.
// 0.5 s for the FB to start the release, max. 20 s. No emergency: at once.
TON_WaitCollectorRelease(IN:= TRUE, PT:= T#20S);
IF ((TON_WaitCollectorRelease.ET >= T#500MS) AND (NOT machine.nozzlesCleaning.state.collectorRelease))
	OR TON_WaitCollectorRelease.Q OR (NOT machine.state.emergencyDelayed) THEN
	TON_WaitCollectorRelease(IN:= FALSE);
	machine.sealingCleanValve.fastStop ();

	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

	distep_AutoClean:= E_NozzlesWorkerStep.IDLE;
END_IF

END_CASE;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
