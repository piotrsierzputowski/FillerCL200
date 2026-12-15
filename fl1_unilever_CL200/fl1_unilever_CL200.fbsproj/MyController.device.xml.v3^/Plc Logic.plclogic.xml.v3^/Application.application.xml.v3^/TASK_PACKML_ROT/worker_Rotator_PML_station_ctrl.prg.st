__METADATA__
{
  "v3Meta": {
    "objectGuid": "2ebff919-c2f6-4dcc-ad8c-e94283bed3f0",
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
PROGRAM worker_Rotator_PML_station_ctrl
(*
	Purpose     : Handles rotator station PackML transitions (clearing, resetting, starting, stopping, aborting, completing) and sets done/abort.
	Called from : worker_Rotator_PackML_U2
*)
VAR
	stationPML : PackML_STATION;
	distep_StationCtrl : DINT:=0;
	stateChangeAborted : BOOL;
	stepTimeout : TON;
	stepDelay	: TON;
	wClearingExitCode: WORD;
	
END_VAR
__IMPLEMENTATION__
(*Station PackML control*)
aborting();
clearing();
resetting();
starting();
stopping();
completing();

CASE distep_StationCtrl OF 
		
	0:
		IF rotatorMachine.rotator_packML_u2.state.workState.clearing AND NOT rotatorMachine.rotator_packML_u2.state.xClearingDone THEN
			stateChangeAborted := FALSE;
			stationPML.clearingDone:= FALSE;
			stationPML.clearingError:= FALSE;
			distep_StationCtrl := 100;
		ELSIF rotatorMachine.rotator_packML_u2.state.workState.resetting AND NOT rotatorMachine.rotator_packML_u2.state.xResettingDone THEN
			stateChangeAborted := FALSE;
			distep_StationCtrl := 200;
		ELSIF rotatorMachine.rotator_packML_u2.state.workState.starting AND NOT rotatorMachine.rotator_packML_u2.state.xStartingDone THEN
			stateChangeAborted := FALSE;
			distep_StationCtrl := 300;
		ELSIF rotatorMachine.rotator_packML_u2.state.workState.stopping AND NOT rotatorMachine.rotator_packML_u2.state.xStoppingDone THEN
			stateChangeAborted := FALSE;
			distep_StationCtrl := 400;
		ELSIF rotatorMachine.rotator_packML_u2.state.workState.aborting AND NOT rotatorMachine.rotator_packML_u2.state.xAbortingDone THEN
			stateChangeAborted := FALSE;
			distep_StationCtrl := 500;
		ELSIF rotatorMachine.rotator_packML_u2.state.workState.completing AND NOT rotatorMachine.rotator_packML_u2.state.xCompletingDone THEN
			stateChangeAborted := FALSE;
			distep_StationCtrl := 1000;
		ELSIF NOT rotatorMachine.rotator_packML_u2.state.stationAborted AND rotatorMachine.rotator_packML_u2.state.workMode.auto THEN
			stateChangeAborted := FALSE;
			distep_StationCtrl := 0;
		END_IF
		
	100:
		stationPML.clearingRequest := TRUE;
		clearPMLStatus ();
		stepDelay(IN:=FALSE, PT:=T#0S);
		IF (NOT stepDelay.Q) THEN
			distep_StationCtrl := 105;
		END_IF
		
	
	105:
		stepDelay(IN:=TRUE, PT:=T#10S);
		IF stepDelay.Q THEN
			distep_StationCtrl := 110;	
		ELSIF rotatorMachine.rotator_packML_u2.state.workState.clearing THEN
			distep_StationCtrl := 110;
		ELSIF stationPML.clearingDone THEN
			distep_StationCtrl := 110;	
		END_IF
			
	110:
		IF stationPML.clearingDone THEN
			stationPML.clearingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.setClearingDone();
			wClearingExitCode:= 10;
			distep_StationCtrl := 0;
		END_IF
		IF stationPML.clearingError THEN
			stationPML.clearingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetClearingDone();
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
			wPackML_RotAbort:= 50;
			wClearingExitCode:= 20;
			distep_StationCtrl := 0;
		END_IF
		IF NOT rotatorMachine.rotator_packML_u2.state.workState.clearing  THEN
			rotatorMachine.rotator_packML_u2.drive.resetClearingDone();
			stationPML.clearingRequest := FALSE;
			stateChangeAborted := TRUE;
			wClearingExitCode:= 30;
			distep_StationCtrl := 0;
		END_IF
		
	200:
		stationPML.resettingRequest := TRUE;
		clearPMLStatus ();
		distep_StationCtrl := 210;
		
	210:
		IF stationPML.resettingDone THEN
			stationPML.resettingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.setResettingDone();
			distep_StationCtrl := 0;
		END_IF
		IF stationPML.resettingError THEN
			stationPML.resettingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetResettingDone();
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
			wPackML_RotAbort:= 60;
			distep_StationCtrl := 0;
		END_IF
		IF NOT rotatorMachine.rotator_packML_u2.state.workState.resetting THEN
			stationPML.resettingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetResettingDone();
			stateChangeAborted := TRUE;
			distep_StationCtrl := 0;
		END_IF		
		
	300:
		stationPML.startingRequest := TRUE;
		clearPMLStatus ();
		distep_StationCtrl := 310;
		
	310:
		IF stationPML.startingDone THEN
			stationPML.startingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.setStartingDone();
			distep_StationCtrl := 0;
		END_IF
		IF stationPML.startingError THEN
			stationPML.startingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetStartingDone();
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
			wPackML_RotAbort:= 70;
			distep_StationCtrl := 0;
		END_IF
		IF NOT rotatorMachine.rotator_packML_u2.state.workState.starting THEN
			rotatorMachine.rotator_packML_u2.drive.resetStartingDone();
			stationPML.startingRequest := FALSE;
			stateChangeAborted := TRUE;
			distep_StationCtrl := 0;
		END_IF
		
	400:
		stationPML.stoppingRequest := TRUE;
		clearPMLStatus ();
		distep_StationCtrl := 410;
		
	410:
		IF stationPML.stoppingDone THEN
			stationPML.stoppingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.setStoppingDone();
			distep_StationCtrl := 0;
		END_IF
		IF stationPML.stoppingError THEN
			stationPML.stoppingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetStoppingDone();
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
			wPackML_RotAbort:= 80;
			distep_StationCtrl := 0;
		END_IF
		IF NOT rotatorMachine.rotator_packML_u2.state.workState.stopping THEN
			rotatorMachine.rotator_packML_u2.drive.resetStoppingDone();
			stationPML.stoppingRequest := FALSE;
			stateChangeAborted := TRUE;
			distep_StationCtrl := 0;
		END_IF
		
	500:
		stationPML.abortingRequest := TRUE;
		clearPMLStatus ();
		distep_StationCtrl := 510;
		
	510:
		IF stationPML.abortingDone THEN
			stationPML.abortingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.setAbortingDone();
			distep_StationCtrl := 0;
		END_IF
		IF stationPML.abortingError THEN
			stationPML.abortingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetAbortingDone();
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
			wPackML_RotAbort:= 90;
			distep_StationCtrl := 0;
		END_IF
		
	1000:
		stationPML.completingRequest := TRUE;
		clearPMLStatus ();
		distep_StationCtrl := 1010;
		
	1010:
		IF stationPML.completingDone THEN
			stationPML.completingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.setCompletingDone();
			distep_StationCtrl := 0;
		END_IF
		IF stationPML.completingError THEN
			stationPML.completingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetCompletingDone();
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
			distep_StationCtrl := 0;
		END_IF
		IF NOT rotatorMachine.rotator_packML_u2.state.workState.completing THEN
			stationPML.completingRequest := FALSE;
			rotatorMachine.rotator_packML_u2.drive.resetCompletingDone();
			stateChangeAborted := TRUE;
			distep_StationCtrl := 0;
		END_IF			
			
	1100:
		
		

END_CASE
