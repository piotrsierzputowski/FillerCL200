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
VAR
	distep_AutoClean		: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_NozzlesAutoClean		:= R40081.3;
xMBStop_NozzlesAutoClean	:= R40082.3;

IF xMBRun_NozzlesAutoClean THEN
	IF (NOT xTank_Zn_PRACA) AND NOT(xMB_AutoCleaning) THEN
		xMB_NozzlesAutoClean:= TRUE;
	END_IF
	xMBRun_NozzlesAutoClean:= FALSE;
	R40081:= R40081 AND ( 2#1111_1111_1111_0111);
END_IF

IF xMBStop_NozzlesAutoClean THEN
	xMB_NozzlesAutoClean:= FALSE;
	xMBStop_NozzlesAutoClean:= FALSE;
	R40082:= R40082 AND ( 2#1111_1111_1111_0111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_AutoClean OF

(* ####################################################################################### *)
(* ################################################# *)
0:
IF xMB_NozzlesAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_AutoClean:= 10;	
END_IF

(* ################################################# *)
10:
machine.nozzlePosCleaning.drive.init ();
distep_AutoClean:= 20;

(* ################################################# *)
20:
machine.nozzlePosCleaning.drive.start ();
distep_AutoClean:= 30;

(* ################################################# *)
30:
IF machine.nozzlePosCleaning.state.done THEN
	machine.sealingCleanValve.fastStart();
	distep_AutoClean:= 100;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_AutoClean:= 1000;	
ELSIF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoClean:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoClean:= 1000;	
END_IF

(* ################################################# *)
100:
machine.nozzlesCleaning.drive.startClean();
IF machine.nozzlesCleaning.state.running THEN
	distep_AutoClean:= 110;
ELSIF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoClean:= 1000;	
END_IF

(* ################################################# *)
110:
IF machine.nozzlesCleaning.state.done THEN
	distep_AutoClean:= 120;
ELSIF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoClean:= 1000;	
END_IF

(* ################################################# *)
120:
machine.nozzlesCleaning.drive.stop();
distep_AutoClean:= 300;

(* #################################################################### *)
300:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	distep_AutoClean:= 301;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_AutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_AutoClean:= 1000;	
END_IF

(* ################################################# *)
301:
IF CIP_Inputs.CIP_End THEN 
	distep_AutoClean:= 305;
ELSIF (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) AND  CIP_Inputs.CIP_running THEN
	distep_AutoClean:= 100;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_AutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_AutoClean:= 1000;	
END_IF

(* ################################################# *)
305:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	distep_AutoClean:= 310;
END_IF

(* ################################################# *)
310:
machine.nozzlePosCleaning.drive.back ();
distep_AutoClean:= 320;

(* ################################################# *)
320:
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_AutoClean:= 330;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoClean:= 1000;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoClean:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoClean:= 1000;
END_IF

(* ################################################# *)
330:
//machine.tray.fastStart ();
distep_AutoClean:= 1000;

(* ################################################# *)
1000:

CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;


xMB_TankPressure_OFF:= FALSE;
xMB_NozzlesAutoClean:= FALSE;
machine.sealingCleanValve.fastStop ();

xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.nozzlesCleaning.drive.stop();
distep_AutoClean:= 0;

END_CASE;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
