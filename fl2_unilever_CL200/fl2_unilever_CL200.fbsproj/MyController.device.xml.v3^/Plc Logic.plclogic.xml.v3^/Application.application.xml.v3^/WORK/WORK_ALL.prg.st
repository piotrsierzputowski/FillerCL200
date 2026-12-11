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
VAR
	g_INT_Temp_Pos_Wyl: INT;

	g_INT_Temp_Pos_Wyl_Min: INT;

	TON_WaitForFlowMeterSTART: TON;

	TON_WaitForEZ_IN_ON: TON;
	g_TIME_ActEndCycle: TIME;
	TON_WaitForStopTrn: TON;
	TON_WaitForEndDosingCycle: TON;
	g_b_Zn_AWARIA_Occured: BOOL;

	timFinishCycle: TIME;
	TON_WaitForZakrZ5_OFF: TON;
	g_TIME_WyjazdPAX: TIME;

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
xZn_FLEX_WORK:= xOut_FlexStart OR xOut_FlexFastStart;

(* ############################################################################################################## *)
WORK_TST_DOZ ();
WORK_AUTO_FILLER_TEST ();
(* ############################################################################################################## *)

(* ############################################################################################################## *)
g_b_Door_Close:= xIn_CS40_FronDoorL AND xIn_CS40_FronDoorR AND xIn_CS40_RearDoorL AND 
					xIn_CS40_PlatineDoor;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF (NOT machine.state.active) AND (NOT xOut_FlexStart) AND machine.state.stoping THEN
	machine.state.stoping:= FALSE;
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
(* ###################################### *)
IF xMBErr_AWARIA  THEN
	WORK_ERR();
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###################################### *)
CASE distep_Work_ALL OF

(* ###################################### *)
0:
IF (machine.state.active OR machine.state.transparentMode) AND machine.state.initializationStatus AND machine.safetyStatus.fillerRDY THEN
	machine.center.fastStop ();
	distep_Work_ALL:= 10;
END_IF

(* ###################################### *)
10:
distep_Work_ALL:= 100;

(* ######################################################################################### *)
(* ###################################### *)
100:
(* Check filler is on ? *)
IF xMBPar_FillerON  THEN
	IF xMBPar_DosingON AND xMB_ExtPompa_ON THEN 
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
200:
distep_Work_ALL:= 400;

(* ######################################################################################### *)
(* ######################################################################################### *)
(* ###################################### *)
400:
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
500:
TON_FinishCycle (IN:=FALSE , PT:=  , Q=> , ET=> );
IF (NOT TON_FinishCycle.Q) THEN
	timFinishCycle:= T#1S + timMaxTimeNozzleCycle;
	distep_Work_ALL:= 510;
END_IF

(* ###################################### *)
510:
(* Stopping *)
TON_FinishCycle (IN:=TRUE , PT:= timFinishCycle , Q=> , ET=> g_TIME_ActEndCycle );

IF TON_FinishCycle.Q THEN
	TON_FinishCycle (IN:=FALSE );
	distep_Work_ALL:= 520;
ELSIF (NOT fillerMachine.fillerModule.state.runing) AND (NOT machine.state.startDosing) THEN
	distep_Work_ALL:= 520;
ELSIF fillerMachine.fillerModule.state.runing AND (NOT fillerMachine.fillerModule.state.tankLevel) AND (NOT machine.state.startDosing) THEN
	distep_Work_ALL:= 520;
ELSIF CHECK_POSITION(machine.MovePos_Nozzle.state.actPos, fillerMachine.fillerModule.param.NozzlesPos_Wait, 10, FALSE) AND
		CHECK_POSITION(machine.MovePos_C1.state.actPos, fillerMachine.fillerModule.param.CentrPos_Wait, 10, FALSE) THEN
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
520:
distep_Work_ALL:= 530;

(* ################################################ *)
530:
TON_WaitForEndDosingCycle (IN:=FALSE , PT:= , Q=> , ET=> );
TON_WaitForCycleEnd	 (IN:=FALSE , PT:= , Q=> , ET=> );

IF (NOT TON_WaitForEndDosingCycle.Q) THEN
	distep_Work_ALL:= 540;
END_IF

(* ################################################ *)
540:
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
600:
TON_WaitForEndDosingCycle (IN:=FALSE , PT:= , Q=> , ET=> );
xOut_FlexStart:= FALSE;
xOut_FlexFastStart:= FALSE;
xOut_Work:= FALSE;

machine.TankBuffer.drive.stop ();
//machine.center.fastStop ();

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();
g_b_Zn_AWARIA_Occured:= FALSE;
distep_Work_ALL:= 610;

(* ################################################ *)
610:
machine.state.stoping:= FALSE;
machine.state.active:= FALSE;
distep_Work_ALL:= 0;


(* ######################################################################################################## *)
(* ######################################################################################################## *)
(* ######################################################################################################## *)
(* ################################################ *)
(* Praca bez nalewania *)
1000:
xOut_FlexStart:= TRUE;
xOut_FlexFastStart:= FALSE;
xOut_Work:= TRUE;

distep_Work_ALL:= 1010;

(* ################################################ *)
1010:
IF machine.state.stoping OR ((NOT machine.state.active) AND (NOT machine.state.transparentMode)) THEN
		xOut_FlexStart:= FALSE;
		xOut_FlexFastStart:= FALSE;
		xOut_Work:= FALSE;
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
2000:
machine.TankBuffer.drive.stop ();

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();
g_b_Zn_SuchoBiegDisable:= FALSE;
WORK_ERR();
WORK_RST_FIRST();
distep_Work_ALL:= 2010;

(* ################################################ *)
2010:
distep_Work_ALL:= 2020;

(* ################################################ *)
2020:
IF (NOT machine.state.globalAlarm) THEN
	distep_Work_ALL:= 0;
END_IF

(* ##################################################################################### *)
(* ##################################################################################### *)

(* ################################################ *)
2500:
machine.TankBuffer.drive.stop ();
fillerMachine.dosingModule.drive.stop ();

g_b_Zn_SuchoBiegDisable:= FALSE;
(* Blad wylewek - dojazd na pozycje 0 nieudany  *)
xMBErr_NozzleAxis:= TRUE;
WORK_ERR();
distep_Work_ALL:= 2510;


(* ################################################ *)
2510:
WORK_ERR();
distep_Work_ALL:= 2520;

(* ################################################ *)
2520:
IF (NOT xMBErr_AWARIA) THEN
	distep_Work_ALL:= 0;
END_IF


(* ##################################################################################### *)
(* ##################################################################################### *)

(* ################################################ *)
3000:
machine.TankBuffer.drive.stop ();

fillerMachine.dosingModule.drive.stop ();
fillerMachine.dosingModule.drive.stopModule ();

g_b_Zn_SuchoBiegDisable:= FALSE;
WORK_ERR();
IF (NOT machine.state.globalAlarm) THEN
	distep_Work_ALL:= 0;
END_IF

(* ################################################ *)

END_CASE

(* ################################################################################### *)
(* ################################################################################### *)
(* ################################################################################### *)
