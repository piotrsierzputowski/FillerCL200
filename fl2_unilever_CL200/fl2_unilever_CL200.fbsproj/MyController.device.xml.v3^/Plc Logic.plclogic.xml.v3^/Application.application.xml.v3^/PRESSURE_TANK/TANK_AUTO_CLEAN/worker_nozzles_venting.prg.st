__METADATA__
{
  "v3Meta": {
    "objectGuid": "2c72d7ac-1215-4ae8-9384-f30f92468d5e",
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
PROGRAM worker_nozzles_venting
(*
	Purpose     : Runs nozzle auto-venting: moves nozzles to cleaning position, triggers nozzle auto-clean, then returns and resets cleaning valves.
	Called from : POU_Tank_Main
*)
VAR
	distep_AutoVenting			: DINT:= 0;	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_AutoVenting OF

(* ####################################################################################### *)
(* ################################################# *)
0: // idle: on nozzles auto venting request go 10
IF xMB_NozzlesAutoVenting THEN
	distep_AutoVenting:= 10;	
END_IF

(* ################################################# *)
10: // init nozzle cleaning-position drive, go 20
machine.nozzlePosCleaning.drive.init ();
distep_AutoVenting:= 20;

(* ################################################# *)
20: // start move of nozzles to cleaning position, go 30
machine.nozzlePosCleaning.drive.start ();
distep_AutoVenting:= 30;

(* ################################################# *)
30: // wait cleaning pos go 50; error/e-stop go 5000; cancel go 2000
IF machine.nozzlePosCleaning.state.done THEN
	distep_AutoVenting:= 50;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_AutoVenting:= 5000;	
ELSIF (NOT xMB_NozzlesAutoVenting) THEN
	distep_AutoVenting:= 2000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoVenting:= 5000;	
END_IF


(* ################################################# *)
50: // request nozzles auto clean, go 60
xMB_NozzlesAutoClean:= TRUE;
distep_AutoVenting:= 60;


(* ################################################# *)
60: // wait nozzles auto clean finished, go 70 (no step 70 defined)
IF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoVenting:= 70;
ELSIF (NOT xMB_NozzlesAutoVenting) THEN
	distep_AutoVenting:= 1000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoVenting:= 5000;	
END_IF





(* #################################################################### *)
1000: // end: clear auto clean/venting flags, close sealing/K/H/F valves
xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_NozzlesAutoVenting		:= FALSE;
machine.sealingCleanValve.fastStop ();

machine.vK_cleaningValve.fastStop ();
machine.vH_sprayBollsValve.fastStop	();
machine.vF_TankDrainValve.fastStop ();
distep_AutoVenting:= 0;

(* #################################################################### *)
(* ################################################# *)
2000: // cancel: init nozzle cleaning-position drive, go 2010
machine.nozzlePosCleaning.drive.init ();
distep_AutoVenting:= 2010;

(* ################################################# *)
2010: // move nozzle cleaning device back, go 2020
machine.nozzlePosCleaning.drive.back ();
distep_AutoVenting:= 2020;

(* ################################################# *)
2020: // wait cleaning device back, go 2040; on alarm stop drive, go 5000
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_AutoVenting:= 2040;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoVenting:= 5000;
END_IF

(* ################################################# *)
2040: // start tray (fast start), go 2050
machine.tray.fastStart ();
distep_AutoVenting:= 2050;


(* ################################################# *)
2050: // go to end (1000)
distep_AutoVenting:= 1000;




(* ################################################# *)
5000: // error: clear auto clean/venting flags, close K/H/F valves, to 0
xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_NozzlesAutoVenting		:= FALSE;

machine.vK_cleaningValve.fastStop ();

machine.vH_sprayBollsValve.fastStop	();
machine.vF_TankDrainValve.fastStop ();
distep_AutoVenting:= 0;


END_CASE
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
