__METADATA__
{
  "v3Meta": {
    "objectGuid": "6f118ebd-6164-4a1f-b4ce-e6b883996f1d",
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
PROGRAM WORK_ALL
(*
	Purpose     : Runs the automatic filler work sequence: starts buffer tank and dosing, handles stopping, cycle end and safety faults.
	Called from : POU_Main
*)
VAR


	TON_WaitForFlowMeterSTART: TON;

	TON_WaitForEZ_IN_ON: TON;
	g_TIME_ActEndCycle: TIME;
	TON_WaitForStopTrn: TON;
	TON_WaitForEndDosingCycle: TON;
	g_b_Flag_FAULT_Occured: BOOL;

	timFinishCycle: TIME;

	TON_PulseDV: TON;
	
	TON_WaitForVacum: TON;
	g_b_Door_Close: BOOL;
	
	xTestConveyor: BOOL;
	distepSorterConveyors	: DINT:= 0;
	
	
	TON_DelayConveyorStop: TON;
	
	distep_InConv1		: DINT:= 0;
	distep_InConv2		: DINT:= 0;
	distep_BackConv		: DINT:= 0;
	
	TON_DelayInConv2Stop: TON;
	TON_DelayBackConvStop: TON;
	
	TON_WaitForCycleEnd: TON;
	TON_DelayInConv1Stop: TON;
END_VAR
__IMPLEMENTATION__
(* #################################################################################################################################################### *)
(* #################################################################################################################################################### *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
xFlag_FLEX_WORK:= machine.io.out.FlexStart OR machine.io.out.FlexFastStart;

(* ############################################################################################################## *)
WORK_TST_DOSING ();
WORK_AUTO_FILLER_TEST ();
(* ############################################################################################################## *)

(* ############################################################################################################## *)
g_b_Door_Close:= machine.io.in.CS40_FronDoorL AND machine.io.in.CS40_FronDoorR AND machine.io.in.CS40_RearDoorL AND 
					machine.io.in.CS40_PlatineDoor;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF (NOT machine.state.active) AND (NOT machine.io.out.FlexStart) AND machine.state.stoping THEN
	machine.state.stoping:= FALSE;
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
(* ###################################### *)
IF xMBErr_FAULT  THEN
	WORK_ERR();
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
CASE distep_Work_ALL OF

(* ###################################### *)
0: // Idle: wait machine active, initialised and filler ready, go to 10
IF (machine.state.active OR machine.state.transparentMode) AND machine.state.initializationStatus AND machine.safetyStatus.fillerRDY THEN
	machine.center.fastStop ();
	distep_Work_ALL:= 10;
END_IF

(* ###################################### *)
10: // Pass-through, go to 100
distep_Work_ALL:= 100;

(* ######################################################################################### *)
(* ###################################### *)
100: // Filler on: start buffer tank and dosing module, 200; else 1000
(* Check filler is on ? *)
IF xMBPar_FillerON  THEN
	IF xMBPar_DosingON AND xMB_ExtPump_ON THEN 
		machine.TankBuffer.drive.runWork ();
		fillerMachine.dosingModule.drive.runModule ();
	END_IF
	distep_Work_ALL:= 200;
ELSE
	machine.TankBuffer.drive.stop ();
	fillerMachine.dosingModule.drive.stop ();
	distep_Work_ALL:= 1000;
END_IF

(* ######################################################################################### *)
(* ######################################################################################### *)
(* ###################################### *)
200: // Pass-through, go to 400
distep_Work_ALL:= 400;

(* ######################################################################################### *)
(* ######################################################################################### *)
(* ###################################### *)
400: // Production: open input valve; stop->500, not ready/E-stop->2000
IF machine.state.transparentMode THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;	
	machine.state.doneDosing:= TRUE;
END_IF
IF xMBPar_DosingON THEN
	machine.inputValve.fastStart ();	
END_IF
IF machine.state.stoping OR ((NOT machine.state.active) AND (NOT machine.state.transparentMode)) THEN
	distep_Work_ALL:= 500;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_Work_ALL:= 2000;
ELSIF (NOT machine.safetyStatus.estopComplete) THEN
	xMBErr_EMRG_STOP:= TRUE;
	distep_Work_ALL:= 2000;
END_IF


(* ######################################################################################### *)
(* ######################################################################################### *)
(* ###################################### *)
500: // Reset finish-cycle timer, set finish time, go to 510
TON_FinishCycle (IN:=FALSE , PT:=  , Q=> , ET=> );
IF (NOT TON_FinishCycle.Q) THEN
	timFinishCycle:= T#1S + timMaxTimeNozzleCycle;
	distep_Work_ALL:= 510;
END_IF

(* ###################################### *)
510: // Stopping: wait cycle end, nozzles at wait pos or timeout, then 520
(* Stopping *)
TON_FinishCycle (IN:=TRUE , PT:= timFinishCycle , Q=> , ET=> g_TIME_ActEndCycle );

IF TON_FinishCycle.Q THEN
	TON_FinishCycle (IN:=FALSE );
	distep_Work_ALL:= 520;
ELSIF (NOT fillerMachine.fillerModule.state.runing) AND (NOT machine.state.startDosing) THEN
	distep_Work_ALL:= 520;
ELSIF fillerMachine.fillerModule.state.runing AND (NOT fillerMachine.fillerModule.state.tankLevel) AND (NOT machine.state.startDosing) THEN
	distep_Work_ALL:= 520;
ELSIF CHECK_POSITION(machine.MovePos_Nozzle.state.actPos, fillerMachine.fillerModule.param.NozzlesPos_Wait, 10, FALSE) THEN
	distep_Work_ALL:= 520;	
ELSIF machine.state.globalAlarm THEN
	distep_Work_ALL:= 520;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	WORK_RST_FIRST();
	distep_Work_ALL:= 2000;
ELSIF (NOT machine.safetyStatus.estopComplete) THEN
	xMBErr_EMRG_STOP:= TRUE;
	WORK_RST_FIRST();
	distep_Work_ALL:= 2000;
END_IF

(* ################################################ *)
520: // Pass-through, go to 530
distep_Work_ALL:= 530;

(* ################################################ *)
530: // Reset end-of-dosing timers, go to 540
TON_WaitForEndDosingCycle (IN:=FALSE , PT:= , Q=> , ET=> );
TON_WaitForCycleEnd	 (IN:=FALSE , PT:= , Q=> , ET=> );

IF (NOT TON_WaitForEndDosingCycle.Q) THEN
	distep_Work_ALL:= 540;
END_IF

(* ################################################ *)
540: // Wait 1 s for dosing cycle end, then 600; not ready/alarm -> 2000
IF machine.state.transparentMode THEN
	machine.state.startDosing:= FALSE;	
	machine.state.runningDosing:= FALSE;	
	machine.state.doneDosing:= TRUE;
END_IF

TON_WaitForEndDosingCycle (IN:=TRUE , PT:= T#1S , Q=> , ET=> );
IF (NOT machine.state.active) AND (NOT machine.state.globalAlarm) THEN
	distep_Work_ALL:= 600;
ELSIF TON_WaitForEndDosingCycle.Q AND (NOT machine.state.startDosing)  AND (NOT machine.state.transparentMode) THEN
	distep_Work_ALL:= 600;
ELSIF (NOT  fillerMachine.fillerModule.state.runing) AND (NOT fillerMachine.fillerModule.state.tankLevel) THEN
	distep_Work_ALL:= 600;
ELSIF TON_WaitForEndDosingCycle.Q  AND machine.state.transparentMode THEN
	distep_Work_ALL:= 600;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_Work_ALL:= 2000;
ELSIF (NOT machine.safetyStatus.estopComplete) THEN
	xMBErr_EMRG_STOP:= TRUE;
	distep_Work_ALL:= 2000;
ELSIF machine.state.globalAlarm THEN
	distep_Work_ALL:= 2000;
END_IF


(* ################################################ *)
600: // Stop flex outputs, buffer tank and dosing module, go to 610
TON_WaitForEndDosingCycle (IN:=FALSE , PT:= , Q=> , ET=> );
machine.io.out.FlexStart:= FALSE;
machine.io.out.FlexFastStart:= FALSE;
machine.io.out.Work:= FALSE;

machine.TankBuffer.drive.stop ();

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();
g_b_Flag_FAULT_Occured:= FALSE;
distep_Work_ALL:= 610;

(* ################################################ *)
610: // Clear stopping and active flags, return to 0
machine.state.stoping:= FALSE;
machine.state.active:= FALSE;
distep_Work_ALL:= 0;


(* ######################################################################################################## *)
(* ######################################################################################################## *)
(* ######################################################################################################## *)
(* ################################################ *)
(* Run without filling *)
1000: // Run without filling: set flex start and work outputs, go to 1010
machine.io.out.FlexStart:= TRUE;
machine.io.out.FlexFastStart:= FALSE;
machine.io.out.Work:= TRUE;

distep_Work_ALL:= 1010;

(* ################################################ *)
1010: // Wait for stop -> 600; not ready, E-stop or alarm -> 2000
IF machine.state.stoping OR ((NOT machine.state.active) AND (NOT machine.state.transparentMode)) THEN
		machine.io.out.FlexStart:= FALSE;
		machine.io.out.FlexFastStart:= FALSE;
		machine.io.out.Work:= FALSE;
		distep_Work_ALL:= 600;
ELSIF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_Work_ALL:= 2000;
ELSIF (NOT machine.safetyStatus.estopComplete) THEN
	xMBErr_EMRG_STOP:= TRUE;
	distep_Work_ALL:= 2000;
ELSIF machine.state.globalAlarm THEN
	distep_Work_ALL:= 2000;
END_IF

(* ##################################################################################### *)
(* ##################################################################################### *)
(* ##################################################################################### *)

(* ################################################ *)
2000: // Error: stop buffer tank and dosing module, run error/reset, 2010
machine.TankBuffer.drive.stop ();

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();
g_b_Flag_DryRunDisable:= FALSE;
WORK_ERR();
WORK_RST_FIRST();
distep_Work_ALL:= 2010;

(* ################################################ *)
2010: // Pass-through, go to 2020
distep_Work_ALL:= 2020;

(* ################################################ *)
2020: // Wait for global alarm cleared, then return to 0
IF (NOT machine.state.globalAlarm) THEN
	distep_Work_ALL:= 0;
END_IF

(* ##################################################################################### *)
(* ##################################################################################### *)

(* ################################################ *)
2500: // Nozzle axis error: stop tank and dosing, set error, go to 2510
machine.TankBuffer.drive.stop ();
fillerMachine.dosingModule.drive.stop ();

g_b_Flag_DryRunDisable:= FALSE;
(* Nozzle error - move to position 0 failed  *)
xMBErr_NozzleAxis:= TRUE;
WORK_ERR();
distep_Work_ALL:= 2510;


(* ################################################ *)
2510: // Run work error handling, go to 2520
WORK_ERR();
distep_Work_ALL:= 2520;

(* ################################################ *)
2520: // Wait for fault cleared, then return to 0
IF (NOT xMBErr_FAULT) THEN
	distep_Work_ALL:= 0;
END_IF


(* ##################################################################################### *)
(* ##################################################################################### *)

(* ################################################ *)
3000: // Stop tank and dosing module, run error; return to 0 when no alarm
machine.TankBuffer.drive.stop ();

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();

g_b_Flag_DryRunDisable:= FALSE;
WORK_ERR();
IF (NOT machine.state.globalAlarm) THEN
	distep_Work_ALL:= 0;
END_IF

(* ################################################ *)

END_CASE

(* ################################################################################### *)
(* ################################################################################### *)
(* ################################################################################### *)
