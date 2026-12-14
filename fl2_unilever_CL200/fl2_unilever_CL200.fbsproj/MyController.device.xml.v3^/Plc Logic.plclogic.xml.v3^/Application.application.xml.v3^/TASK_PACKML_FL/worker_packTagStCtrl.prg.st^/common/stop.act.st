__METADATA__
{
  "v3Meta": {
    "objectGuid": "8f0da30d-6497-4b36-8c3a-b89fc6c4f0e8",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT packTag.stations[STATION_FILLER].cmd.stop THEN
	packTag.stations[STATION_FILLER].sts.done.stop := FALSE;
	packTag.stations[STATION_FILLER].sts.error.stop := FALSE;
END_IF
IF (NOT ETH_FL1ToFL2_Cmd.stopCmd) THEN
	ETH_FL2ToFL1_Ack.stopDone:= FALSE;
	ETH_FL2ToFL1_Ack.stopError:= FALSE;
END_IF

F_TRIG_stopTL(CLK:= machine.safetyStatus.traplockStatus.3 AND machine.safetyStatus.traplockStatus.2 , Q=> );

IF (NOT machine.packML_u2.state.workState.stopped) AND (NOT machine.packML_u2.state.workState.stopping) AND
	(NOT machine.packML_u2.state.workState.aborted) AND (NOT machine.packML_u2.state.workState.idle) AND
	((NOT machine.safetyStatus.traplockStatus.3) OR (NOT machine.safetyStatus.traplockStatus.2)) THEN
	xTrapLockStop:= TRUE;		
END_IF

//R_TRIG_stopCmd(CLK:= packTag.stations[STATION_FILLER].cmd.stop OR packtag.stationMaster.cmd.stop, Q=> );
TP_stopCmd(IN:= packTag.stations[STATION_FILLER].cmd.stop OR packtag.stationMaster.cmd.stop, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_FILLER].cmd.stop) AND (NOT TP_stopCmd.Q) THEN
	tpTrig_stopCmd:= FALSE;	
END_IF


IF xStopHMI  OR xStopButton OR xTrapLockStop OR F_TRIG_stopTL.Q OR  (TP_stopCmd.Q AND (NOT tpTrig_stopCmd)) THEN
	xStopHMI := FALSE;
	xTrapLockStop:= FALSE;
	IF TP_stopCmd.Q THEN
		tpTrig_stopCmd:= TRUE;
	END_IF
	IF (NOT machine.packML_u2.state.workState.stopped) AND (NOT machine.packML_u2.state.workState.aborted) THEN 
		IF machine.packML_u2.state.workMode.auto OR machine.packML_u2.state.workMode.changeover THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);
		END_IF;
		IF machine.packML_u2.state.workMode.cleaning THEN
			xMB_AutoCleaning:= FALSE;
			machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);
		ELSIF machine.packML_u2.state.workMode.venting THEN
			xMB_AutoVentingStart:= FALSE;
			machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);
		END_IF
	END_IF
END_IF

IF packTag.stations[STATION_FILLER].cmd.stop AND machine.packML_u2.state.workState.stopped THEN
	packTag.stations[STATION_FILLER].sts.done.stop := TRUE;
	packTag.stations[STATION_FILLER].sts.error.stop := FALSE;
ELSIF packTag.stations[STATION_FILLER].cmd.stop AND (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting) THEN
	packTag.stations[STATION_FILLER].sts.done.stop := FALSE;
	packTag.stations[STATION_FILLER].sts.error.stop := TRUE;
END_IF

IF ETH_FL1ToFL2_Cmd.stopCmd AND machine.packML_u2.state.workState.stopped THEN
	ETH_FL2ToFL1_Ack.stopDone := TRUE;
	ETH_FL2ToFL1_Ack.stopError := FALSE;
ELSIF ETH_FL1ToFL2_Cmd.stopCmd AND (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting) THEN
	ETH_FL2ToFL1_Ack.stopDone := FALSE;
	ETH_FL2ToFL1_Ack.stopError := TRUE;
END_IF
