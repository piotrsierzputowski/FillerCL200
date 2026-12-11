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
VAR
	distep_EmptyingTankAutoClean	: DINT:= 0;
	stoptankDelay					: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_EmptyingTankAutoClean	:= R40081.0;
xMBStop_EmptyingTankAutoClean	:= R40082.0;

IF xMBRun_EmptyingTankAutoClean THEN
	IF (NOT xMB_AutoVentingStart) AND (NOT xMB_AutoCleaning) AND NOT (xMB_OilFlush) AND (NOT ETH_OtherFL_ClnVentActive) THEN
		xMB_EmptyingTankAutoClean:= TRUE;
	END_IF
	xMBRun_EmptyingTankAutoClean:= FALSE;
	R40081:= R40081 AND ( 2#1111_1111_1111_1110);
END_IF

IF xMBStop_EmptyingTankAutoClean THEN
	xMB_EmptyingTankAutoClean:= FALSE;
	xMBStop_EmptyingTankAutoClean:= FALSE;
	R40082:= R40082 AND ( 2#1111_1111_1111_1110);
END_IF

//stoptankDelay(IN:=xMB_StopTankEmptying, PT:=T#5S);
//IF stoptankDelay.Q THEN
//	xMB_StopTankEmptying:=FALSE;
//END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_EmptyingTankAutoClean OF

(* ################################################# *)
0:
IF xMB_EmptyingTankAutoClean THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_EmptyingTankAutoClean:= 10;	
END_IF

(* ################################################# *)
10:
machine.nozzlePosCleaning.drive.init ();
distep_EmptyingTankAutoClean:= 20;

(* ################################################# *)
20:
machine.nozzlePosCleaning.drive.start ();
distep_EmptyingTankAutoClean:= 30;

(* ################################################# *)
30:
IF machine.nozzlePosCleaning.state.done THEN
	machine.sealingCleanValve.fastStart ();
	distep_EmptyingTankAutoClean:= 100;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_EmptyingTankAutoClean:= 1000;	
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
100:
machine.tankEmpting.drive.startEmptying ();
IF machine.tankEmpting.state.running THEN
	distep_EmptyingTankAutoClean:= 110;
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
110:
IF machine.tankEmpting.state.done THEN
	distep_EmptyingTankAutoClean:= 120;
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
120:
machine.tankEmpting.drive.stop();
distep_EmptyingTankAutoClean:= 300;

(* ################################################# *)
300:
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	stoptankDelay(IN:=FALSE);
	distep_EmptyingTankAutoClean:= 305;
END_IF

(* ################################################# *)
305:
stoptankDelay(IN:= TRUE, PT:= REAL_TO_TIME(WORD_TO_REAL(wMB_TankClean_AFterEmptyingTankTime)*1000));
IF stoptankDelay.Q THEN
	distep_EmptyingTankAutoClean:= 310;
ELSIF (NOT xMB_EmptyingTankAutoClean) THEN
	distep_EmptyingTankAutoClean:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_EmptyingTankAutoClean:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_EmptyingTankAutoClean:= 1000;	
END_IF

(* ################################################# *)
310:
machine.nozzlePosCleaning.drive.back ();
distep_EmptyingTankAutoClean:= 320;

(* ################################################# *)
320:
IF machine.nozzlePosCleaning.state.doneBack THEN
	machine.sealingCleanValve.fastStop ();
	distep_EmptyingTankAutoClean:= 330;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_EmptyingTankAutoClean:= 1000;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_EmptyingTankAutoClean:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_EmptyingTankAutoClean:= 1000;
END_IF

(* ################################################# *)
330:
//machine.tray.fastStart ();
distep_EmptyingTankAutoClean:= 1000;

(* ################################################# *)
1000:

CIP_Outputs.CIP_purge_request:=FALSE;

xMB_TankPressure_OFF:= FALSE;
xMB_EmptyingTankAutoClean:= FALSE;
machine.sealingCleanValve.fastStop ();
	
xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.nozzlePosCleaning.drive.stop();
machine.sealingCleanValve.fastStop();
machine.tankEmpting.drive.stop ();
distep_EmptyingTankAutoClean:= 0;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
