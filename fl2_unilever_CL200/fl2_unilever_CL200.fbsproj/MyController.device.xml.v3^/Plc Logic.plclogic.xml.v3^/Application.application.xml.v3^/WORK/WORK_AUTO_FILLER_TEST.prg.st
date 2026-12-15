__METADATA__
{
  "v3Meta": {
    "objectGuid": "68d9d470-c312-4b40-8ef1-b720381e0810",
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
PROGRAM WORK_AUTO_FILLER_TEST
(*
	Purpose     : Runs a single test cycle of the filler module from HMI when the machine is initialized and not in automatic production.
	Called from : WORK_ALL
*)
VAR
	distep_WorkAutoFillerTest: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################## *)

(* ################################################################################################################## *)
(* ################################################ *)
CASE distep_WorkAutoFillerTest OF

(* ################################################ *)
0:
IF machine.state.initializationStatus AND xMBPar_FillerON AND 
	(machine.state.manualMode OR (NOT machine.state.active)) AND xMB_AutoFillerTest THEN
	distep_WorkAutoFillerTest:= 100;
ELSIF xMB_AutoFillerTest AND (machine.state.active OR (NOT machine.state.initializationStatus) OR (NOT xMBPar_FillerON)) THEN
	xMB_AutoFillerTest:= FALSE;
END_IF

(* ################################################ *)
100:
fillerMachine.fillerModule.drive.init ();
distep_WorkAutoFillerTest:= 110;

(* ################################################ *)
110:
fillerMachine.fillerModule.drive.start ();
distep_WorkAutoFillerTest:= 120;

(* ################################################ *)
120:
IF fillerMachine.fillerModule.state.done THEN
	distep_WorkAutoFillerTest:= 130;	
ELSIF fillerMachine.fillerModule.state.error THEN
	distep_WorkAutoFillerTest:= 500;
ELSIF machine.state.globalAlarm THEN
	fillerMachine.fillerModule.drive.stop ();
	distep_WorkAutoFillerTest:= 500;
ELSIF (NOT machine.state.initializationStatus) THEN
	fillerMachine.fillerModule.drive.stop ();
	distep_WorkAutoFillerTest:= 500;	
END_IF

(* ################################################ *)
130:
machine.state.startDosing:= FALSE;
xMB_AutoFillerTest:= FALSE;
distep_WorkAutoFillerTest:= 0;


(* ################################################ *)
500:
xMB_AutoFillerTest:= FALSE;
IF (NOT machine.state.globalAlarm) THEN
	fillerMachine.fillerModule.drive.init ();	
	distep_WorkAutoFillerTest:= 0;
END_IF

END_CASE

(* ################################################################################################################## *)
(* ################################################################################################################## *)
