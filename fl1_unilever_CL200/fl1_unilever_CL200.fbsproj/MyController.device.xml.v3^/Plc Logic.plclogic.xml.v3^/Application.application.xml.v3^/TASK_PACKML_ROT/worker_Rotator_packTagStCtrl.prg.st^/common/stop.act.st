__METADATA__
{
  "v3Meta": {
    "objectGuid": "b036e045-f8a6-403d-baed-8e94cc13048e",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT packTag.stations[STATION_ROTATOR].cmd.stop THEN
	packTag.stations[STATION_ROTATOR].sts.done.stop := FALSE;
	packTag.stations[STATION_ROTATOR].sts.error.stop := FALSE;
END_IF

F_TRIG_stopTL(CLK:= machine.safetyStatus.traplockStatus.0 AND machine.safetyStatus.traplockStatus.1 AND
						machine.safetyStatus.traplockStatus.2 AND machine.safetyStatus.traplockStatus.3 AND
							machine.safetyStatus.traplockStatus.4 AND machine.safetyStatus.traplockStatus.5 , Q=> );


//R_TRIG_stopCmd(CLK:= packTag.stations[STATION_ROTATOR].cmd.stop OR packtag.stationMaster.cmd.stop, Q=> );

TP_stopCmd(IN:= packTag.stations[STATION_ROTATOR].cmd.stop OR packtag.stationMaster.cmd.stop, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_ROTATOR].cmd.stop) AND (NOT TP_stopCmd.Q) THEN
	tpTrig_stopCmd:= FALSE;	
END_IF

IF xRotatorStopHMI OR  xStopRotatorButton OR F_TRIG_stopTL.Q OR (TP_stopCmd.Q AND (NOT tpTrig_stopCmd)) THEN
	xRotatorStopHMI := FALSE;
	IF TP_stopCmd.Q THEN
		tpTrig_stopCmd:= TRUE;
	END_IF
	IF NOT rotatorMachine.rotator_packML_u2.state.workState.stopped AND NOT rotatorMachine.rotator_packML_u2.state.workState.aborted THEN 
		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);
	END_IF
END_IF
IF packTag.stations[STATION_ROTATOR].cmd.stop AND rotatorMachine.rotator_packML_u2.state.workState.stopped THEN
	packTag.stations[STATION_ROTATOR].sts.done.stop := TRUE;
	packTag.stations[STATION_ROTATOR].sts.error.stop := FALSE;
ELSIF packTag.stations[STATION_ROTATOR].cmd.stop AND (rotatorMachine.rotator_packML_u2.state.workState.aborted OR rotatorMachine.rotator_packML_u2.state.workState.aborting) THEN
	packTag.stations[STATION_ROTATOR].sts.done.stop := FALSE;
	packTag.stations[STATION_ROTATOR].sts.error.stop := TRUE;
END_IF
