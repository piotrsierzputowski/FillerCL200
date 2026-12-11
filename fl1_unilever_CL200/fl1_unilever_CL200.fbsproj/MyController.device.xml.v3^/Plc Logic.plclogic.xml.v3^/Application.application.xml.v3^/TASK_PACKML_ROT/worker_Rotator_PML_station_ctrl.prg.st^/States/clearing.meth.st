__METADATA__
{
  "v3Meta": {
    "objectGuid": "2e63024e-321c-455f-aaba-df6017142654",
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
METHOD clearing
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE stationPML.distep_Clearing OF 

	0:		
		IF stationPML.clearingRequest THEN
			clearPMLStatus ();
			Rotator_ClrAlarmAuto.ACT_CLR_ERR_ROT (); 
			
			rotatorMachine.rotator12VacumPump.drive.init();
			rotatorMachine.rotator34VacumPump.drive.init();
			
			//rotatorMachine.rotator12VacumPump.drive.writeITH();
			//rotatorMachine.rotator34VacumPump.drive.writeITH();
			IF machine.safetyStatus.multicarrierRDY THEN
				stationPML.distep_Clearing := 10;
			ELSE
				xMB_START:= TRUE;
				stationPML.distep_Clearing := 5000;	
			END_IF
		END_IF
		
	10:
		stationPML.timeout(IN:= FALSE, PT:=T#30S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Clearing := 20;	
		END_IF
	
	20:
		stationPML.timeout(IN:= TRUE, PT:=T#1S);
		IF stationPML.timeout.Q THEN
			stationPML.distep_Clearing := 30;	
		END_IF
	
	30:
		Rotator_ClrAlarmAuto.ACT_CLR_ERR_ROT ();
		rotatorMachine.rotator12VacumPump.drive.init();
		rotatorMachine.rotator34VacumPump.drive.init();

		stationPML.timeout(IN:= FALSE, PT:=T#30S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Clearing := 40;	
		END_IF
	
	40:
		stationPML.timeout(IN:= TRUE, PT:=T#10S);
		
		IF (NOT rotatorMachine.state.globalAlarm) THEN
			stationPML.distep_Clearing := 1000;
		ELSIF stationPML.timeout.Q THEN
			stationPML.distep_Clearing := 5000;
		END_IF
		IF stateChangeAborted THEN
			stationPML.distep_Clearing := 5000;
		END_IF
	
		
	1000:
		stationPML.clearingDone := TRUE;
		stationPML.distep_Clearing := 0;
		IF stateChangeAborted THEN
			stationPML.distep_Clearing := 5000;
		END_IF

	5000:
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		stationPML.clearingDone := FALSE;
		stationPML.clearingError := TRUE;
		stationPML.distep_Clearing := 0;
		
END_CASE
