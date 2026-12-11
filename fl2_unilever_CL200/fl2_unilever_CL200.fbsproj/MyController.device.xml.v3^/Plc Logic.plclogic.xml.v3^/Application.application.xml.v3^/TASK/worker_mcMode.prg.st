__METADATA__
{
  "v3Meta": {
    "objectGuid": "85d84d0a-077c-4630-93a5-0d51c5bd8c1b",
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
PROGRAM worker_mcMode
VAR
	distep_Work_mcMode	: DINT:= 0;
	jx : INT;
	
	fbTimerStarved					: TON;
	fbTimerBlocked					: TON;
	
	xEnStarved 				: BOOL;
	xEnBlocked				: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
CASE distep_Work_mcMode OF
	
	
(* ########################################### *)
0:
IF  machine.state.active AND (NOT machine.state.globalAlarm) AND (NOT xMBSt_FillerDemoMode) AND machine.packML_u2.state.workMode.auto THEN
	IF machine.state.pickPlaceMCInterface THEN
		distep_Work_mcMode:= 10;
	ELSE
		distep_Work_mcMode:= 500;
	END_IF
END_IF


(* ########################################### *)
10:
IF (NOT machine.state.readyForFilling) AND machine.center.state.out THEN
	machine.center.fastStop ();	
END_IF


fbTimerStarved(IN:= xEnStarved, PT:= T#500S, Q=> , ET=> );
fbTimerBlocked(IN:= xEnBlocked, PT:= T#500S, Q=> , ET=> );

IF (NOT machine.state.readyForFilling) THEN
	xEnBlocked:= TRUE;	
END_IF

IF machine.state.readyForFilling THEN
	IF ((NOT machine.tankVolume.state.tankPressureOK) AND xMBPar_DosingON) OR ((NOT machine.tankVolume.state.tankLowLevel) AND xMBPar_DosingON) THEN
		xEnStarved:= TRUE;	
	END_IF
END_IF

IF machine.state.readyForFilling THEN
	machine.state.endFilling:= FALSE;
	machine.state.startFilling:= TRUE;
	IF xEnBlocked THEN
		machine.state.blockedTime:= machine.state.blockedTime + TIME_TO_REAL (fbTimerBlocked.ET);
		xEnBlocked:= FALSE;
	END_IF
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= 40;
ELSIF machine.state.globalAlarm OR xMBSt_FillerDemoMode THEN
	IF xEnBlocked THEN
		machine.state.blockedTime:= machine.state.blockedTime + TIME_TO_REAL (fbTimerBlocked.ET);
		xEnBlocked:= FALSE;
	END_IF
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= 5000;
ELSIF NOT machine.packML_u2.state.workMode.auto THEN
	distep_Work_mcMode:= 5000;
END_IF
(*
IF machine.state.readyForPickPlace THEN
	machine.state.pickPlaceDone:= FALSE;
	distep_Work_mcMode:= 20;
ELSIF machine.state.globalAlarm OR xMBSt_FillerDemoMode THEN
	distep_Work_mcMode:= 5000; 	
END_IF
*)

(* ########################################### *)
20:
//machine.state.pickPlaceRuning:= TRUE;
distep_Work_mcMode:= 40;

(* ########################################### *)
40:
machine.state.runningDosing:= FALSE;	
machine.state.doneDosing:= FALSE;
machine.state.startDosing:= TRUE;
distep_Work_mcMode:= 50;

(* ########################################### *)
50:
machine.state.runningDosing:= FALSE;
fbTimerStarved(IN:= FALSE, PT:= T#500S, Q=> , ET=> );
distep_Work_mcMode:= 60;

(* ########################################### *)
60:
fbTimerStarved(IN:= xEnStarved, PT:= T#500S, Q=> , ET=> );

IF machine.state.readyForFilling THEN
	IF ((NOT machine.tankVolume.state.tankPressureOK) AND xMBPar_DosingON) OR ((NOT machine.tankVolume.state.tankLowLevel) AND xMBPar_DosingON) THEN
		xEnStarved:= TRUE;	
	END_IF
END_IF


IF machine.state.doneDosing THEN
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= 70;
(*ELSIF (NOT machine.state.startDosing) AND machine.state.active AND  THEN
	distep_Work_mcMode:= 70;*)
(*ELSIF (NOT machine.state.readyForFilling) THEN
	distep_Work_mcMode:= 70;*)
ELSIF (NOT machine.state.active) THEN
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= 5000; 	
ELSIF machine.state.globalAlarm OR xMBSt_FillerDemoMode THEN
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= 5000; 	
END_IF
(*IF machine.state.doneDosing THEN
	distep_Work_mcMode:= 70;
ELSIF (NOT machine.state.startDosing) THEN
	distep_Work_mcMode:= 70;	
ELSIF machine.state.globalAlarm OR xMBSt_FillerDemoMode THEN
	distep_Work_mcMode:= 5000; 	
END_IF*)


(* ########################################### *)
70:
FOR jx:= 1 TO 32 DO
	IF fl_ProductOk[jx] THEN
		machine.state.fillerToMC_SDI_Out.ProductOk[jx]:= EN_ProductOk.OK;
	ELSE
		machine.state.fillerToMC_SDI_Out.ProductOk[jx]:= EN_ProductOk.NOT_OK;
	END_IF
END_FOR
distep_Work_mcMode:= 500;

(* ################################################################### *)
(* ########################################### *)
500:
IF machine.state.pickPlaceMCInterface THEN
	machine.state.startFilling:= FALSE;
	machine.state.endFilling:= TRUE;
ELSE	
	machine.state.startFilling:= FALSE;
	machine.state.endFilling:= FALSE;
END_IF
distep_Work_mcMode:= 0;	


(* ##################################################################################### *)
(* ########################################### *)
5000:
xMBSt_FillerDemoMode:= FALSE;
machine.MovePos_Nozzle.drive.init ();
distep_Work_mcMode:= 0;


END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)
