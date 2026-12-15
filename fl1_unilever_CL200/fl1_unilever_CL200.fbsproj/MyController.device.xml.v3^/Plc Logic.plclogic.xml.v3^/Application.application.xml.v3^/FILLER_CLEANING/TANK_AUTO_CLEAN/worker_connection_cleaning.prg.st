__METADATA__
{
  "v3Meta": {
    "objectGuid": "f15442e8-5009-497f-a588-450056eaeba8",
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
PROGRAM worker_connection_cleaning
(*
	Purpose     : Starts/stops automatic connection (product line) cleaning from HMI and sequences it with abort on e-stop or alarm.
	Called from : POU_Tank_Main
*)
VAR
	distep_ConnectonTankAutoClean : E_ConnectionWorkerStep:= E_ConnectionWorkerStep.IDLE;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ConnectionTankAutoClean	:= wMBRun_Cleaning.1;
xMBStop_ConnectionTankAutoClean	:= wMBStop_Cleaning.1;

IF xMBRun_ConnectionTankAutoClean THEN
	IF NOT(xTank_Flag_RUN) AND NOT(xMB_AutoCleaning) THEN
		xMB_ConnectionTankAutoClean := TRUE;
	END_IF
	xMBRun_ConnectionTankAutoClean := FALSE;
	wMBRun_Cleaning.1 := FALSE;
END_IF

IF xMBStop_ConnectionTankAutoClean THEN
	xMB_ConnectionTankAutoClean := FALSE;
	xMBStop_ConnectionTankAutoClean := FALSE;
	wMBStop_Cleaning.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_ConnectonTankAutoClean OF

(* ################################################# *)
E_ConnectionWorkerStep.IDLE:
IF xMB_ConnectionTankAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.PASS_10;
END_IF

(* ################################################# *)
E_ConnectionWorkerStep.PASS_10:
distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.PASS_20;

(* ################################################# *)
E_ConnectionWorkerStep.PASS_20:
distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CHECK_START;

(* ################################################# *)
E_ConnectionWorkerStep.CHECK_START:
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CLEAN_START;
IF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;	
ELSIF machine.state.globalAlarm THEN
 	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;	
END_IF

(* ################################################# *)
E_ConnectionWorkerStep.CLEAN_START:
machine.connectionCleaning.drive.startClean ();
IF machine.connectionCleaning.state.running THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CLEAN_WAIT;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;	
END_IF

(* ################################################# *)
E_ConnectionWorkerStep.CLEAN_WAIT:
IF machine.connectionCleaning.state.done THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CLEAN_STOP;	
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;	
END_IF

(* ################################################# *)
E_ConnectionWorkerStep.CLEAN_STOP:
machine.connectionCleaning.drive.stop();
distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CHECK_TIME_REMAINING;

(* #################################################################### *)
E_ConnectionWorkerStep.CHECK_TIME_REMAINING:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CHECK_CIP_END;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;	
END_IF

(* ################################################# *)
E_ConnectionWorkerStep.CHECK_CIP_END:
IF CIP_Inputs.CIP_End THEN 
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.PASS_310;
ELSIF (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) AND  CIP_Inputs.CIP_running THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CLEAN_START;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;	
END_IF

(* ################################################# *)
E_ConnectionWorkerStep.PASS_310:
distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.CHECK_INIT;

(* ################################################# *)
E_ConnectionWorkerStep.CHECK_INIT:
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.PASS_330;	
IF machine.state.globalAlarm THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF machine.state.initializationRunning THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
ELSIF (NOT machine.state.initializationStatus) THEN
	distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;
END_IF

(* ################################################# *)
E_ConnectionWorkerStep.PASS_330:
distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.END;

(* ################################################# *)
E_ConnectionWorkerStep.END:
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;

xMB_TankPressure_OFF:= FALSE;
xMB_ConnectionTankAutoClean:= FALSE;

xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.nozzlePosCleaning.drive.stop();

machine.connectionCleaning.drive.stop();
distep_ConnectonTankAutoClean:= E_ConnectionWorkerStep.IDLE;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
