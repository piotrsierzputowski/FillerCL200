__METADATA__
{
  "v3Meta": {
    "objectGuid": "2406d7ed-2d6d-463a-b283-0d5f3baa3fc0",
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
PROGRAM worker_tank_emptying
(*
	Purpose     : Runs the buffer tank emptying auto-clean sequence: nozzle to cleaning position, sealing valve, emptying, delay and return.
	Called from : POU_Tank_Main
*)
VAR
	distep_EmptyingTankAutoClean	: E_TankEmptyingWorkerStep:= E_TankEmptyingWorkerStep.IDLE;
	stoptankDelay					: TON;
	TON_WaitCollectorRelease		: TON;	// END: wait for the collector pressure release of FB_TANK_EMPTYING before the sealing is released
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_EmptyingTankAutoClean	:= wMBRun_Cleaning.0;
xMBStop_EmptyingTankAutoClean	:= wMBStop_Cleaning.0;

IF xMBRun_EmptyingTankAutoClean THEN
	IF (NOT xMB_AutoVentingStart) AND (NOT xMB_AutoCleaning) AND NOT (xMB_OilFlush) AND (NOT ETH_OtherFL_ClnVentActive) THEN
		xMB_EmptyingTankAutoClean:= TRUE;
	END_IF
	xMBRun_EmptyingTankAutoClean:= FALSE;
	wMBRun_Cleaning.0 := FALSE;
END_IF

IF xMBStop_EmptyingTankAutoClean THEN
	xMB_EmptyingTankAutoClean:= FALSE;
	xMBStop_EmptyingTankAutoClean:= FALSE;
	wMBStop_Cleaning.0 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_EmptyingTankAutoClean OF

(* ################################################# *)
E_TankEmptyingWorkerStep.IDLE:
IF xMB_EmptyingTankAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.NOZZLE_CLEAN_INIT;	
END_IF

(* ################################################# *)
E_TankEmptyingWorkerStep.NOZZLE_CLEAN_INIT:
machine.nozzlePosCleaning.drive.init ();
distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.NOZZLE_CLEAN_START;

(* ################################################# *)
E_TankEmptyingWorkerStep.NOZZLE_CLEAN_START:
machine.nozzlePosCleaning.drive.start ();
distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.NOZZLE_CLEAN_WAIT;

(* ################################################# *)
E_TankEmptyingWorkerStep.NOZZLE_CLEAN_WAIT:
IF machine.nozzlePosCleaning.state.done THEN
	machine.sealingCleanValve.fastStart ();
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.CLEAN_START;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;	
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;	
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankEmptyingWorkerStep.CLEAN_START:
machine.tankEmptying.drive.startEmptying ();
IF machine.tankEmptying.state.running THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.CLEAN_WAIT;
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankEmptyingWorkerStep.CLEAN_WAIT:
IF machine.tankEmptying.state.done THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.CLEAN_STOP;
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankEmptyingWorkerStep.CLEAN_STOP:
machine.tankEmptying.drive.stop();
distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.SEALING_VALVE_CLOSE;

(* ################################################# *)
E_TankEmptyingWorkerStep.SEALING_VALVE_CLOSE:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	stoptankDelay(IN:=FALSE);
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.WAIT_AFTER_EMPTYING;
END_IF

(* ################################################# *)
E_TankEmptyingWorkerStep.WAIT_AFTER_EMPTYING:
stoptankDelay(IN:= TRUE, PT:= REAL_TO_TIME(WORD_TO_REAL(wMB_TankClean_AFterEmptyingTankTime)*1000));
IF stoptankDelay.Q THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.NOZZLE_CLEAN_BACK;
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankEmptyingWorkerStep.NOZZLE_CLEAN_BACK:
machine.nozzlePosCleaning.drive.back ();
distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.NOZZLE_CLEAN_BACK_WAIT;

(* ################################################# *)
E_TankEmptyingWorkerStep.NOZZLE_CLEAN_BACK_WAIT:
IF machine.nozzlePosCleaning.state.doneBack THEN
	machine.sealingCleanValve.fastStop ();
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.PASS_330;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;
END_IF

(* ################################################# *)
E_TankEmptyingWorkerStep.PASS_330:
distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.END;

(* ################################################# *)
E_TankEmptyingWorkerStep.END:

CIP_Outputs.CIP_purge_request:=FALSE;

xMB_TankPressure_OFF:= FALSE;
xMB_EmptyingTankAutoClean:= FALSE;
machine.nozzlePosCleaning.drive.stop();
machine.tankEmptying.drive.stop ();

// Stop / alarm: FB_TANK_EMPTYING keeps J1, J2 open 10 s (state.collectorRelease) - the sealing is released after it.
// 0.5 s for the FB to start the release, max. 20 s. No emergency: at once.
TON_WaitCollectorRelease(IN:= TRUE, PT:= T#20S);
IF ((TON_WaitCollectorRelease.ET >= T#500MS) AND (NOT machine.tankEmptying.state.collectorRelease))
	OR TON_WaitCollectorRelease.Q OR (NOT machine.state.emergencyDelayed) THEN
	TON_WaitCollectorRelease(IN:= FALSE);
	machine.sealingCleanValve.fastStop ();
	
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

	distep_EmptyingTankAutoClean:= E_TankEmptyingWorkerStep.IDLE;
END_IF

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
