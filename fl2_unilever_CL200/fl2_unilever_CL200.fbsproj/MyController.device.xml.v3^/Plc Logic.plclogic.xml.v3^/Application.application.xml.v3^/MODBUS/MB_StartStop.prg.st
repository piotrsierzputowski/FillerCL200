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
// START/STOP  from HMI
xMBRun_START_HMI					:= R40053.0;
xMBStop_START_HMI					:= R40054.0;

xMB_START_HMI:= machine.state.active;

(* ###################################################################################################################### *)
//TON_StartPulse(IN:= ETH_FillerToCapper_StartPulse OR ETH_FillerToCDP_StartPulse, PT:= T#2S, Q=> , ET=> );
//IF TON_StartPulse.Q THEN
//	ETH_FillerToCapper_StartPulse:= FALSE;	
//	ETH_FillerToCDP_StartPulse:= FALSE;
//END_IF

//TON_StopPulse(IN:= ETH_FillerToCapper_StopPulse OR ETH_FillerToCDP_StopPulse, PT:= T#1S, Q=> , ET=> );
//IF TON_StopPulse.Q THEN
//	ETH_FillerToCapper_StopPulse:= FALSE;
//	ETH_FillerToCDP_StopPulse:= FALSE;	
//END_IF



//machine.config.capperStart				:= FALSE;
//machine.config.cdpStart					:= TRUE;
//machine.config.capperStop				:= FALSE;
//machine.config.cdpStop					:= TRUE;

(* ###################################################################################################################### *)
IF xMBRun_START_HMI (*OR (ETH_CapperToFiller_StartPulse AND machine.config.startFromCapper)*) THEN
 	xMBRun_START_HMI:= FALSE;
	xStartHMI:= TRUE;
	R40053:= R40053 AND ( 2#1111_1111_1111_1110);
END_IF

(* ###################################################################################################################### *)


(* ###################################################################################################################### *)
IF xMBStop_START_HMI (*OR (ETH_CapperToFiller.alarmStopNextMachine AND machine.state.active AND (NOT machine.state.stoping)) OR
 		(ETH_CDPToFiller.alarmStopNextMachine AND machine.state.active AND (NOT machine.state.stoping)) OR
			xGlobalSTOP OR ETH_LabellerToFiller_stopByCounterDown*) THEN
	xMBStop_START_HMI:= FALSE;
	xStopHMI:= TRUE;
	R40054:= R40054 AND ( 2#1111_1111_1111_1110);
END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_RESET_HMI					:= R40053.1;

IF xMBRun_RESET_HMI THEN
	iResetCnt:= iResetCnt + 1;
//	IF (NOT machine.state.active) THEN
//		machine.cmd.init:= TRUE;
//	END_IF
	xResetHMI:= TRUE;
	xMBRun_RESET_HMI:= FALSE;
	R40053:= R40053 AND ( 2#1111_1111_1111_1101);
END_IF




(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStop_START_LongStop_HMI			:= R40054.1;

IF xMBStop_START_LongStop_HMI THEN
	iLongStopCnt:= iLongStopCnt + 1;
	//CLR_INIT ();
	xAbortHMI:= TRUE;
	xMBStop_START_LongStop_HMI:= FALSE;
	R40054:= R40054 AND ( 2#1111_1111_1111_1101);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*IF ETH_CapperToFiller_StopPulse THEN
	machine.state.stoping:= TRUE;	
END_IF*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStr_TransparentMode		:= R40051.11;

xMB_TransparentMode:= machine.state.transparentMode;
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMBStr_TransparentMode THEN
	xMBStr_TransparentMode:= FALSE;
	IF machine.state.initializationStatus THEN
		IF (NOT machine.state.transparentMode) THEN
			machine.state.firstCycle:= TRUE;
		END_IF
		machine.state.transparentMode:= (NOT machine.state.transparentMode);	
	ELSE
		machine.state.transparentMode:= FALSE;
	END_IF
	R40051:= R40051 AND ( 2#1111_0111_1111_1111);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
