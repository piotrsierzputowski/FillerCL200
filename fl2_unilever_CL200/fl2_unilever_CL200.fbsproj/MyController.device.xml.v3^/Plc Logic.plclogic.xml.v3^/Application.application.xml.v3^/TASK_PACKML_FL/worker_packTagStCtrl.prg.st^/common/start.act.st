__METADATA__
{
  "v3Meta": {
    "objectGuid": "5fdb2bf6-27cd-49fb-8360-629a87543422",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF NOT packTag.stations[STATION_FILLER].cmd.start THEN
	packTag.stations[STATION_FILLER].sts.done.start := FALSE;
	packTag.stations[STATION_FILLER].sts.error.start := FALSE;
END_IF
IF (NOT ETH_FL1ToFL2_Cmd.startCmd) THEN
	ETH_FL2ToFL1_Ack.startDone:= FALSE;
	ETH_FL2ToFL1_Ack.startError:= FALSE;
END_IF

///R_TRIG_startCmd(CLK:= packTag.stations[STATION_FILLER].cmd.start OR packtag.stationMaster.cmd.start OR ETH_FL1ToFL2_Cmd.startCmd, Q=> );
TP_startCmd(IN:= packTag.stations[STATION_FILLER].cmd.start OR packtag.stationMaster.cmd.start, PT:= T#500MS, Q=> , ET=> );
IF (NOT packTag.stations[STATION_FILLER].cmd.start) AND (NOT TP_startCmd.Q) THEN
	tpTrig_startCmd:= FALSE;	
END_IF

IF xStartHMI OR  (TP_startCmd.Q AND (NOT tpTrig_startCmd))  THEN
	//xStartHMI := FALSE;
	IF TP_startCmd.Q THEN
		tpTrig_startCmd:= TRUE;
	END_IF
	IF machine.packML_u2.state.workState.idle THEN
		//machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Start);
		IF machine.packML_u2.state.workMode.auto OR machine.packML_u2.state.workMode.changeover THEN
			machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Start);
		END_IF
		
	END_IF
END_IF

IF xStartHMI THEN
	xStartHMI := FALSE;
	IF machine.packML_u2.state.workState.idle THEN
		IF machine.packML_u2.state.workMode.cleaning THEN
			IF (NOT xMB_EmptyingTankAutoClean) AND (NOT xMB_AutoVentingStart)AND NOT (xMB_OilFlush) AND (NOT ETH_FL2ToFL1_ClnVentActive) THEN
			xMB_AutoCleaning:= TRUE;
			END_IF 
		ELSIF machine.packML_u2.state.workMode.venting THEN
			IF (NOT xMB_EmptyingTankAutoClean) AND (NOT xMB_AutoCleaning)AND NOT (xMB_OilFlush) AND (NOT ETH_FL2ToFL1_ClnVentActive) THEN
			xMB_AutoVentingStart:= TRUE;
		END_IF
	END_IF
		IF machine.packML_u2.state.workMode.cleaning OR machine.packML_u2.state.workMode.venting THEN
			IF (xMB_AutoCleaning OR xMB_AutoVentingStart) AND (NOT xMB_EmptyingTankAutoClean) AND (NOT ETH_FL2ToFL1_ClnVentActive) THEN
				machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Start);
			END_IF
		END_IF
	END_IF
END_IF


IF packTag.stations[STATION_FILLER].cmd.start AND machine.packML_u2.state.workState.execute THEN
	packTag.stations[STATION_FILLER].sts.done.start := TRUE;
	packTag.stations[STATION_FILLER].sts.error.start := FALSE;
ELSIF packTag.stations[STATION_FILLER].cmd.start AND (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting) THEN
	packTag.stations[STATION_FILLER].sts.done.start := FALSE;
	packTag.stations[STATION_FILLER].sts.error.start := TRUE;
END_IF

IF ETH_FL1ToFL2_Cmd.startCmd AND machine.packML_u2.state.workState.execute THEN
	ETH_FL2ToFL1_Ack.startDone := TRUE;
	ETH_FL2ToFL1_Ack.startError := FALSE;
ELSIF ETH_FL1ToFL2_Cmd.startCmd AND (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting) THEN
	ETH_FL2ToFL1_Ack.startDone := FALSE;
	ETH_FL2ToFL1_Ack.startError := TRUE;
END_IF
