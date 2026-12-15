__METADATA__
{
  "v3Meta": {
    "objectGuid": "ae008196-a7c2-4648-81ad-3b8117385313",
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
PROGRAM WORK_PUMP
(*
	Purpose     : Handles HMI commands to run, pause or stop buffer tank refilling (product pump).
	Called from : POU_Main
*)
VAR
	g_b_Flag_MediumLevelOK: BOOL;

	iTankStopRefill1		: INT;
	iTankStopRefill2		: INT;
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
xMBRun_Pump_PAUSE	:= wMBRun_Manual.4;
xMBRun_Pump_RUN	:= wMBRun_Manual.5;
xMBStop_Pump_PAUSE	:= wMBStop_Manual.4;
xMBStop_Pump_RUN	:= wMBStop_Manual.5;

(* ######################################################################################################### *)
g_b_Flag_MediumLevelOK:=  machine.TankBuffer.state.tankLowLevel;

(* ######################################################################################################### *)
(* ######################################################################################################### *)
xMB_Pump_PAUSE:= machine.TankBuffer.state.tankRunPause;
xMB_Pump_RUN:= machine.TankBuffer.state.tankRunWork;

(* ######################################################################################################### *)
IF xMBRun_Pump_PAUSE THEN
	xMBRun_Pump_PAUSE:= FALSE;
	machine.TankBuffer.drive.runPause ();
	machine.tankVolume.drive.runWork ();
	wMBRun_Manual.4 := FALSE;
END_IF
(* ###############################################*)
IF xMBStop_Pump_PAUSE THEN
	xMBStop_Pump_PAUSE:= FALSE;
	machine.TankBuffer.drive.stop ();
	machine.tankVolume.drive.stopRefill ();
	iTankStopRefill1:= iTankStopRefill1 + 1;
	wMBStop_Manual.4 := FALSE;
END_IF

(* ######################################################################################################### *)
IF xMBRun_Pump_RUN THEN
	xMBRun_Pump_RUN:= FALSE;
	machine.TankBuffer.drive.runWork ();
	machine.tankVolume.drive.runWork ();
	
	wMBRun_Manual.5 := FALSE;
END_IF
(* ###############################################*)
IF xMBStop_Pump_RUN THEN
	xMBStop_Pump_RUN:= FALSE;
	machine.TankBuffer.drive.stop ();
	machine.tankVolume.drive.stopRefill ();
	iTankStopRefill2:= iTankStopRefill2 + 1;
	wMBStop_Manual.5 := FALSE;
END_IF
(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ###############################################################################################################################################*)
(* ###############################################################################################################################################*)
