__METADATA__
{
  "v3Meta": {
    "objectGuid": "8b67ffcf-a471-43f7-ac03-547c5b88fccc",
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
			AlarmAutoClear ();
			IF machine.safetyStatus.fillerRDY THEN
				stationPML.distep_Clearing := 10;
			ELSE
				xMB_START:= TRUE;
				stationPML.distep_Clearing := 5000;	
			END_IF
		END_IF
		
	10:
		IF ABS (wMB_ActPosRotatorCam_PSE - wMB_RotatorCamPosition) > 1 THEN
			rotatormachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);	
		END_IF
		stationPML.timeout(IN:=FALSE, PT:=T#0S);
		IF (NOT stationPML.timeout.Q) THEN
			stationPML.distep_Clearing := 20;
		END_IF	
		
	20:
		stationPML.timeout(IN:= TRUE, PT:=T#2S);
		IF stationPML.timeout.Q THEN
			stationPML.distep_Clearing := 1000;	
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
