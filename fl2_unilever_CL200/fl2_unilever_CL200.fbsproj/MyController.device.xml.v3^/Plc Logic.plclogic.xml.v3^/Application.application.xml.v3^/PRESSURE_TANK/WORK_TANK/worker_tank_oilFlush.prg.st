__METADATA__
{
  "v3Meta": {
    "objectGuid": "3216cba4-ac0c-48df-bf5b-22bf1cdb27d1",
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
PROGRAM worker_tank_oilFlush
(*
	Purpose     : Sequences the oil flush: nozzle cleaning position, blowing, oil flushing with CIP and return, with abort on alarm.
	Called from : POU_Tank_Main
*)
VAR
	distep_oilFlushing	: DINT:= 0;
	stoptankDelay					: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_OilFlush	:= wMBRun_Cleaning.6;
xMBStop_OilFlush	:= wMBStop_Cleaning.6;

IF xMBRun_OilFlush THEN
	IF (NOT xMB_AutoVentingStart) AND (NOT xMB_AutoCleaning) AND (NOT xMB_EmptyingTankAutoClean) AND (NOT ETH_FL2ToFL1_ClnVentActive) AND machine.packML_u2.state.workState.idle THEN
		xMB_OilFlush:= TRUE;
	END_IF
	xMBRun_OilFlush:= FALSE;
	wMBRun_Cleaning.6 := FALSE;
END_IF

IF xMBStop_OilFlush THEN
	xMB_OilFlush:= FALSE;
	xMBStop_OilFlush:= FALSE;
	wMBStop_Cleaning.6 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_oilFlushing OF

(* ################################################# *)
0: // idle: on oil flush request stop tank, clear pressure-off flag, go 10
IF xMB_OilFlush THEN
	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	distep_oilFlushing:= 10;	
END_IF

(* ################################################# *)
10: // init nozzle cleaning-position drive, go 20
machine.nozzlePosCleaning.drive.init ();
distep_oilFlushing:= 20;

(* ################################################# *)
20: // start move of nozzles to cleaning position, go 30
machine.nozzlePosCleaning.drive.start ();
distep_oilFlushing:= 30;

(* ################################################# *)
30: // wait cleaning pos, open sealing valve; go 100 (blow) or 200 (hold)
IF machine.nozzlePosCleaning.state.done THEN
	machine.sealingCleanValve.fastStart ();
		IF NOT machine.oilFlushing.state.holdingPhase THEN
			distep_oilFlushing:= 100;
		ELSE
			distep_oilFlushing:= 200;
		END_IF	
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_oilFlushing:= 1000;	
ELSIF (NOT xMB_OilFlush) THEN
	distep_oilFlushing:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_oilFlushing:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_oilFlushing:= 1000;	
END_IF

(* ################################################# *)
100: //BLOWING
machine.nozzlesBlowing.drive.startBlowing();
IF machine.nozzlesBlowing.state.running THEN
	distep_oilFlushing:= 120;
ELSIF (NOT xMB_OilFlush) THEN
	distep_oilFlushing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_oilFlushing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_oilFlushing:= 1000;	
END_IF

(* ################################################# *)
120: // wait nozzle blowing running, go 120; abort on stop/e-stop/alarm
IF machine.nozzlesBlowing.state.done THEN
	distep_oilFlushing:= 130;	
ELSIF (NOT xMB_OilFlush) THEN
	distep_oilFlushing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_oilFlushing:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_oilFlushing:= 1000;	
END_IF

(* ################################################# *)
130: // wait nozzle blowing done, go 130; abort on stop/e-stop/alarm
machine.nozzlesBlowing.drive.stop();
distep_oilFlushing:= 200;

IF (NOT xMB_OilFlush) THEN
	distep_oilFlushing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_oilFlushing:= 1000;
ELSIF machine.state.globalAlarm THEN
	distep_oilFlushing:= 1000;	
END_IF

(* ################################################# *)
200: // start oil flush, wait running then go 210; abort on stop/alarm
machine.oilFlushing.drive.runOilFlush ();
IF machine.oilFlushing.state.runing THEN
	distep_oilFlushing:= 210;
ELSIF (NOT xMB_OilFlush) THEN
	distep_oilFlushing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_oilFlushing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_oilFlushing:= 1000;	
END_IF

(* ################################################# *)
210: // wait oil flush done, go 220; abort on stop/e-stop/alarm
IF machine.oilFlushing.state.done THEN
	distep_oilFlushing:= 220;
ELSIF (NOT xMB_OilFlush) THEN
	distep_oilFlushing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_oilFlushing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_oilFlushing:= 1000;	
END_IF

(* ################################################# *)
220: // stop oil flush drive, go 300
machine.oilFlushing.drive.stop();
distep_oilFlushing:= 300;

(* ################################################# *)
300: // close sealing clean valve, wait feedback, reset delay timer, go 305
machine.sealingCleanValve.fastStop ();
IF machine.sealingCleanValve.state.inOK THEN
	stoptankDelay(IN:=FALSE);
	distep_oilFlushing:= 305;
END_IF

(* ################################################# *)
305: // wait tank-clean after-emptying delay (HMI), go 310; abort on stop
stoptankDelay(IN:= TRUE, PT:= REAL_TO_TIME(WORD_TO_REAL(wMB_TankClean_AFterEmptyingTankTime)*1000));
IF stoptankDelay.Q THEN
	distep_oilFlushing:= 310;
ELSIF (NOT xMB_OilFlush) THEN
	distep_oilFlushing:= 1000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_oilFlushing:= 1000;
ELSIF machine.state.globalAlarm THEN
 	distep_oilFlushing:= 1000;	
END_IF

(* ################################################# *)
310: // move nozzle cleaning device back, go 320
machine.nozzlePosCleaning.drive.back ();
distep_oilFlushing:= 320;

(* ################################################# *)
320: // wait cleaning device back, close sealing valve, go 330; abort alarm
IF machine.nozzlePosCleaning.state.doneBack THEN
	machine.sealingCleanValve.fastStop ();
	distep_oilFlushing:= 330;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_oilFlushing:= 1000;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_oilFlushing:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_oilFlushing:= 1000;
END_IF

(* ################################################# *)
330: // sequence finished, go to end (1000)
distep_oilFlushing:= 1000;

(* ################################################# *)
1000: // end: reset CIP flags, close valves, stop drives, pressure PLC min

CIP_Outputs.CIP_purge_request:=FALSE;
CIP_Outputs.CIP_OilFlush_Completed:=FALSE;
CIP_Outputs.CIP_Ready_for_OilFlush:=FALSE;

xMB_TankPressure_OFF:= FALSE;
xMB_OilFlush:= FALSE;
machine.sealingCleanValve.fastStop ();
	
xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMin_AdjValvePressureControlBuffertank);

machine.nozzlePosCleaning.drive.stop();
machine.sealingCleanValve.fastStop();
machine.oilFlushing.drive.stop ();
machine.nozzlesBlowing.drive.stop();
distep_oilFlushing:= 0;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.oilFlushing.param.flushDose		:= wMB_OilFlush_Volume*100;
machine.oilFlushing.param.holdingTime	:= wMB_HoldOilFlushTime;//minutes

machine.oilFlushing.drive(
	tankVolume:=machine.tankVolume,
	sealingCleanValve:=machine.sealingCleanValve,
	dosingModule:=fillerMachine.dosingModule,
	xAlarm:= xMBErr_FAULT OR xTank_MBErr_FAULT,
	param:= machine.oilFlushing.param, 
	vT_CIPValve:=machine.vT_CIPValve,
	vH_Sprayball:= machine.vH_sprayBollsValve,
	vI_Sprayball:= machine.vI_sprayBollsValve,
	vN_ManifoldValve:=machine.vN_ManifoldValve,
	collectorDrainValve1:= machine.vJ1_collectorDrainValve,
	collectorDrainValve2:= machine.vJ2_collectorDrainValve,
	positionerValves:=machine.vBurkPos,
	HSCSimFlow:=fillerMachine.HSCSimFlow,
	tankPressure:= machine.tankPressure,
	nozzles:= fillerMachine.nozzles, 
	CIP_input:=CIP_Inputs,
	CIP_output:=CIP_Outputs,
	state=> machine.oilFlushing.state);
	
IF machine.oilFlushing.state.err_flushing_timeout THEN
	xMBErr_OilFlushingTmeOut:=TRUE;
END_IF
