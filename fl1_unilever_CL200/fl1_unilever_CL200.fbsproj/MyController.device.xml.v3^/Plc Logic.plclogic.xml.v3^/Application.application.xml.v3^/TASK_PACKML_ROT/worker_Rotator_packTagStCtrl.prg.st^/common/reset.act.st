__METADATA__
{
  "v3Meta": {
    "objectGuid": "1d178df1-0d88-498c-8c21-24a1d6c8e60c",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT machine.packTagStCtrl[STATION_ROTATOR].drive.cmd.reset THEN
	packTag.stations[STATION_ROTATOR].sts.done.reset := FALSE;
	packTag.stations[STATION_ROTATOR].sts.error.reset := FALSE;
END_IF

//R_TRIG_resetCmd(CLK:= packTag.stations[STATION_ROTATOR].cmd.reset OR packtag.stationMaster.cmd.reset, Q=> );
TP_resetCmd(IN:= packTag.stations[STATION_ROTATOR].cmd.reset OR packtag.stationMaster.cmd.reset, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_ROTATOR].cmd.reset) AND (NOT TP_resetCmd.Q) THEN
	tpTrig_resetCmd:= FALSE;	
END_IF

IF xRotatorResetHMI OR (TP_resetCmd.Q AND (NOT tpTrig_resetCmd)) THEN
	xRotatorResetHMI := FALSE;
	IF TP_resetCmd.Q THEN
		tpTrig_resetCmd:= TRUE;
	END_IF
	iCheckReset:= iCheckReset + 1;
	
	IF machine.safetyStatus.multicarrierRDY THEN
		IF rotatorMachine.rotator_packML_u2.state.workState.aborted THEN
			xResetFromAborted := TRUE;
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Clear);
		ELSIF rotatorMachine.rotator_packML_u2.state.workState.stopped OR rotatorMachine.rotator_packML_u2.state.workState.complete THEN	
			xResetFromAborted := FALSE;
			rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Reset);
		END_IF
	END_IF
	
	IF (NOT machine.safetyStatus.doorsComplete) OR (NOT machine.safetyStatus.estopComplete) THEN
		machine.state.hmiReset:= TRUE;	
	END_IF

	
END_IF
IF packTag.stations[STATION_ROTATOR].cmd.reset AND NOT xResetFromAborted AND rotatorMachine.rotator_packML_u2.state.workState.idle THEN
	packTag.stations[STATION_ROTATOR].sts.done.reset := TRUE;
	packTag.stations[STATION_ROTATOR].sts.error.reset := FALSE;
ELSIF packTag.stations[STATION_ROTATOR].cmd.reset AND xResetFromAborted AND rotatorMachine.rotator_packML_u2.state.workState.stopped THEN
	packTag.stations[STATION_ROTATOR].sts.done.reset := TRUE;
	packTag.stations[STATION_ROTATOR].sts.error.reset := FALSE;
ELSIF packTag.stations[STATION_ROTATOR].cmd.reset (*AND NOT xResetFromAborted*) AND
	(rotatorMachine.rotator_packML_u2.state.workState.aborted OR rotatorMachine.rotator_packML_u2.state.workState.aborting) THEN
	packTag.stations[STATION_ROTATOR].sts.done.reset := FALSE;
	packTag.stations[STATION_ROTATOR].sts.error.reset := TRUE;
END_IF
