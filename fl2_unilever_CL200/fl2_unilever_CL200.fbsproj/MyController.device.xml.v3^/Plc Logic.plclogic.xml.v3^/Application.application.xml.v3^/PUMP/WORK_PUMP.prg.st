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
VAR
	g_b_Zn_Pompa_START_Temp: BOOL;
	R_TRIG_SetZnPompaPraca: R_TRIG;
	R_TRIG_SetFirstStartPompa: R_TRIG;
	g_b_Zn_MediumLevelOK: BOOL;

	iTankStopRefill1		: INT;
	iTankStopRefill2		: INT;
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
xMBRun_Pompa_PAUZA	:= R40055.4;
xMBRun_Pompa_PRACA	:= R40055.5;
xMBStop_Pompa_PAUZA	:= R40056.4;
xMBStop_Pompa_PRACA	:= R40056.5;

(* ######################################################################################################### *)
g_b_Zn_MediumLevelOK:=  machine.TankBuffer.state.tankLowLevel;

(* ######################################################################################################### *)
(* ######################################################################################################### *)
xMB_Pompa_PAUZA:= machine.TankBuffer.state.tankRunPause;
xMB_Pompa_PRACA:= machine.TankBuffer.state.tankRunWork;

(* ######################################################################################################### *)
IF xMBRun_Pompa_PAUZA THEN
	xMBRun_Pompa_PAUZA:= FALSE;
	machine.TankBuffer.drive.runPause ();
	machine.tankVolume.drive.runWork ();
	R40055:= R40055 AND ( 2#1111_1111_1110_1111);
END_IF
(* ###############################################*)
IF xMBStop_Pompa_PAUZA THEN
	xMBStop_Pompa_PAUZA:= FALSE;
	machine.TankBuffer.drive.stop ();
	machine.tankVolume.drive.stopRefill ();
	iTankStopRefill1:= iTankStopRefill1 + 1;
	R40056:= R40056 AND ( 2#1111_1111_1110_1111);
END_IF

(* ######################################################################################################### *)
IF xMBRun_Pompa_PRACA THEN
	xMBRun_Pompa_PRACA:= FALSE;
	machine.TankBuffer.drive.runWork ();
	machine.tankVolume.drive.runWork ();
	
	R40055:= R40055 AND ( 2#1111_1111_1101_1111);
END_IF
(* ###############################################*)
IF xMBStop_Pompa_PRACA THEN
	xMBStop_Pompa_PRACA:= FALSE;
	machine.TankBuffer.drive.stop ();
	machine.tankVolume.drive.stopRefill ();
	iTankStopRefill2:= iTankStopRefill2 + 1;
	R40056:= R40056 AND ( 2#1111_1111_1101_1111);
END_IF
(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ###############################################################################################################################################*)
(* ###############################################################################################################################################*)
