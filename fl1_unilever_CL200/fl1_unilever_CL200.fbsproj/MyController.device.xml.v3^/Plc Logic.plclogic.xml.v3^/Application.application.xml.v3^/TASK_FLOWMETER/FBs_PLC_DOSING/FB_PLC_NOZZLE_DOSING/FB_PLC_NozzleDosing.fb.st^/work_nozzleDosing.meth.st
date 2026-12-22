__METADATA__
{
  "v3Meta": {
    "objectGuid": "5ebbe34f-aff3-4d7d-9f83-6992a69c718e",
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
METHOD work_nozzleDosing : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
TON_CycleTimeMesurment(IN:= state.dosing, PT:= T#60S, Q=> , ET=> );


(* ################################################################################################################# *)
HSCSimFlow.Sync:= state.cntReset;
TON_CntReset(IN:= state.cntReset, PT:= T#50MS, Q=> , ET=> ); //ToDo, avoid unnecessary
IF TON_CntReset.Q THEN
	state.cntReset:= FALSE;	
END_IF

(* ################################################################################################################# *)
// FIL-60 (from CL100): Burkert position change during dosing. While the counter is between posValveLowFlow and
// posValveHighFlow of the preset dose, the Burkert is opened more by posValveOffset (worker_positioner_valves adds
// state.rPosValveOffset to workPosition). Outside the band and after the valve closed the offset is 0 again.
// The offset is kept apart from correctionValves, so the automatic correction neither learns nor clears it.
// After an abort (STOP) only the offset is zeroed - no setPosition, the Burkert may have been closed by errorHandling.
IF (distep_FB_NozzleDosing = E_NozzleDosingStep.DOSING) AND (param.posValveOffset <> 0) AND (param.posValveHighFlow > param.posValveLowFlow) AND
	(DWORD_TO_REAL(HSCSimFlow.CurrentValue) >= rPresetDose * param.posValveLowFlow) AND
	(DWORD_TO_REAL(HSCSimFlow.CurrentValue) <= rPresetDose * param.posValveHighFlow) THEN
	rPosValveOffsetTarget:= param.posValveOffset;
ELSE
	rPosValveOffsetTarget:= 0;
END_IF
IF rPosValveOffsetTarget <> state.rPosValveOffset THEN
	state.rPosValveOffset:= rPosValveOffsetTarget;
	IF (distep_FB_NozzleDosing = E_NozzleDosingStep.DOSING) OR (distep_FB_NozzleDosing = E_NozzleDosingStep.CLOSE_VALVE) THEN
		pos_valve.setPosition();
	END_IF
END_IF


(* ################################################################################################################# *)
(* ################################################################################################################# *)
CASE distep_FB_NozzleDosing OF
	
(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.IDLE:
state.flow_Rdy := TRUE;
IF enable AND (NOT extError) AND xStartDosing THEN
	state.cntReset:= FALSE;
	state.runing:= TRUE;
	state.inCycle:= TRUE;
	state.flow_Rdy := FALSE;
	state.done := FALSE;
	state.rDoseOverFill:= 0;
	state.rDosingEndValue:= 0;
	distep_FB_NozzleDosing:= E_NozzleDosingStep.START;
ELSIF xStartDosing AND ((NOT enable) OR extError) THEN
	xStartDosing:= FALSE;
	state.flow_Rdy := FALSE;
END_IF

(* ################################################# *)
E_NozzleDosingStep.START:
distep_FB_NozzleDosing:= E_NozzleDosingStep.CHECK_PRESET;

(* ################################################# *)
E_NozzleDosingStep.CHECK_PRESET:
IF rPresetDose < 0 OR rPresetDose < rDoseDeficiency THEN
	state.err_CalcCorrection:= TRUE;
	state.doneNotOk:= TRUE;	// FIL-52: product NOT_OK, the other nozzles go on
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;	
ELSIF xFirstDose THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.CALC_FIRST_DOSE;
ELSE
	distep_FB_NozzleDosing:= E_NozzleDosingStep.CALC_NEXT_DOSE;
END_IF

(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.CALC_FIRST_DOSE:
rCalcDose := rPresetDose - rDoseDeficiency;
IF (rCalcDose < 0) OR rPresetDose < rCorrectionDose THEN
	rCalcDose:= 0;
	state.err_CalcCorrection:= TRUE;
	state.doneNotOk:= TRUE;	// FIL-52: product NOT_OK, the other nozzles go on
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;	
END_IF
rOldPresetDose := rPresetDose;
distep_FB_NozzleDosing:= E_NozzleDosingStep.RESET_TIMERS;

(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.CALC_NEXT_DOSE:
IF (rCalcDose + rPresetDose - rOldPresetDose) > 0 AND
	(rPresetDose <> rOldPresetDose) 
THEN
	rCalcDose:= rCalcDose + rPresetDose - rOldPresetDose;
END_IF
rOldPresetDose := rPresetDose;
distep_FB_NozzleDosing:= E_NozzleDosingStep.RESET_TIMERS;
 
(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.RESET_TIMERS:
TON_DelayCycle(IN:= FALSE, PT:= , Q=> , ET=> );
TON_CycleTimeout(IN:= FALSE, PT:= , Q=> , ET=> );
TON_CycleTimeMesurment(IN:= FALSE, PT:= , Q=> , ET=> );
TON_FlowmeterCountError(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCycle.Q) AND (NOT TON_CycleTimeout.Q) AND (NOT TON_CycleTimeMesurment.Q) AND (NOT TON_FlowmeterCountError.Q) THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.CHECK_CYCLE_DELAY;	
END_IF

(* ################################################# *)
E_NozzleDosingStep.CHECK_CYCLE_DELAY:
IF (param.delayCycle = 0) THEN 
	state.cntReset:= TRUE;
	distep_FB_NozzleDosing:= E_NozzleDosingStep.WAIT_COUNTER_RESET;	
ELSE
	distep_FB_NozzleDosing:= E_NozzleDosingStep.CYCLE_DELAY;
END_IF

(* ################################################# *)
E_NozzleDosingStep.CYCLE_DELAY:
TON_DelayCycle(IN:= TRUE, PT:= timDelayCycle, Q=> , ET=> );
IF TON_DelayCycle.Q THEN
	state.cntReset:= TRUE;
	distep_FB_NozzleDosing:= E_NozzleDosingStep.WAIT_COUNTER_RESET;	
END_IF

(* ################################################# *)
E_NozzleDosingStep.WAIT_COUNTER_RESET:
IF (HSCSimFlow.CurrentValue < 100) THEN
	state.cntReset:= FALSE;
	distep_FB_NozzleDosing:= E_NozzleDosingStep.SETTLE_RESET;
ELSIF (NOT xStartDosing) THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
ELSIF extError OR (NOT enable) THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
END_IF

(* ################################################# *)
E_NozzleDosingStep.SETTLE_RESET:
TON_DelayCycle(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCycle.Q) THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.SETTLE;	
END_IF

(* ################################################# *)
E_NozzleDosingStep.SETTLE:
TON_DelayCycle(IN:= TRUE, PT:= T#50MS, Q=> , ET=> );
IF xStopDosing THEN
	// FIL-52: stopped by the dosing module before the valve opened
	state.doneNotOk:= TRUE;
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
ELSIF TON_DelayCycle.Q THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.OPEN_VALVE;	
END_IF

(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.OPEN_VALVE:
nozzleValve:= TRUE;
state.dosing:= TRUE;
state.flowLatchWC:= FALSE;
state.flowNC:= TRUE;
state.flowWC:= FALSE;
distep_FB_NozzleDosing:= E_NozzleDosingStep.DOSING;

(* ################################################# *)
E_NozzleDosingStep.DOSING:
TON_CycleTimeout (IN:= TRUE, PT:= timMaxTimeCycle, Q=> , ET=> );

IF HSCSimFlow.CurrentValue = oldHSCSimFlowCurrentValue THEN
	TON_FlowmeterCountError (IN:= TRUE, PT:= T#500MS, Q=> , ET=> );	// FIL-68: no pulses with the nozzle open -> err_FlowmeterCount
ELSE
	TON_FlowmeterCountError (IN:= FALSE, PT:= , Q=> , ET=> );	
END_IF
oldHSCSimFlowCurrentValue := HSCSimFlow.CurrentValue;

IF (HSCSimFlow.CurrentValue > dwInitialDose) AND (HSCSimFlow.CurrentValue < dwMainDose) THEN
	state.flowWC:= TRUE;
	state.flowLatchWC:= TRUE;
ELSE
	state.flowWC:= FALSE;
END_IF
IF  (HSCSimFlow.CurrentValue <= dwInitialDose) OR (HSCSimFlow.CurrentValue >= dwMainDose) THEN
	state.flowNC:= TRUE;	
ELSE
	state.flowNC:= FALSE;
END_IF

IF (HSCSimFlow.CurrentValue >= dwCalcDose) THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.CLOSE_VALVE;
ELSIF (HSCSimFlow.CurrentValue >= dwPresetDose) THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.CLOSE_VALVE;
ELSIF TON_CycleTimeout.Q THEN
 	nozzleValve:= FALSE;
	state.err_DosingCycle:= TRUE;
	state.doneNotOk:= TRUE;	// FIL-52: product NOT_OK, the other nozzles go on
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
ELSIF TON_FlowmeterCountError.Q THEN
 	nozzleValve:= FALSE;
	state.err_FlowmeterCount:= TRUE;
	state.doneNotOk:= TRUE;	// FIL-52: product NOT_OK, the other nozzles go on
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
ELSIF xStopDosing THEN
	// FIL-52: stopped by the dosing module (cycle timeout) - product NOT_OK
	nozzleValve:= FALSE;
	state.doneNotOk:= TRUE;
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
ELSIF extError OR (NOT enable) THEN
	nozzleValve:= FALSE;
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
END_IF

(* ################################################# *)
E_NozzleDosingStep.CLOSE_VALVE:
nozzleValve:= FALSE;
state.valveClosed:= TRUE;	// FIL-07: the filler may move on, the correction below runs in the background
state.flowWC:= FALSE;
distep_FB_NozzleDosing:= E_NozzleDosingStep.VALVE_CLOSED;

(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.VALVE_CLOSED:
// nozzle closed ,  delay to calc
rDoseAtCloseNozzle := DWORD_TO_REAL(HSCSimFlow.CurrentValue);
state.dosingStat[state.inxStat].rNozzleCloseDose:= rDoseAtCloseNozzle/10;
distep_FB_NozzleDosing:= E_NozzleDosingStep.CORR_DELAY_RESET;
 
(* ################################################# *)
E_NozzleDosingStep.CORR_DELAY_RESET:
TON_DelayCalcCorrection(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCalcCorrection.Q) THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.CORR_DELAY;	
END_IF

(* ################################################# *)
E_NozzleDosingStep.CORR_DELAY:
TON_DelayCalcCorrection(IN:= TRUE, PT:= timDelayCalcCorrection, Q=> , ET=> );
IF TON_DelayCalcCorrection.Q THEN
	distep_FB_NozzleDosing:= E_NozzleDosingStep.READ_FINAL_DOSE;	
ELSIF extError THEN	
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
END_IF

(* ################################################# *)
E_NozzleDosingStep.READ_FINAL_DOSE:
rDoseAtEndCorrection := DWORD_TO_REAL(HSCSimFlow.CurrentValue);
distep_FB_NozzleDosing:= E_NozzleDosingStep.CALC_OVERFILL;

(* ################################################# *)
E_NozzleDosingStep.CALC_OVERFILL:
rDoseOverFill := rDoseAtEndCorrection - rDoseAtCloseNozzle;
distep_FB_NozzleDosing:= E_NozzleDosingStep.CALC_CORRECTION;

(* ################################################# *)
E_NozzleDosingStep.CALC_CORRECTION:
rCorrectionCalc:= (param.dosingCorrFactor * (rPresetDose - rDoseOverFill - rCalcDose)); 
distep_FB_NozzleDosing:= E_NozzleDosingStep.CHECK_CORRECTION;

(* ################################################# *)
E_NozzleDosingStep.CHECK_CORRECTION:
IF extError THEN	
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;
ELSIF ((rCalcDose + rCorrectionCalc) <= 0 AND rCorrectionCalc < 0) OR 
	((rCalcDose + rCorrectionCalc) <= DWORD_TO_REAL(dwInitialDose) AND rCorrectionCalc < 0) OR
	(rDoseAtCloseNozzle > rDoseAtEndCorrection)
THEN
	state.err_CalcCorrection:= TRUE;
	state.doneNotOk:= TRUE;	// FIL-52: product NOT_OK, the other nozzles go on
	distep_FB_NozzleDosing:= E_NozzleDosingStep.STOP;	
ELSE
	distep_FB_NozzleDosing:= E_NozzleDosingStep.APPLY_CORRECTION;
END_IF

(* ################################################# *)
E_NozzleDosingStep.APPLY_CORRECTION:
state.dosingStat[state.inxStat].rCalcDose:= rCalcDose/10;
rCalcDose:= rCalcDose + rCorrectionCalc;
distep_FB_NozzleDosing:= E_NozzleDosingStep.STORE_DOSING_TIME;

(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.STORE_DOSING_TIME:
timDosingTime:= TON_CycleTimeMesurment.ET;
state.dosing:= FALSE;
distep_FB_NozzleDosing:= E_NozzleDosingStep.STORE_STATS;

(* ################################################# *)
E_NozzleDosingStep.STORE_STATS:
state.dosingStat[state.inxStat].rActDose:= rDoseAtEndCorrection/10;
state.dosingStat[state.inxStat].rOverfill:= rDoseOverFill/10;
state.dosingStat[state.inxStat].rCycleTime:= TIME_TO_REAL(timDosingTime)/1000;

state.rDosingEndValue		:= state.dosingStat[state.inxStat].rActDose;
state.rDosingOvrValue		:= state.dosingStat[state.inxStat].rOverfill;
state.rDosingCalcValue		:= state.dosingStat[state.inxStat].rCalcDose;

distep_FB_NozzleDosing:= E_NozzleDosingStep.NEXT_STAT_INDEX;

(* ################################################# *)
E_NozzleDosingStep.NEXT_STAT_INDEX:
IF (state.inxStat < 10) THEN
	state.inxStat:= state.inxStat + 1;
ELSE
	state.inxStat:= 1;	
END_IF
distep_FB_NozzleDosing:= E_NozzleDosingStep.CYCLE_END;

(* ################################################# *)
E_NozzleDosingStep.CYCLE_END:
distep_FB_NozzleDosing:= E_NozzleDosingStep.DONE;

(* ################################################################ *)
(* ################################################# *)
E_NozzleDosingStep.DONE:
state.runing:= FALSE;
state.inCycle:= FALSE;
state.done:= TRUE;
xStartDosing:= FALSE;
xFirstDose:= FALSE;
distep_FB_NozzleDosing:= E_NozzleDosingStep.IDLE;

(* ################################################# *)
(* ################################################# *)
E_NozzleDosingStep.STOP:
xStartDosing:= FALSE;
nozzleValve:= FALSE;
state.runing:= FALSE;
state.inCycle:= FALSE;
state.done:= FALSE;
state.dosing:= FALSE;
state.cntReset:= FALSE;
state.flowNC:= FALSE;
state.flowWC := FALSE;
distep_FB_NozzleDosing:= E_NozzleDosingStep.IDLE;

END_CASE

(* ################################################################################################################# *)
