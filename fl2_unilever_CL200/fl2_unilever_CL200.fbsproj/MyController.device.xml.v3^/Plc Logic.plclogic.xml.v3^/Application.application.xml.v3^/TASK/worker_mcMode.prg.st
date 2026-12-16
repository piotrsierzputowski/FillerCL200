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
(*
	Purpose     : Multicarrier filling handshake sequence: waits for ready-for-filling, starts dosing, waits done, sets product OK and logs starved/blocked time.
	Called from : worker_drives
*)
VAR
	distep_Work_mcMode	: E_McModeStep:= E_McModeStep.IDLE;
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
E_McModeStep.IDLE:
IF  machine.state.active AND (NOT machine.state.globalAlarm) AND (NOT xMBSt_FillerDemoMode) AND machine.packML_u2.state.workMode.auto THEN
	IF machine.state.pickPlaceMCInterface THEN
		distep_Work_mcMode:= E_McModeStep.WAIT_READY_FOR_FILLING;
	ELSE
		distep_Work_mcMode:= E_McModeStep.END_FILLING;
	END_IF
END_IF


(* ########################################### *)
E_McModeStep.WAIT_READY_FOR_FILLING:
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
	distep_Work_mcMode:= E_McModeStep.START_DOSING;
ELSIF machine.state.globalAlarm OR xMBSt_FillerDemoMode THEN
	IF xEnBlocked THEN
		machine.state.blockedTime:= machine.state.blockedTime + TIME_TO_REAL (fbTimerBlocked.ET);
		xEnBlocked:= FALSE;
	END_IF
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= E_McModeStep.STOP;
ELSIF NOT machine.packML_u2.state.workMode.auto THEN
	distep_Work_mcMode:= E_McModeStep.STOP;
END_IF

(* ########################################### *)
E_McModeStep.PASS_20:
distep_Work_mcMode:= E_McModeStep.START_DOSING;

(* ########################################### *)
E_McModeStep.START_DOSING:
machine.state.runningDosing:= FALSE;	
machine.state.doneDosing:= FALSE;
machine.state.startDosing:= TRUE;
distep_Work_mcMode:= E_McModeStep.RESET_STARVED_TIMER;

(* ########################################### *)
E_McModeStep.RESET_STARVED_TIMER:
machine.state.runningDosing:= FALSE;
fbTimerStarved(IN:= FALSE, PT:= T#500S, Q=> , ET=> );
distep_Work_mcMode:= E_McModeStep.WAIT_DOSING_DONE;

(* ########################################### *)
E_McModeStep.WAIT_DOSING_DONE:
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
	distep_Work_mcMode:= E_McModeStep.SET_PRODUCT_OK;
ELSIF (NOT machine.state.active) THEN
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= E_McModeStep.STOP; 	
ELSIF (NOT machine.filler_data_station.StationOut.Done[0])
	AND (NOT machine.filler_data_station.StationIn.Start[0])
	AND (NOT machine.filler_data_station.StationIn.Start[1])
	AND (NOT machine.filler_data_station.StationIn.Start[2]) THEN
	// MC aborted the cycle before Done[0] (MC error): restart, so the first-cycle popup is shown again
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= E_McModeStep.STOP;
ELSIF machine.state.globalAlarm OR xMBSt_FillerDemoMode THEN
	IF xEnStarved THEN
		machine.state.starvedTime:= machine.state.starvedTime + TIME_TO_REAL (fbTimerStarved.ET);
		xEnStarved:= FALSE;
	END_IF
	distep_Work_mcMode:= E_McModeStep.STOP; 	
END_IF

(* ########################################### *)
E_McModeStep.SET_PRODUCT_OK:
FOR jx:= 1 TO 32 DO
	IF fl_ProductOk[jx] THEN
		machine.state.fillerToMC_SDI_Out.ProductOk[jx]:= EN_ProductOk.OK;
	ELSE
		machine.state.fillerToMC_SDI_Out.ProductOk[jx]:= EN_ProductOk.NOT_OK;
	END_IF
END_FOR
distep_Work_mcMode:= E_McModeStep.END_FILLING;

(* ################################################################### *)
(* ########################################### *)
E_McModeStep.END_FILLING:
IF machine.state.pickPlaceMCInterface THEN
	machine.state.startFilling:= FALSE;
	machine.state.endFilling:= TRUE;
ELSE	
	machine.state.startFilling:= FALSE;
	machine.state.endFilling:= FALSE;
END_IF
distep_Work_mcMode:= E_McModeStep.IDLE;	


(* ##################################################################################### *)
(* ########################################### *)
E_McModeStep.STOP:
xMBSt_FillerDemoMode:= FALSE;
machine.MovePos_Nozzle.drive.init ();
distep_Work_mcMode:= E_McModeStep.IDLE;


END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)
