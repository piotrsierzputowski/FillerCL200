__METADATA__
{
  "v3Meta": {
    "objectGuid": "61267b6d-6921-4122-b526-0682ff19c6e0",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Command to FL2 is cleared after its answer
IF ETH_FL1ToFL2_Cmd.startCmd AND (ETH_FL2ToFL1_Ack.startDone OR ETH_FL2ToFL1_Ack.startError) THEN
	ETH_FL1ToFL2_Cmd.startCmd:= FALSE;	
END_IF

IF ETH_FL1ToFL2_Cmd.abortCmd AND (ETH_FL2ToFL1_Ack.abortDone OR ETH_FL2ToFL1_Ack.abortError) THEN
	ETH_FL1ToFL2_Cmd.abortCmd:= FALSE;	
END_IF

IF ETH_FL1ToFL2_Cmd.stopCmd AND (ETH_FL2ToFL1_Ack.stopDone OR ETH_FL2ToFL1_Ack.stopError) THEN
	ETH_FL1ToFL2_Cmd.stopCmd:= FALSE;	
END_IF

IF ETH_FL1ToFL2_Cmd.resetCmd AND (ETH_FL2ToFL1_Ack.resetDone OR ETH_FL2ToFL1_Ack.resetError) THEN
	ETH_FL1ToFL2_Cmd.resetCmd:= FALSE;	
END_IF

// Global buttons: FL2 in production -> command to FL2, otherwise own command
xMBRun_Global_START_HMI				:= wMBRun_StartReset.5;
xMBStop_Global_START_HMI			:= wMBStop_StartReset.5;

IF xMBRun_Global_START_HMI THEN
 	xMBRun_Global_START_HMI:= FALSE;
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.startCmd:= TRUE;
	ELSE
		xStartHMI:= TRUE;
	END_IF
	wMBRun_StartReset.5 := FALSE;
END_IF

IF xMBStop_Global_START_HMI THEN
	xMBStop_Global_START_HMI:= FALSE;
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.stopCmd:= TRUE;
	ELSE
		xStopHMI:= TRUE;
	END_IF
	wMBStop_StartReset.5 := FALSE;
END_IF

xMBRun_Global_RESET_HMI					:= wMBRun_StartReset.6;

IF xMBRun_Global_RESET_HMI THEN
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.resetCmd:= TRUE;
	ELSE
		xResetHMI:= TRUE;
	END_IF
	xMBRun_Global_RESET_HMI:= FALSE;
	wMBRun_StartReset.6 := FALSE;
END_IF

xMBStop_Global_START_LongStop_HMI		:= wMBStop_StartReset.6;

IF xMBStop_Global_START_LongStop_HMI THEN
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.abortCmd:= TRUE;
	ELSE
		xAbortHMI:= TRUE;
	END_IF
	xMBStop_Global_START_LongStop_HMI:= FALSE;
	wMBStop_StartReset.6 := FALSE;
END_IF

(* ###################################################################################################################### *)
// Rotator buttons
xMBRun_Rotator_START_HMI					:= wMBRun_StartReset.3;
xMBStop_Rotator_START_HMI					:= wMBStop_StartReset.3;
xMBRun_Rotator_RESET_HMI					:= wMBRun_StartReset.4;
xMBStop_Rotator_START_LongStop_HMI			:= wMBStop_StartReset.4;

IF xMBRun_Rotator_START_HMI THEN
 	xMBRun_Rotator_START_HMI:= FALSE;
	xRotatorStartHMI:= TRUE;
	wMBRun_StartReset.3 := FALSE;
END_IF

IF xMBStop_Rotator_START_HMI THEN
	xMBStop_Rotator_START_HMI:= FALSE;
	xRotatorStopHMI:= TRUE;
	wMBStop_StartReset.3 := FALSE;
END_IF

IF xMBRun_Rotator_RESET_HMI THEN
	xRotatorResetHMI:= TRUE;
	xMBRun_Rotator_RESET_HMI:= FALSE;
	wMBRun_StartReset.4 := FALSE;
END_IF

IF xMBStop_Rotator_START_LongStop_HMI THEN
	xRotatorAbortHMI:= TRUE;
	xMBStop_Rotator_START_LongStop_HMI:= FALSE;
	wMBStop_StartReset.4 := FALSE;
END_IF
