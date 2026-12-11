__METADATA__
{
  "v3Meta": {
    "objectGuid": "008d9a79-83f9-434d-bd4c-e836c810d001",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT packTag.stations[STATION_FILLER].cmd.abort THEN
	packTag.stations[STATION_FILLER].sts.done.abort := FALSE;
	packTag.stations[STATION_FILLER].sts.error.abort := FALSE;
END_IF
IF (NOT ETH_FL1ToFL2_Cmd.abortCmd) THEN
	ETH_FL2ToFL1_Ack.abortDone:= FALSE;
	ETH_FL2ToFL1_Ack.abortError:= FALSE;
END_IF

//R_TRIG_abortCmd(CLK:= packTag.stations[STATION_FILLER].cmd.abort OR packtag.stationMaster.cmd.abort OR ETH_FL1ToFL2_Cmd.abortCmd, Q=> );

TP_abortCmd(IN:= packTag.stations[STATION_FILLER].cmd.abort OR packtag.stationMaster.cmd.abort OR ETH_FL1ToFL2_Cmd.abortCmd, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_FILLER].cmd.abort) AND (NOT TP_abortCmd.Q) THEN
	tpTrig_abortCmd:= FALSE;	
END_IF


IF machine.state.globalAlarm  AND 
	(NOT machine.packML_u2.state.workState.aborted) AND (NOT machine.packML_u2.state.workState.aborting) THEN
	xAbortTrig:= TRUE;	
END_IF
IF machine.state.globalAlarm THEN
	xAbortTrig:= TRUE;
END_IF
(*IF (NOT machine.state.emergencyDelayed) THEN
	IF (NOT machine.packML_u2.state.workState.aborted) AND (NOT machine.packML_u2.state.workState.aborting) AND
		(NOT machine.packML_u2.state.workState.stopped) THEN
		xAbortTrig:= TRUE;	
	END_IF
END_IF*)



IF xAbortHMI (*OR (R_TRIG_abortCmd.Q)*) OR xAbortTrig OR (TP_abortCmd.Q AND (NOT tpTrig_abortCmd)) THEN
	xAbortHMI := FALSE;
	xAbortTrig:= FALSE;
	IF TP_abortCmd.Q THEN
		tpTrig_abortCmd:= TRUE;
	END_IF
	IF NOT machine.packML_u2.state.workState.aborted THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
		iCntAbort1:= iCntAbort1 + 1;
	END_IF
END_IF
IF packTag.stations[STATION_FILLER].cmd.abort AND machine.packML_u2.state.workState.aborted THEN
	packTag.stations[STATION_FILLER].sts.done.abort := TRUE;
	packTag.stations[STATION_FILLER].sts.error.abort := FALSE;
END_IF

IF ETH_FL1ToFL2_Cmd.abortCmd AND machine.packML_u2.state.workState.aborted THEN
	ETH_FL2ToFL1_Ack.abortDone := TRUE;
	ETH_FL2ToFL1_Ack.abortError := FALSE;
END_IF
