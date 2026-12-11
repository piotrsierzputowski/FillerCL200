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
VAR
	distep_ConnectonTankAutoClean : DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_ConnectionTankAutoClean	:= R40081.1;
xMBStop_ConnectionTankAutoClean	:= R40082.1;

IF xMBRun_ConnectionTankAutoClean THEN
	IF NOT(xTank_Zn_PRACA) AND NOT(xMB_AutoCleaning) THEN
		xMB_ConnectionTankAutoClean := TRUE;
	END_IF
	xMBRun_ConnectionTankAutoClean := FALSE;
	R40081:= R40081 AND ( 2#1111_1111_1111_1101);
END_IF

IF xMBStop_ConnectionTankAutoClean THEN
	xMB_ConnectionTankAutoClean := FALSE;
	xMBStop_ConnectionTankAutoClean := FALSE;
	R40082:= R40082 AND ( 2#1111_1111_1111_1101);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_ConnectonTankAutoClean OF

(* ################################################# *)
0:
IF xMB_ConnectionTankAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_ConnectonTankAutoClean:= 10;
END_IF

(* ################################################# *)
10:
//machine.nozzlePosCleaning.drive.init ();
distep_ConnectonTankAutoClean:= 20;

(* ################################################# *)
20:
//machine.nozzlePosCleaning.drive.start ();
distep_ConnectonTankAutoClean:= 30;

(* ################################################# *)
30:
//IF machine.nozzlePosCleaning.state.done THEN
	distep_ConnectonTankAutoClean:= 100;
//ELSIF machine.nozzlePosCleaning.state.error THEN
//	distep_ConnectonTankAutoClean:= 1000;	
IF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_ConnectonTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
100:
machine.connectionCleaning.drive.startClean ();
IF machine.connectionCleaning.state.running THEN
	distep_ConnectonTankAutoClean:= 110;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_ConnectonTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
110:
IF machine.connectionCleaning.state.done THEN
	distep_ConnectonTankAutoClean:= 120;	
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_ConnectonTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
120:
machine.connectionCleaning.drive.stop();
distep_ConnectonTankAutoClean:= 300;

(* #################################################################### *)
300:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	distep_ConnectonTankAutoClean:= 301;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_ConnectonTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
301:
IF CIP_Inputs.CIP_End THEN 
	distep_ConnectonTankAutoClean:= 310;
ELSIF (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) AND  CIP_Inputs.CIP_running THEN
	distep_ConnectonTankAutoClean:= 100;
ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_ConnectonTankAutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_ConnectonTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
310:
//machine.nozzlePosCleaning.drive.back ();
distep_ConnectonTankAutoClean:= 320;

(* ################################################# *)
320:
//IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_ConnectonTankAutoClean:= 330;	
IF machine.state.globalAlarm THEN
//	machine.nozzlePosCleaning.drive.stop ();
	distep_ConnectonTankAutoClean:= 1000;
ELSIF machine.state.initializationRunning THEN
//	machine.nozzlePosCleaning.drive.stop ();
	distep_ConnectonTankAutoClean:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
//	machine.nozzlePosCleaning.drive.stop ();
	distep_ConnectonTankAutoClean:= 1000;
END_IF

(* ################################################# *)
330:
//machine.tray.fastStart ();
distep_ConnectonTankAutoClean:= 1000;

(* ################################################# *)
1000:
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;

xMB_TankPressure_OFF:= FALSE;
xMB_ConnectionTankAutoClean:= FALSE;

xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.nozzlePosCleaning.drive.stop();

machine.connectionCleaning.drive.stop();
distep_ConnectonTankAutoClean:= 0;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
