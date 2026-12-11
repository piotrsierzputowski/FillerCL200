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
VAR
	distep_TankAutoCleaning			: DINT:= 0;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_PressureTankAutoClean	:= R40081.2;
xMBStop_PressureTankAutoClean	:= R40082.2;

IF xMBRun_PressureTankAutoClean THEN
	IF (NOT xTank_Zn_PRACA) AND NOT(xMB_AutoCleaning) THEN
		xMB_PressureTankAutoClean:= TRUE;
	END_IF
	xMBRun_PressureTankAutoClean:= FALSE;
	R40081:= R40081 AND ( 2#1111_1111_1111_1011);
END_IF

IF xMBStop_PressureTankAutoClean THEN
	xMB_PressureTankAutoClean:= FALSE;
	xMBStop_PressureTankAutoClean:= FALSE;
	R40082:= R40082 AND ( 2#1111_1111_1111_1011);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_TankAutoCleaning OF

(* ################################################# *)
0:
IF xMB_PressureTankAutoClean THEN
	xStopTank:= TRUE;
	distep_TankAutoCleaning:= 10;	
END_IF

(* ################################################# *)
10:
//machine.nozzlePosCleaning.drive.init ();
distep_TankAutoCleaning:= 20;

(* ################################################# *)
20:
//machine.nozzlePosCleaning.drive.start ();
distep_TankAutoCleaning:= 30;

(* ################################################# *)
30:
//IF machine.nozzlePosCleaning.state.done THEN
	distep_TankAutoCleaning:= 100;
//ELSIF machine.nozzlePosCleaning.state.error THEN
//	distep_TankAutoCleaning:= 1000;	
IF (NOT xMB_PressureTankAutoClean) THEN
	distep_TankAutoCleaning:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_TankAutoCleaning:= 1000;	
END_IF

(* ################################################# *)
100:
machine.tankCleaning.drive.startClean();
IF machine.tankCleaning.state.running THEN
	distep_TankAutoCleaning:= 110;
ELSIF (NOT xMB_PressureTankAutoClean) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_TankAutoCleaning:= 1000;	
END_IF

(* ################################################# *)
110:
IF machine.tankCleaning.state.done THEN
	distep_TankAutoCleaning:= 120;
ELSIF (NOT xMB_PressureTankAutoClean) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_TankAutoCleaning:= 1000;	
END_IF

(* ################################################# *)
120:
machine.tankCleaning.drive.stop();
distep_TankAutoCleaning:= 300;

(* #################################################################### *)
300:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	distep_TankAutoCleaning:= 301;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_TankAutoCleaning:= 1000;	
END_IF

(* ################################################# *)
301:
IF CIP_Inputs.CIP_End THEN 
	distep_TankAutoCleaning:= 305;
ELSIF (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) AND  CIP_Inputs.CIP_running THEN
	distep_TankAutoCleaning:= 100;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_TankAutoCleaning:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_TankAutoCleaning:= 1000;	
END_IF


(* ################################################# *)
305:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	distep_TankAutoCleaning:= 310;
END_IF

(* ################################################# *)
310:
//machine.nozzlePosCleaning.drive.back ();
distep_TankAutoCleaning:= 320;

(* ################################################# *)
320:
//IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_TankAutoCleaning:= 330;	
IF machine.state.globalAlarm THEN
//	machine.nozzlePosCleaning.drive.stop ();
	distep_TankAutoCleaning:= 1000;
ELSIF machine.state.initializationRunning THEN
//	machine.nozzlePosCleaning.drive.stop ();
	distep_TankAutoCleaning:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
//	machine.nozzlePosCleaning.drive.stop ();
	distep_TankAutoCleaning:= 1000;
END_IF

(* ################################################# *)
330:

//machine.tray.fastStart ();
distep_TankAutoCleaning:= 1000;

(* ################################################# *)
1000:
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;

xMB_TankPressure_OFF:= FALSE;
xMB_PressureTankAutoClean:= FALSE;
machine.sealingCleanValve.fastStop ();

xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

//machine.nozzlePosCleaning.drive.stop();

machine.tankCleaning.drive.stop ();
distep_TankAutoCleaning:= 0;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
