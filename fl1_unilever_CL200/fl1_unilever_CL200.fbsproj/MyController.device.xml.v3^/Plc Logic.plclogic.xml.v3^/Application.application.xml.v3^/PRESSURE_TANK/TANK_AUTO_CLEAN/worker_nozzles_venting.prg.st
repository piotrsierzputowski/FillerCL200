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
VAR
	distep_AutoVenting			: DINT:= 0;	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*xMBRun_NozzlesAutoClean		:= R40081.3;
xMBStop_NozzlesAutoClean	:= R40082.3;

IF xMBRun_NozzlesAutoClean THEN
	xMB_NozzlesAutoVenting:= TRUE;
	xMBRun_NozzlesAutoClean:= FALSE;
	R40081:= R40081 AND ( 2#1111_1111_1111_0111);
END_IF

IF xMBStop_NozzlesAutoClean THEN
	xMB_NozzlesAutoVenting:= FALSE;
	xMBStop_NozzlesAutoClean:= FALSE;
	R40082:= R40082 AND ( 2#1111_1111_1111_0111);
END_IF
*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ################################################# *)
CASE distep_AutoVenting OF

(* ####################################################################################### *)
(* ################################################# *)
0:
IF xMB_NozzlesAutoVenting THEN
	distep_AutoVenting:= 10;	
END_IF

(* ################################################# *)
10:
machine.nozzlePosCleaning.drive.init ();
distep_AutoVenting:= 20;

(* ################################################# *)
20:
machine.nozzlePosCleaning.drive.start ();
distep_AutoVenting:= 30;

(* ################################################# *)
30:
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
50:
xMB_NozzlesAutoClean:= TRUE;
distep_AutoVenting:= 60;


(* ################################################# *)
60:
IF (NOT xMB_NozzlesAutoClean) THEN
	distep_AutoVenting:= 70;
ELSIF (NOT xMB_NozzlesAutoVenting) THEN
	distep_AutoVenting:= 1000;	
(*ELSIF (NOT xMB_In_DS_CipActive) THEN
	distep_AutoCleaning:= 1000;	*)
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoVenting:= 5000;	
END_IF





(* #################################################################### *)
1000:
xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_NozzlesAutoVenting		:= FALSE;
machine.sealingCleanValve.fastStop ();

machine.productFeedingValve.fastStop ();
machine.vK_cleaningValve.fastStop ();
machine.vH_sprayBollsValve.fastStop	();
machine.vF_TankDrainValve.fastStop ();
distep_AutoVenting:= 0;

(* #################################################################### *)
(* ################################################# *)
2000:
machine.nozzlePosCleaning.drive.init ();
distep_AutoVenting:= 2010;

(* ################################################# *)
2010:
machine.nozzlePosCleaning.drive.back ();
distep_AutoVenting:= 2020;

(* ################################################# *)
2020:
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_AutoVenting:= 2040;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoVenting:= 5000;
END_IF

(* ################################################# *)
2040:
machine.tray.fastStart ();
distep_AutoVenting:= 2050;


(* ################################################# *)
2050:
distep_AutoVenting:= 1000;




(* ################################################# *)
5000:
xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_NozzlesAutoVenting		:= FALSE;

machine.productFeedingValve.fastStop ();
machine.vK_cleaningValve.fastStop ();

machine.vH_sprayBollsValve.fastStop	();
machine.vF_TankDrainValve.fastStop ();
distep_AutoVenting:= 0;


END_CASE
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
