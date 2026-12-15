__METADATA__
{
  "v3Meta": {
    "objectGuid": "2b6c42c4-b35d-40ad-8a9b-a6da70b21ca2",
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
PROGRAM worker_blowing
(*
	Purpose     : Runs the nozzle blowing auto-clean sequence: moves nozzles to cleaning position, blows, closes sealing valve and moves back.
	Called from : POU_Tank_Main
*)
VAR
	distep_NozzleBlowing		: E_BlowingWorkerStep:= E_BlowingWorkerStep.IDLE;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_BlowingAutoClean		:= wMBRun_Cleaning.4;
xMBStop_BlowingAutoClean	:= wMBStop_Cleaning.4;

IF xMBRun_BlowingAutoClean THEN
	IF (NOT xTank_Flag_RUN) AND NOT(xMB_AutoCleaning) THEN
		xMB_BlowingAutoClean:= TRUE;
	END_IF
	xMBRun_BlowingAutoClean:= FALSE;
	wMBRun_Cleaning.4 := FALSE;
END_IF

IF xMBStop_BlowingAutoClean THEN
	xMB_BlowingAutoClean:= FALSE;
	xMBStop_BlowingAutoClean:= FALSE;
	wMBStop_Cleaning.4 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_NozzleBlowing OF

(* ################################################# *)
E_BlowingWorkerStep.IDLE:
IF xMB_BlowingAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_NozzleBlowing:= E_BlowingWorkerStep.NOZZLE_CLEAN_INIT;	
END_IF

(* ################################################# *)
E_BlowingWorkerStep.NOZZLE_CLEAN_INIT:
machine.nozzlePosCleaning.drive.init ();
distep_NozzleBlowing:= E_BlowingWorkerStep.NOZZLE_CLEAN_START;

(* ################################################# *)
E_BlowingWorkerStep.NOZZLE_CLEAN_START:
machine.nozzlePosCleaning.drive.start ();
distep_NozzleBlowing:= E_BlowingWorkerStep.NOZZLE_CLEAN_WAIT;

(* ################################################# *)
E_BlowingWorkerStep.NOZZLE_CLEAN_WAIT:
IF machine.nozzlePosCleaning.state.done THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.CLEAN_START;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;	
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;	
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= E_BlowingWorkerStep.END;	
END_IF

(* ################################################# *)
E_BlowingWorkerStep.CLEAN_START:
machine.nozzlesBlowing.drive.startBlowing ();
IF machine.nozzlesBlowing.state.running THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.CLEAN_WAIT;
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= E_BlowingWorkerStep.END;	
END_IF

(* ################################################# *)
E_BlowingWorkerStep.CLEAN_WAIT:
IF machine.nozzlesBlowing.state.done THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.CLEAN_STOP;
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= E_BlowingWorkerStep.END;	
END_IF

(* ################################################# *)
E_BlowingWorkerStep.CLEAN_STOP:
machine.nozzlesBlowing.drive.stop();
distep_NozzleBlowing:= E_BlowingWorkerStep.SEALING_VALVE_CLOSE;

(* ################################################# *)
(* ################################################# *)
E_BlowingWorkerStep.SEALING_VALVE_CLOSE:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.NOZZLE_CLEAN_BACK;
END_IF

(* ################################################# *)
E_BlowingWorkerStep.NOZZLE_CLEAN_BACK:
machine.nozzlePosCleaning.drive.back ();
distep_NozzleBlowing:= E_BlowingWorkerStep.NOZZLE_CLEAN_BACK_WAIT;

(* ################################################# *)
E_BlowingWorkerStep.NOZZLE_CLEAN_BACK_WAIT:
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_NozzleBlowing:= E_BlowingWorkerStep.PASS_330;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_NozzleBlowing:= E_BlowingWorkerStep.END;
END_IF

(* ################################################# *)
E_BlowingWorkerStep.PASS_330:
distep_NozzleBlowing:= E_BlowingWorkerStep.END;

(* ################################################# *)
E_BlowingWorkerStep.END:
xMB_TankPressure_OFF:= FALSE;
xMB_BlowingAutoClean:= FALSE;
machine.sealingCleanValve.fastStop ();

xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.nozzlePosCleaning.drive.stop();

machine.nozzlesBlowing.drive.stop();
distep_NozzleBlowing:= E_BlowingWorkerStep.IDLE;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
