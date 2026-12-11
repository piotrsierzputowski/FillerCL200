__METADATA__
{
  "v3Meta": {
    "objectGuid": "28efa600-3a30-4508-9d5c-250653332fe5",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT packTag.stations[STATION_ROTATOR].cmd.abort THEN
	packTag.stations[STATION_ROTATOR].sts.done.abort := FALSE;
	packTag.stations[STATION_ROTATOR].sts.error.abort := FALSE;
END_IF
IF (NOT ETH_FL1ToFL2_Cmd.abortCmd) THEN
	ETH_FL2ToFL1_Ack.abortDone:= FALSE;
	ETH_FL2ToFL1_Ack.abortError:= FALSE;
END_IF

//R_TRIG_abortCmd(CLK:= packTag.stations[STATION_ROTATOR].cmd.abort OR packtag.stationMaster.cmd.abort, Q=> );
TP_abortCmd(IN:= packTag.stations[STATION_ROTATOR].cmd.abort OR packtag.stationMaster.cmd.abort, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_ROTATOR].cmd.abort) AND (NOT TP_abortCmd.Q) THEN
	tpTrig_abortCmd:= FALSE;	
END_IF

(*IF rotatorMachine.state.globalAlarm  AND 
	(NOT rotatorMachine.rotator_packML_u2.state.workState.aborted) AND (NOT rotatorMachine.rotator_packML_u2.state.workState.aborting) THEN
	xAbortTrig:= TRUE;	
END_IF*)


IF xAbortHMI OR xAbortTrig OR (TP_abortCmd.Q AND (NOT tpTrig_abortCmd)) THEN
	xAbortHMI := FALSE;
	xAbortTrig:= FALSE;
	IF TP_abortCmd.Q THEN
		tpTrig_abortCmd:= TRUE;
	END_IF
	IF NOT rotatorMachine.rotator_packML_u2.state.workState.aborted THEN
		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
		wPackML_RotAbort:= 40;
		iCntAbort1:= iCntAbort1 + 1;
	END_IF
END_IF
IF packTag.stations[STATION_ROTATOR].cmd.abort AND rotatorMachine.rotator_packML_u2.state.workState.aborted THEN
	packTag.stations[STATION_ROTATOR].sts.done.abort := TRUE;
	packTag.stations[STATION_ROTATOR].sts.error.abort := FALSE;
END_IF


