__METADATA__
{
  "v3Meta": {
    "objectGuid": "e8f3c9a0-44f3-4119-8043-f6037a4ed3d3",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
PROGRAM MB_StartStop
(*
	Purpose     : Translates HMI start/stop/reset/abort and transparent-mode commands for filler, FL2 (via Ethernet) and rotator.
	Called from : POU_Slow
*)
VAR
	TON_StartPulse: TON;
	TON_StopPulse: TON;
	R_TRIG_PaxFlowMode: R_TRIG;
	F_TRIG_PaxFlowMode: F_TRIG;
	iResetCnt: INT;
	iLongStopCnt: INT;
	TON_cmdStop: TON;
	TON_StartPulseCDP: TON;
	TON_StopPulseCDP: TON;
	
	iResetGlobalCnt : INT;
	iLongStopGlobalCnt : INT;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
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

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// START/STOP  from HMI
xMBRun_Global_START_HMI				:= wMBRun_StartReset.5;
xMBStop_Global_START_HMI			:= wMBStop_StartReset.5;

(* ###################################################################################################################### *)
IF xMBRun_Global_START_HMI THEN
 	xMBRun_Global_START_HMI:= FALSE;
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.startCmd:= TRUE;
	ELSE
		xStartHMI:= TRUE;
	END_IF
	wMBRun_StartReset.5 := FALSE;
END_IF

(* ###################################################################################################################### *)
IF xMBStop_Global_START_HMI THEN
	xMBStop_Global_START_HMI:= FALSE;
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.stopCmd:= TRUE;
	ELSE
		xStopHMI:= TRUE;
	END_IF
	wMBStop_StartReset.5 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_Global_RESET_HMI					:= wMBRun_StartReset.6;

IF xMBRun_Global_RESET_HMI THEN
	iResetGlobalCnt:= iResetGlobalCnt + 1;
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.resetCmd:= TRUE;
	ELSE
		xResetHMI:= TRUE;
	END_IF
	xMBRun_Global_RESET_HMI:= FALSE;
	wMBRun_StartReset.6 := FALSE;
END_IF

(* ###################################################################################################################### *)
xMBStop_Global_START_LongStop_HMI		:= wMBStop_StartReset.6;

IF xMBStop_Global_START_LongStop_HMI THEN
	iLongStopGlobalCnt:= iLongStopGlobalCnt + 1;
	IF (wMB_Filler2_Mode = 0) THEN
		ETH_FL1ToFL2_Cmd.abortCmd:= TRUE;
	ELSE
		xAbortHMI:= TRUE;
	END_IF
	xMBStop_Global_START_LongStop_HMI:= FALSE;
	wMBStop_StartReset.6 := FALSE;
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// START/STOP  from HMI
xMBRun_START_HMI					:= wMBRun_StartReset.0;
xMBStop_START_HMI					:= wMBStop_StartReset.0;

xMB_START_HMI:= machine.state.active;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBRun_START_HMI THEN
 	xMBRun_START_HMI:= FALSE;
	xStartHMI:= TRUE;
	wMBRun_StartReset.0 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBStop_START_HMI THEN
	xMBStop_START_HMI:= FALSE;
	xStopHMI:= TRUE;
	wMBStop_StartReset.0 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_RESET_HMI					:= wMBRun_StartReset.1;

IF xMBRun_RESET_HMI THEN
	iResetCnt:= iResetCnt + 1;
	xResetHMI:= TRUE;
	xMBRun_RESET_HMI:= FALSE;
	wMBRun_StartReset.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStop_START_LongStop_HMI			:= wMBStop_StartReset.1;

IF xMBStop_START_LongStop_HMI THEN
	iLongStopCnt:= iLongStopCnt + 1;
	xAbortHMI:= TRUE;
	xMBStop_START_LongStop_HMI:= FALSE;
	wMBStop_StartReset.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStr_TransparentMode		:= wMBStr_Production.11;

xMB_TransparentMode:= machine.state.transparentMode;
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBStr_TransparentMode THEN
	xMBStr_TransparentMode:= FALSE;
	IF machine.state.initializationStatus THEN
		IF (NOT machine.state.transparentMode) THEN
			machine.state.firstCycle:= TRUE;	// FIL-30b: as in FL2
		END_IF
		machine.state.transparentMode:= (NOT machine.state.transparentMode);	
	ELSE
		machine.state.transparentMode:= FALSE;
	END_IF
	wMBStr_Production.11 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// START/STOP  from HMI
xMBRun_Rotator_START_HMI					:= wMBRun_StartReset.3;
xMBStop_Rotator_START_HMI					:= wMBStop_StartReset.3;
xMBRun_Rotator_RESET_HMI					:= wMBRun_StartReset.4;
xMBStop_Rotator_START_LongStop_HMI			:= wMBStop_StartReset.4;

(* ###################################################################################################################### *)
IF xMBRun_Rotator_START_HMI THEN
 	xMBRun_Rotator_START_HMI:= FALSE;
	xRotatorStartHMI:= TRUE;
	wMBRun_StartReset.3 := FALSE;
END_IF

(* ###################################################################################################################### *)
IF xMBStop_Rotator_START_HMI THEN
	xMBStop_Rotator_START_HMI:= FALSE;
	xRotatorStopHMI:= TRUE;
	wMBStop_StartReset.3 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBRun_Rotator_RESET_HMI THEN
	xRotatorResetHMI:= TRUE;
	xMBRun_Rotator_RESET_HMI:= FALSE;
	wMBRun_StartReset.4 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBStop_Rotator_START_LongStop_HMI THEN
	xRotatorAbortHMI:= TRUE;
	xMBStop_Rotator_START_LongStop_HMI:= FALSE;
	wMBStop_StartReset.4 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
