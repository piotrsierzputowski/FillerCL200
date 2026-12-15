__METADATA__
{
  "v3Meta": {
    "objectGuid": "d5a362f3-03f3-4707-8ed5-1af28035c641",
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
PROGRAM WORK_TST_DOSING
(*
	Purpose     : Runs a dosing test cycle from HMI, optionally with buffer tank pump, and sets dosing, no-liquid and drip tray errors on failure.
	Called from : WORK_ALL
*)
VAR
	TON_WaitForEZ_IN_ON: TON;
	TON_WaitForFlowMeterSTART: TON;
	g_b_CycleDozON: BOOL;
	
	aww: INT;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################## *)
(* ################################################################################################################## *)
(* ################################################ *)
CASE distep_WorkDosingTestMode OF

(* ################################################ *)
0:
IF  xMBPar_FillerON AND 
	(machine.state.manualMode OR (NOT machine.state.active)) AND xMB_FillerTestCycleRunning THEN
	distep_WorkDosingTestMode:= 100;
ELSIF xMB_FillerTestCycleRunning AND (machine.state.active OR (NOT machine.state.initializationStatus) OR (NOT xMBPar_FillerON)) THEN
	distep_WorkDosingTestMode:= 10;
END_IF

(* ################################################ *)
10:
xMB_FillerTestCycleRunning:= FALSE;
distep_WorkDosingTestMode:= 0;

(* ################################################ *)
100:
fillerMachine.dosingModule.drive.init ();
IF xMBPar_DosingON  THEN
 	fillerMachine.dosingModule.drive.runModule ();
	IF xMB_ExtPump_ON THEN
		machine.TankBuffer.drive.runWork ();	
	END_IF
END_IF
machine.tray.fastStop ();
distep_WorkDosingTestMode:= 105;

(* ################################################ *)
105:
IF xMBPar_DosingON  THEN
	fillerMachine.dosingModule.drive.runModule ();	
END_IF
distep_WorkDosingTestMode:= 110;

(* ###################################### *)
110:
fillerMachine.dosingModule.drive.start ();
distep_WorkDosingTestMode:= 120;

(* ###################################### *)
120:
IF fillerMachine.dosingModule.state.done THEN
	distep_WorkDosingTestMode:= 130;
ELSIF fillerMachine.dosingModule.state.error THEN
	distep_WorkDosingTestMode:= 2000;	
ELSIF (NOT xMB_FillerTestCycleRunning) THEN
	fillerMachine.dosingModule.drive.stop ();
	distep_WorkDosingTestMode:= 1000;
ELSIF xMBErr_FAULT THEN
	fillerMachine.dosingModule.drive.stop ();
	distep_WorkDosingTestMode:= 1000;
END_IF

(* ###################################### *)
130:
distep_WorkDosingTestMode:= 1000;


(* ################################################################################################################## *)
(* ###################################### *)
1000:
(* End of dosing *)
xMB_FillerTestCycleRunning:= FALSE;
IF xMB_PumpStartStop THEN
	fillerMachine.dosingModule.drive.stop ();
	fillerMachine.dosingModule.drive.init ();	
END_IF
machine.TankBuffer.drive.stop ();
distep_WorkDosingTestMode:= 0;


(* ################################################################################################################## *)
(* ###################################### *)
2000:
(* Dosing error *)
IF fillerMachine.dosingModule.state.err_DosingCycle THEN
	aww:= 10;
	xMBErr_ModDoz_Err:= TRUE;
END_IF
IF fillerMachine.dosingModule.state.err_DosingModule THEN
	aww:= 20;	
	xMBErr_ModDoz_NOT_Rdy:= TRUE;	
END_IF
IF fillerMachine.dosingModule.state.err_DryState THEN
	aww:= 30;	
	xMBErr_NoLiquid:= TRUE;
END_IF
IF fillerMachine.dosingModule.state.err_Tray THEN
	xMBErr_DripTray:= TRUE;
END_IF

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();
xMB_FillerTestCycleRunning:= FALSE;
machine.TankBuffer.drive.stop ();
distep_WorkDosingTestMode:= 2010;

(* ###################################### *)
2010:
xMB_FillerTestCycleRunning:= FALSE;
IF (NOT xMBErr_FAULT)  THEN
	fillerMachine.dosingModule.drive.init ();
	fillerMachine.dosingModule.drive.stopModule ();
	distep_WorkDosingTestMode:= 0;
END_IF


END_CASE
(* ################################################################################################################## *)
