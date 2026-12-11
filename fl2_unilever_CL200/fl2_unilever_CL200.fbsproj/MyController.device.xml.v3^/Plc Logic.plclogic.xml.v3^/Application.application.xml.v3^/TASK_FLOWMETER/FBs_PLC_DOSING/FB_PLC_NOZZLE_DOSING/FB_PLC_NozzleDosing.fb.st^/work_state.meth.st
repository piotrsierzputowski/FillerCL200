__METADATA__
{
  "v3Meta": {
    "objectGuid": "34a0a8b7-5136-42c5-84a6-5bb6a3695695",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD work_state
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
state.error:= state.err_DosingCycle OR  state.err_CalcCorrection OR state.err_FlowmeterCount OR state.err_LeakDetection;
  
(* ################################################################################################################# *)
state.rDosingActValue	:= DWORD_TO_REAL (HSCSimFlow.CurrentValue);
state.rActDosingTime	:= TIME_TO_REAL (TON_CycleTimeMesurment.ET) / 1000;
state.rDoseOverFill		:= rDoseOverFill/10;

(*IF state.rDosingActValue > 20 THEN
	state.rHmiDosingActValue := DWORD_TO_REAL(HSCSimFlow.CurrentValue)/10;
ELSE
	state.rHmiDosingActValue := state.rDosingEndValue;	
END_IF*)
IF state.inCycle THEN
	state.rHmiDosingActValue := DWORD_TO_REAL(HSCSimFlow.CurrentValue)/10;
ELSE
	state.rHmiDosingActValue := state.rDosingEndValue;	
END_IF

IF (NOT xShowAwgFlow) THEN
	IF TIME_TO_REAL(timDosingTime) > 0 THEN
		state.rAvgFlowSpeed := state.rDosingEndValue/(TIME_TO_REAL(timDosingTime)/1000);
	ELSE
		state.rAvgFlowSpeed := 0;
	END_IF
ELSE
	IF TIME_TO_REAL(timNozzleOpened) > 0 THEN
		state.rAvgFlowSpeed := state.rNozzleOpenEndValue/(TIME_TO_REAL(timNozzleOpened)/1000);
	ELSE
		state.rAvgFlowSpeed := 0;
	END_IF
END_IF
	
(* ################################################################################################################# *)
state.rNozzleOpenActValue	:= DWORD_TO_REAL (HSCSimFlow.CurrentValue);
state.rActNozzleOpenTime	:= TIME_TO_REAL(TON_NozzleOpenTimeMesurment.ET) / 1000;


(* ################################################################################################################# *)
(* ################################################################################################################# *)
