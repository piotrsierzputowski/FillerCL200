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
PROGRAM WORK_TST_DOZ
VAR
	TON_WaitForEZ_IN_ON: TON;
	TON_WaitForFlowMeterSTART: TON;
	TON_WaitForRynienka_OFF: TON;
	g_b_DOZ_Trwa: BOOL;
	g_b_CycleDozON: BOOL;
	TON_CzasCykluDoz: TON;
	g_b_CycleDozKoniec: BOOL;
	
	aww: INT;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################## *)
(* ################################################################################################################## *)
(* ################################################ *)
CASE distep_WorkTrybTestowyDozow OF

(* ################################################ *)
0:
IF  xMBPar_FillerON AND 
	(machine.state.manualMode OR (NOT machine.state.active)) AND xMB_FillerTestCycleRunning THEN
	distep_WorkTrybTestowyDozow:= 100;
ELSIF xMB_FillerTestCycleRunning AND (machine.state.active OR (NOT machine.state.initializationStatus) OR (NOT xMBPar_FillerON)) THEN
	distep_WorkTrybTestowyDozow:= 10;
END_IF

(* ################################################ *)
10:
xMB_FillerTestCycleRunning:= FALSE;
distep_WorkTrybTestowyDozow:= 0;

(* ################################################ *)
100:
//machine.xMB_FillerTestCycleRunning.fastStart ();
fillerMachine.dosingModule.drive.init ();
IF xMBPar_DosingON  THEN
 	fillerMachine.dosingModule.drive.runModule ();
	IF xMB_ExtPompa_ON THEN
		machine.TankBuffer.drive.runWork ();	
	END_IF
END_IF
machine.tray.fastStop ();
distep_WorkTrybTestowyDozow:= 105;

(* ################################################ *)
105:
IF xMBPar_DosingON  THEN
	fillerMachine.dosingModule.drive.runModule ();	
END_IF
distep_WorkTrybTestowyDozow:= 110;

(* ###################################### *)
110:
fillerMachine.dosingModule.drive.start ();
distep_WorkTrybTestowyDozow:= 120;

(* ###################################### *)
120:
//fillerMachine.dosingModule.drive.start ();
IF fillerMachine.dosingModule.state.done THEN
	distep_WorkTrybTestowyDozow:= 130;
ELSIF fillerMachine.dosingModule.state.error THEN
	distep_WorkTrybTestowyDozow:= 2000;	
ELSIF (NOT xMB_FillerTestCycleRunning) THEN
	fillerMachine.dosingModule.drive.stop ();
	distep_WorkTrybTestowyDozow:= 1000;
ELSIF xMBErr_AWARIA THEN
	fillerMachine.dosingModule.drive.stop ();
	distep_WorkTrybTestowyDozow:= 1000;
END_IF

(* ###################################### *)
130:
//machine.xMB_FillerTestCycleRunning.faststop();
distep_WorkTrybTestowyDozow:= 1000;


(* ################################################################################################################## *)
(* ###################################### *)
1000:
(* Koniec dozowania *)
xMB_FillerTestCycleRunning:= FALSE;
IF xMB_PompaStartStop THEN
	fillerMachine.dosingModule.drive.stop ();
	fillerMachine.dosingModule.drive.init ();	
END_IF
machine.TankBuffer.drive.stop ();
distep_WorkTrybTestowyDozow:= 0;


(* ################################################################################################################## *)
(* ###################################### *)
2000:
(* Error  dozowania *)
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
	xMBErr_Brak_Plynu:= TRUE;
END_IF
IF fillerMachine.dosingModule.state.err_Tray THEN
	xMBErr_Rynienka:= TRUE;
END_IF

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();
xMB_FillerTestCycleRunning:= FALSE;
machine.TankBuffer.drive.stop ();
distep_WorkTrybTestowyDozow:= 2010;

(* ###################################### *)
2010:
xMB_FillerTestCycleRunning:= FALSE;
IF (NOT xMBErr_AWARIA)  THEN
	fillerMachine.dosingModule.drive.init ();
	fillerMachine.dosingModule.drive.stopModule ();
	distep_WorkTrybTestowyDozow:= 0;
END_IF


END_CASE
(* ################################################################################################################## *)
