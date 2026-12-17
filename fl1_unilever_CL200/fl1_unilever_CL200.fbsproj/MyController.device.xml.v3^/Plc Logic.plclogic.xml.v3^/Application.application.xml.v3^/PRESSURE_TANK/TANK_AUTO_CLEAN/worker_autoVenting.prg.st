__METADATA__
{
  "v3Meta": {
    "objectGuid": "3bc05913-c07a-43cb-a4e9-f170b1b859b9",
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
PROGRAM worker_autoVenting
(*
	Purpose     : Sets auto-venting parameters from HMI and runs the filler auto-venting FB with tank, valves and nozzles; moves the nozzle cleaning collector under the nozzles and back.
	Called from : POU_Tank_Main
*)
VAR
	distep_AutoVenting			: DINT:= 0;
	TON_delay					: TON;
	inx							: INT;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBParam_TestCyclesOnlyVenting:=wMBPar_Venting.3;

machine.fillerAutoVenting.param.deltaModeStop		:= TRUE;
machine.fillerAutoVenting.param.delayStartVenting	:= 2.0;
machine.fillerAutoVenting.param.setPointSTOP		:= 177.0;	
machine.fillerAutoVenting.param.deltaLevel			:= 13.0;
machine.fillerAutoVenting.param.maxTimeWork			:= 60.0;

machine.fillerAutoVenting.param.finalrinse			:=WORD_TO_REAL(wMB_AutoVentFinalRinse)/10;
machine.fillerAutoVenting.param.testCycles			:=wMB_TestCyclesVenting;
machine.fillerAutoVenting.param.testCyclesOnly		:=xMBParam_TestCyclesOnlyVenting;
machine.fillerAutoVenting.param.cycleRepeat			:= WORD_TO_INT (wMB_AutoVentCycleRepeat);
machine.fillerAutoVenting.param.ventingDose			:= INT_TO_DWORD(20000);

machine.fillerAutoVenting.drive(
	xAlarm:= machine.state.globalAlarm, 
	draingValveOpen:= CIP_DrainValveOpen,
	param:= machine.fillerAutoVenting.param, 
	tankVolume:= machine.tankVolume,
	tankPressure:= machine.tankPressure, 
	vN_ManifoldValve:= machine.vN_ManifoldValve,
	collectorDrainValve1:= machine.vJ1_collectorDrainValve,
	collectorDrainValve2:= machine.vJ2_collectorDrainValve,
	sealingCleanValve:= machine.sealingCleanValve,
	waterRinsingValveX:=machine.vX_RinsingCollectorValve,
	waterRinsingValveY:=machine.vY_RinsingCollectorValve,
	waterRinsingValveZ:=machine.vZ_RinsingCollectorValve,
	manifoldvalveO:=machine.vO_ManifoldValve,
	manifoldvalveP:=machine.vP_ManifoldValve,
	manifoldvalveR:=machine.vR_ManifoldValve,
	manifoldvalveS:=machine.vS_ManifoldValve,
	vF_TankDrainValve:=machine.vF_TankDrainValve,
	nozzles:= fillerMachine.nozzles, 
	positionerValves:=machine.vBurkPos,
	correction:= machine.correctionValves,
	state=> machine.fillerAutoVenting.state,
	dosingModule:=fillerMachine.dosingModule,
	HSCSimFlow:=fillerMachine.HSCSimFlow,
	CIP_input:=CIP_Inputs,
	CIP_output:=CIP_Outputs);

IF machine.fillerAutoVenting.state.errDosingTime THEN
	xMBErr_DosingTimeVenting:=TRUE;
END_IF

IF machine.fillerAutoVenting.state.errNoFlow THEN
	xMBErr_NoFlowDuringVenting:=TRUE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_AutoVenting OF

(* ####################################################################################### *)
(* ################################################# *)
0: // idle: on auto venting start go 25
IF xMB_AutoVentingStart THEN
	distep_AutoVenting:= 25;
END_IF

(* ################################################# *)
25: // close sealing valve, clear position and dosing corrections, go 28
machine.sealingCleanValve.fastStop();
machine.CorrectPositions.ClearCorrection();
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzleDosing[inx].drive.clr_correction();
END_FOR
TON_delay(IN:=FALSE);
distep_AutoVenting:= 28;	

(* ################################################# *)
28: // wait 2 s, go 30
TON_delay(IN:=TRUE,PT:=T#2S);
IF TON_delay.Q THEN
	TON_delay(IN:=FALSE);
	distep_AutoVenting:= 30;	
END_IF

(* ################################################# *)
30: // init nozzle cleaning-position drive, go 40
	machine.nozzlePosCleaning.drive.init ();
	distep_AutoVenting:= 40;

(* ################################################# *)
40: // start move of nozzles to cleaning position, go 50
machine.nozzlePosCleaning.drive.start ();
distep_AutoVenting:= 50;

(* ################################################# *)
50: // wait cleaning pos, open sealing valve, go 100; abort on error/stop
IF machine.nozzlePosCleaning.state.done THEN
	machine.sealingCleanValve.fastStart();
	distep_AutoVenting:= 100;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_AutoVenting:= 1000;	
ELSIF NOT xMB_AutoVentingStart THEN //(NOT xMB_NozzlesAutoClean) THEN
	distep_AutoVenting:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoVenting:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoVenting:= 1000;	
END_IF

(* ################################################# *)
100: // start venting if nozzles at cleaning pos, wait running, go 110
IF machine.state.nozzleOnCleaningPos THEN
machine.fillerAutoVenting.drive.runVenting ();
ELSE
 	distep_AutoVenting:= 1000;	
END_IF

IF machine.fillerAutoVenting.state.runing THEN
	distep_AutoVenting:= 110;	
ELSIF (NOT xMB_AutoVentingStart) THEN
	distep_AutoVenting:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoVenting:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoVenting:= 1000;	
ELSIF (NOT  machine.state.nozzleOnCleaningPos) THEN
 	distep_AutoVenting:= 1000;	
END_IF
(* ################################################# *)
110: // wait venting done, go 120; abort on stop/e-stop/alarm/position
IF machine.fillerAutoVenting.state.done THEN
	distep_AutoVenting:= 120;	
ELSIF (NOT xMB_AutoVentingStart) THEN
	distep_AutoVenting:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoVenting:= 1000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoVenting:= 1000;	
ELSIF (NOT  machine.state.nozzleOnCleaningPos) THEN
 	distep_AutoVenting:= 1000;	
END_IF

(* ################################################# *)
120: // clear venting request flag, go 200
xMB_VentingRequest:= FALSE;
distep_AutoVenting:= 200;

(* ################################################# *)
200: machine.fillerAutoVenting.drive.stop();
machine.sealingCleanValve.fastStop ();
TON_delay(IN:=TRUE,PT:=T#2S);
machine.sealingCleanValve.fastStop ();
IF TON_delay.Q AND machine.sealingCleanValve.state.inOK THEN
	TON_delay(IN:=FALSE);
	distep_AutoVenting:= 210;
END_IF

(* ################################################# *)
210: // move nozzle cleaning device back, go 220
machine.nozzlePosCleaning.drive.back ();
distep_AutoVenting:= 220;

(* ################################################# *)
220: // wait cleaning device back, go 1000; stop drive on alarm/init loss
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_AutoVenting:= 1000;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
distep_AutoVenting:= 1000;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoVenting:= 1000;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
distep_AutoVenting:= 1000;
END_IF

(* ################################################# *)
(* ################################################# *)
1000: // end: close manifold, rinsing and drain valves, stop venting, to 0

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vX_RinsingCollectorValve.fastStop();
machine.vY_RinsingCollectorValve.fastStop();
machine.vZ_RinsingCollectorValve.fastStop();
machine.vJ1_collectorDrainValve.fastStop();
machine.vJ2_collectorDrainValve.fastStop();

xMB_AutoVentingStart:= FALSE;
machine.fillerAutoVenting.drive.stop ();
distep_AutoVenting:= 0;



END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
