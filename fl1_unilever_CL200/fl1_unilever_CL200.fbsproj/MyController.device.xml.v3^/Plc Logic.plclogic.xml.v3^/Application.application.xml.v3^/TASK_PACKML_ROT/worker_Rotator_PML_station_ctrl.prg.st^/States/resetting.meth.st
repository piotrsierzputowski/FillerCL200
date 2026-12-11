__METADATA__
{
  "v3Meta": {
    "objectGuid": "b75a03d2-42f3-4145-a0a6-98d40bb3f62a",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD resetting : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Resetting OF 

	0:		
		IF stationPML.resettingRequest THEN
			clearPMLStatus ();
			Rotator_ClrAlarmAuto.ACT_CLR_ERR_ROT (); 
			rotatorMachine.rotator12VacumPump.drive.init();
			rotatorMachine.rotator34VacumPump.drive.init();
			
			//rotatorMachine.rotator12VacumPump.drive.writeITH();
			//rotatorMachine.rotator34VacumPump.drive.writeITH();
			stationPML.distep_Resetting := 10;
		END_IF
		
	10:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Resetting := 20;	
		END_IF
	
	20:
		stationPML.timeout(IN:=TRUE, PT:=T#1S);
		Rotator_ClrAlarmAuto.ACT_CLR_ERR_ROT (); 
		IF stationPML.timeout.Q THEN
			stationPML.distep_Resetting := 30;	
		END_IF
	
	30:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Resetting := 40;	
		END_IF
	
	40:
		stationPML.timeout(IN:=TRUE, PT:=T#1S);
		Rotator_ClrAlarmAuto.ACT_CLR_ERR_ROT (); 
		IF (NOT rotatorMachine.state.globalAlarm) THEN
			stationPML.distep_Resetting := 50;
		ELSIF stationPML.timeout.Q THEN
			stationPML.distep_Resetting := 5000;	
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		
	50:
		stationPML.distep_Resetting := 500;
	
	500:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.distep_Resetting := 510;
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		
	510:
		rotatorMachine.rotator1Module.drive.init ();
		rotatorMachine.rotator2Module.drive.init ();
		rotatorMachine.rotator3Module.drive.init ();
		rotatorMachine.rotator4Module.drive.init ();
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Resetting := 520;	
		END_IF
		
	520:
		stationPML.timeout(IN:=TRUE, PT:=T#15S);
		IF rotatorMachine.rotator1Module.state.initDone AND rotatorMachine.rotator2Module.state.initDone AND
			rotatorMachine.rotator3Module.state.initDone AND rotatorMachine.rotator4Module.state.initDone THEN
			stationPML.distep_Resetting := 600;
		ELSIF stationPML.timeout.Q THEN
			stationPML.distep_Resetting := 5000;	
		END_IF
		
	600:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.distep_Resetting := 610;
	
	610:
		IF ABS (wMB_ActPosRotatorCam_PSE - wMB_RotatorCamPosition) < 10 THEN
			stationPML.distep_Resetting:= 700;	
		ELSE
			stationPML.distep_Resetting:= 620;
		END_IF

	(* ###################################### *)
	620:
		rotatorMachine.pseRotatorCamera.drive.moveWorkPostion();
		IF (NOT  rotatorMachine.pseRotatorCamera.state.inPosition) THEN
			stationPML.distep_Resetting:= 630;
		ELSIF ABS (wMB_ActPosRotatorCam_PSE - wMB_RotatorCamPosition) < 1 THEN 
			rotatorMachine.pseRotatorCamera.drive.stopMove ();
			stationPML.distep_Resetting:= 700;
		ELSIF rotatorMachine.pseRotatorCamera.state.error THEN
			rotatorMachine.pseRotatorCamera.drive.stopMove ();
			xMBErr_PSERotatorCamera:= TRUE;
			stationPML.distep_Resetting := 5000;	
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
	
	630:
		IF (NOT rotatorMachine.pseRotatorCamera.state.moveActive) AND (NOT rotatorMachine.pseRotatorCamera.state.inPosition) THEN
			rotatorMachine.pseRotatorCamera.drive.moveWorkPostion();	
		END_IF
		IF rotatorMachine.pseRotatorCamera.state.inPosition THEN
			rotatorMachine.pseRotatorCamera.drive.stopMove ();
			stationPML.distep_Resetting:= 640;
		ELSIF ABS (wMB_ActPosRotatorCam_PSE - wMB_RotatorCamPosition) < 1 THEN 
			rotatorMachine.pseRotatorCamera.drive.stopMove ();
			stationPML.distep_Resetting:= 640;	
		ELSIF rotatorMachine.pseRotatorCamera.state.error THEN
			rotatorMachine.pseRotatorCamera.drive.stopMove ();
			xMBErr_PSERotatorCamera:= TRUE;
			stationPML.distep_Resetting := 5000;
		ELSIF xMBStop_INIT THEN
			rotatorMachine.pseRotatorCamera.drive.stopMove ();
			stationPML.distep_Resetting := 5000;
		(*ELSIF machine.state.globalAlarm THEN
			rotatorMachine.pseRotatorCamera.drive.stopMove ();
			stationPML.distep_Resetting := 5000;*)
		END_IF 
		IF stateChangeAborted THEN
			stationPML.distep_Resetting := 5000;
		END_IF
		
	640:
		stationPML.distep_Resetting:= 700;	

	700:
		stationPML.distep_Resetting:= 1000;	

	1000:
		stationPML.resettingDone := TRUE;
		rotatorMachine.state.initializationStatus:= TRUE;
		stationPML.distep_Resetting := 0;

	5000:
		machine.cmd.init:= FALSE;
		rotatorMachine.state.initializationStatus:= FALSE;
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.resettingDone := FALSE;
		stationPML.resettingError := TRUE;
		stationPML.distep_Resetting := 0;
		
END_CASE
