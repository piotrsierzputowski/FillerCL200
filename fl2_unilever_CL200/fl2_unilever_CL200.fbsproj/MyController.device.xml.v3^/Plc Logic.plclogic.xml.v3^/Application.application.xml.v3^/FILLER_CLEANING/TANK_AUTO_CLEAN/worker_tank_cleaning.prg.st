__METADATA__
{
  "v3Meta": {
    "objectGuid": "9f117950-4f37-488e-8ff9-8efae50fb563",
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
PROGRAM worker_tank_cleaning
(*
	Purpose     : Starts/stops automatic pressure tank cleaning from HMI and sequences the tank cleaning FB with abort on e-stop or alarm.
	Called from : POU_Tank_Main
*)
VAR
	distep_TankAutoCleaning			: E_TankCleaningWorkerStep:= E_TankCleaningWorkerStep.IDLE;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_PressureTankAutoClean	:= wMBRun_Cleaning.2;
xMBStop_PressureTankAutoClean	:= wMBStop_Cleaning.2;

IF xMBRun_PressureTankAutoClean THEN
	IF (NOT xTank_Flag_RUN) AND NOT(xMB_AutoCleaning) THEN
		xMB_PressureTankAutoClean:= TRUE;
	END_IF
	xMBRun_PressureTankAutoClean:= FALSE;
	wMBRun_Cleaning.2 := FALSE;
END_IF

IF xMBStop_PressureTankAutoClean THEN
	xMB_PressureTankAutoClean:= FALSE;
	xMBStop_PressureTankAutoClean:= FALSE;
	wMBStop_Cleaning.2 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_TankAutoCleaning OF

(* ################################################# *)
E_TankCleaningWorkerStep.IDLE:
IF xMB_PressureTankAutoClean THEN
	xStopTank:= TRUE;
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.PASS_10;	
END_IF

(* ################################################# *)
E_TankCleaningWorkerStep.PASS_10:
distep_TankAutoCleaning:= E_TankCleaningWorkerStep.PASS_20;

(* ################################################# *)
E_TankCleaningWorkerStep.PASS_20:
distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CHECK_START;

(* ################################################# *)
E_TankCleaningWorkerStep.CHECK_START:
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CLEAN_START;
IF (NOT xMB_PressureTankAutoClean) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;	
ELSIF machine.state.globalAlarm THEN
 	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankCleaningWorkerStep.CLEAN_START:
machine.tankCleaning.drive.startClean();
IF machine.tankCleaning.state.running THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CLEAN_WAIT;
ELSIF (NOT xMB_PressureTankAutoClean) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankCleaningWorkerStep.CLEAN_WAIT:
IF machine.tankCleaning.state.done THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CLEAN_STOP;
ELSIF (NOT xMB_PressureTankAutoClean) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
 	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankCleaningWorkerStep.CLEAN_STOP:
machine.tankCleaning.drive.stop();
distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CHECK_TIME_REMAINING;

(* #################################################################### *)
E_TankCleaningWorkerStep.CHECK_TIME_REMAINING:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CHECK_CIP_END;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;	
END_IF

(* ################################################# *)
E_TankCleaningWorkerStep.CHECK_CIP_END:
IF CIP_Inputs.CIP_End THEN 
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.SEALING_VALVE_CLOSE;
ELSIF (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) AND  CIP_Inputs.CIP_running THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CLEAN_START;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF machine.state.globalAlarm THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;	
END_IF


(* ################################################# *)
E_TankCleaningWorkerStep.SEALING_VALVE_CLOSE:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.PASS_310;
END_IF

(* ################################################# *)
E_TankCleaningWorkerStep.PASS_310:
distep_TankAutoCleaning:= E_TankCleaningWorkerStep.CHECK_INIT;

(* ################################################# *)
E_TankCleaningWorkerStep.CHECK_INIT:
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.PASS_330;	
IF machine.state.globalAlarm THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF machine.state.initializationRunning THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
ELSIF (NOT machine.state.initializationStatus) THEN
	distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;
END_IF

(* ################################################# *)
E_TankCleaningWorkerStep.PASS_330:

distep_TankAutoCleaning:= E_TankCleaningWorkerStep.END;

(* ################################################# *)
E_TankCleaningWorkerStep.END:
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;

xMB_TankPressure_OFF:= FALSE;
xMB_PressureTankAutoClean:= FALSE;
machine.sealingCleanValve.fastStop ();

xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.tankCleaning.drive.stop ();
distep_TankAutoCleaning:= E_TankCleaningWorkerStep.IDLE;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
