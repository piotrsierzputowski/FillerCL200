__METADATA__
{
  "v3Meta": {
    "objectGuid": "a335efdb-00cb-416c-9d2a-d7e3f23a241e",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT packTag.stations[STATION_ROTATOR].cmd.start THEN
	packTag.stations[STATION_ROTATOR].sts.done.start := FALSE;
	packTag.stations[STATION_ROTATOR].sts.error.start := FALSE;
END_IF
//R_TRIG_startCmd(CLK:= packTag.stations[STATION_ROTATOR].cmd.start OR packtag.stationMaster.cmd.start, Q=> );
TP_startCmd(IN:= packTag.stations[STATION_ROTATOR].cmd.start OR packtag.stationMaster.cmd.start, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_ROTATOR].cmd.start) AND (NOT TP_startCmd.Q) THEN
	tpTrig_startCmd:= FALSE;	
END_IF

IF xRotatorStartHMI OR (TP_startCmd.Q AND (NOT tpTrig_startCmd)) THEN
	xRotatorStartHMI := FALSE;
	IF TP_startCmd.Q THEN
		tpTrig_startCmd:= TRUE;
	END_IF
	IF rotatorMachine.rotator_packML_u2.state.workState.idle THEN
		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Start);
	END_IF
END_IF
IF packTag.stations[STATION_ROTATOR].cmd.start AND rotatorMachine.rotator_packML_u2.state.workState.execute THEN
	packTag.stations[STATION_ROTATOR].sts.done.start := TRUE;
	packTag.stations[STATION_ROTATOR].sts.error.start := FALSE;
ELSIF packTag.stations[STATION_ROTATOR].cmd.start AND (rotatorMachine.rotator_packML_u2.state.workState.aborted OR rotatorMachine.rotator_packML_u2.state.workState.aborting) THEN
	packTag.stations[STATION_ROTATOR].sts.done.start := FALSE;
	packTag.stations[STATION_ROTATOR].sts.error.start := TRUE;
END_IF
