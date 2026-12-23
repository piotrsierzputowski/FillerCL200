__METADATA__
{
  "v3Meta": {
    "objectGuid": "fb60069d-1204-4f2b-96b6-4c103c72666e",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT machine.packTagStCtrl[STATION_FILLER].drive.cmd.reset THEN
	packTag.stations[STATION_FILLER].sts.done.reset := FALSE;
	packTag.stations[STATION_FILLER].sts.error.reset := FALSE;
END_IF
IF (NOT ETH_FL1ToFL2_Cmd.resetCmd) THEN
	ETH_FL2ToFL1_Ack.resetDone:= FALSE;
	ETH_FL2ToFL1_Ack.resetError:= FALSE;
END_IF

TP_resetCmd(IN:= packTag.stations[STATION_FILLER].cmd.reset OR packtag.stationMaster.cmd.reset, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_FILLER].cmd.reset) AND (NOT TP_resetCmd.Q) THEN
	tpTrig_resetCmd:= FALSE;	
END_IF


IF xResetHMI OR (TP_resetCmd.Q AND (NOT tpTrig_resetCmd)) THEN
	xResetHMI := FALSE;
	IF TP_resetCmd.Q THEN
		tpTrig_resetCmd:= TRUE;
	END_IF
	iCntReset:= iCntReset + 1;

		IF machine.safetyStatus.estopComplete AND machine.safetyStatus.fillerRDY THEN
			IF machine.packML_u2.state.workState.aborted THEN
				xResetFromAborted := TRUE;
				machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Clear);
			ELSIF machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.complete THEN	
				xResetFromAborted := FALSE;
				machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Reset);
			END_IF
		ELSE
			xResetFromAborted := FALSE;	// FIL-30a: reset refused (safety), reported as error below
		END_IF
	IF (NOT machine.safetyStatus.doorsComplete) OR (NOT machine.safetyStatus.estopComplete) OR (NOT machine.state.traplockStatus)
		OR (NOT machine.airPressure.xAirPressureOK) THEN
		machine.state.hmiReset:= TRUE;	
	END_IF
END_IF
IF packTag.stations[STATION_FILLER].cmd.reset AND NOT xResetFromAborted AND machine.packML_u2.state.workState.idle THEN
	packTag.stations[STATION_FILLER].sts.done.reset := TRUE;
	packTag.stations[STATION_FILLER].sts.error.reset := FALSE;
ELSIF packTag.stations[STATION_FILLER].cmd.reset AND xResetFromAborted AND machine.packML_u2.state.workState.stopped THEN
	packTag.stations[STATION_FILLER].sts.done.reset := TRUE;
	packTag.stations[STATION_FILLER].sts.error.reset := FALSE;
// FIL-30a: still Aborted right after an accepted reset is not an error, only a refused reset or a new abort
ELSIF packTag.stations[STATION_FILLER].cmd.reset AND
	((machine.packML_u2.state.workState.aborted AND NOT xResetFromAborted) OR machine.packML_u2.state.workState.aborting) THEN
	packTag.stations[STATION_FILLER].sts.done.reset := FALSE;
	packTag.stations[STATION_FILLER].sts.error.reset := TRUE;
END_IF

IF  ETH_FL1ToFL2_Cmd.resetCmd AND NOT xResetFromAborted AND machine.packML_u2.state.workState.idle THEN
	ETH_FL2ToFL1_Ack.resetDone := TRUE;
	ETH_FL2ToFL1_Ack.resetError := FALSE;
ELSIF  ETH_FL1ToFL2_Cmd.resetCmd AND xResetFromAborted AND machine.packML_u2.state.workState.stopped THEN
	ETH_FL2ToFL1_Ack.resetDone := TRUE;
	ETH_FL2ToFL1_Ack.resetError := FALSE;
ELSIF  ETH_FL1ToFL2_Cmd.resetCmd AND 
	(machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting) THEN
	ETH_FL2ToFL1_Ack.resetDone := FALSE;
	ETH_FL2ToFL1_Ack.resetError := TRUE;
END_IF
