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
VAR
	distep_NozzleBlowing		: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_BlowingAutoClean		:= R40081.4;
xMBStop_BlowingAutoClean	:= R40082.4;

IF xMBRun_BlowingAutoClean THEN
	IF (NOT xTank_Zn_PRACA) AND NOT(xMB_AutoCleaning) THEN
		xMB_BlowingAutoClean:= TRUE;
	END_IF
	xMBRun_BlowingAutoClean:= FALSE;
	R40081:= R40081 AND ( 2#1111_1111_1110_1111);
END_IF

IF xMBStop_BlowingAutoClean THEN
	xMB_BlowingAutoClean:= FALSE;
	xMBStop_BlowingAutoClean:= FALSE;
	R40082:= R40082 AND ( 2#1111_1111_1110_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_NozzleBlowing OF

(* ################################################# *)
0:
IF xMB_BlowingAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_NozzleBlowing:= 10;	
END_IF

(* ################################################# *)
10:
machine.nozzlePosCleaning.drive.init ();
distep_NozzleBlowing:= 20;

(* ################################################# *)
20:
machine.nozzlePosCleaning.drive.start ();
distep_NozzleBlowing:= 30;

(* ################################################# *)
30:
IF machine.nozzlePosCleaning.state.done THEN
	distep_NozzleBlowing:= 100;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_NozzleBlowing:= 1000;	
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= 1000;	
END_IF

(* ################################################# *)
100:
machine.nozzlesBlowing.drive.startBlowing ();
IF machine.nozzlesBlowing.state.running THEN
	distep_NozzleBlowing:= 110;
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= 1000;	
END_IF

(* ################################################# *)
110:
IF machine.nozzlesBlowing.state.done THEN
	distep_NozzleBlowing:= 120;
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= 1000;	
END_IF

(* ################################################# *)
120:
machine.nozzlesBlowing.drive.stop();
distep_NozzleBlowing:= 300;//200;

(* ################################################# *)
(*200:
machine.pumpBlowing.drive.startBlowing ();
IF machine.pumpBlowing.state.running THEN
	distep_NozzleBlowing:= 210;
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= 1000;	
END_IF

(* ################################################# *)
210:
IF machine.pumpBlowing.state.done THEN
	distep_NozzleBlowing:= 300;
ELSIF (NOT xMB_BlowingAutoClean) THEN
	distep_NozzleBlowing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_NozzleBlowing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_NozzleBlowing:= 1000;	
END_IF
*)
(* ################################################# *)
300:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	distep_NozzleBlowing:= 310;
END_IF

(* ################################################# *)
310:
machine.nozzlePosCleaning.drive.back ();
distep_NozzleBlowing:= 320;

(* ################################################# *)
320:
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_NozzleBlowing:= 330;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_NozzleBlowing:= 1000;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_NozzleBlowing:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_NozzleBlowing:= 1000;
END_IF

(* ################################################# *)
330:
//machine.tray.fastStart ();
distep_NozzleBlowing:= 1000;

(* ################################################# *)
1000:
xMB_TankPressure_OFF:= FALSE;
xMB_BlowingAutoClean:= FALSE;
machine.sealingCleanValve.fastStop ();

xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.nozzlePosCleaning.drive.stop();

machine.nozzlesBlowing.drive.stop();
distep_NozzleBlowing:= 0;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
