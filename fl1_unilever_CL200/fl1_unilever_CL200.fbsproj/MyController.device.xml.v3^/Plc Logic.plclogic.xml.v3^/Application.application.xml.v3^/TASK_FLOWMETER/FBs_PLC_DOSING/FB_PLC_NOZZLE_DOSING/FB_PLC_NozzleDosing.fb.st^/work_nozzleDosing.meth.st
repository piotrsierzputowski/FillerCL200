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
(* ################################################################################################################# *)
CASE distep_FB_NozzleDosing OF
	
(* ################################################################ *)
(* ################################################# *)
0:
state.flow_Rdy := TRUE;
IF enable AND (NOT extError) AND xStartDosing THEN
	state.cntReset:= FALSE;
	state.runing:= TRUE;
	state.inCycle:= TRUE;
	state.flow_Rdy := FALSE;
	state.done := FALSE;
	state.rDoseOverFill:= 0;
	state.rDosingEndValue:= 0;
	distep_FB_NozzleDosing:= 10;
ELSIF xStartDosing AND ((NOT enable) OR extError) THEN
	xStartDosing:= FALSE;
	state.flow_Rdy := FALSE;
END_IF

(* ################################################# *)
10:
distep_FB_NozzleDosing:= 20;

(* ################################################# *)
20:
IF rPresetDose < 0 OR rPresetDose < rDoseDeficiency THEN
	state.err_CalcCorrection:= TRUE;
	distep_FB_NozzleDosing:= 5000;	
//ELSIF venting  THEN
//	distep_FB_NozzleDosing:= 150;
ELSIF xFirstDose THEN
	distep_FB_NozzleDosing:= 100;
ELSE
	distep_FB_NozzleDosing:= 200;
END_IF

(* ################################################################ *)
(* ################################################# *)
100:
rCalcDose := rPresetDose - rDoseDeficiency;
IF (rCalcDose < 0) OR rPresetDose < rCorrectionDose THEN
	rCalcDose:= 0;
	state.err_CalcCorrection:= TRUE;
	distep_FB_NozzleDosing:= 5000;	
END_IF
rOldPresetDose := rPresetDose;
distep_FB_NozzleDosing:= 300;

(* ################################################################ *)
(* ################################################# *)
200:
IF (rCalcDose + rPresetDose - rOldPresetDose) > 0 AND
	(rPresetDose <> rOldPresetDose) 
THEN
	rCalcDose:= rCalcDose + rPresetDose - rOldPresetDose;
END_IF
rOldPresetDose := rPresetDose;
distep_FB_NozzleDosing:= 300;
 
(* ################################################################ *)
(* ################################################# *)
300:
//state.dosingStat[state.inxStat].rActTankLevel:= volumeMeasureBuffertank;
//state.dosingStat[state.inxStat].rActTankPressure:= pressureMeasureBuffertank;
TON_DelayCycle(IN:= FALSE, PT:= , Q=> , ET=> );
TON_CycleTimeout(IN:= FALSE, PT:= , Q=> , ET=> );
TON_CycleTimeMesurment(IN:= FALSE, PT:= , Q=> , ET=> );
TON_FlowmeterCountError(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCycle.Q) AND (NOT TON_CycleTimeout.Q) AND (NOT TON_CycleTimeMesurment.Q) AND (NOT TON_FlowmeterCountError.Q) THEN
	distep_FB_NozzleDosing:= 310;	
END_IF

(* ################################################# *)
310:
IF (param.delayCycle = 0) THEN 
	state.cntReset:= TRUE;
	distep_FB_NozzleDosing:= 330;	
ELSE
	distep_FB_NozzleDosing:= 320;
END_IF

(* ################################################# *)
320:
TON_DelayCycle(IN:= TRUE, PT:= timDelayCycle, Q=> , ET=> );
IF TON_DelayCycle.Q THEN
	state.cntReset:= TRUE;
	distep_FB_NozzleDosing:= 330;	
END_IF

(* ################################################# *)
330:
IF (HSCSimFlow.CurrentValue < 100) THEN
	state.cntReset:= FALSE;
	distep_FB_NozzleDosing:= 340;
ELSIF (NOT xStartDosing) THEN
	distep_FB_NozzleDosing:= 5000;
ELSIF extError OR (NOT enable) THEN
	distep_FB_NozzleDosing:= 5000;
END_IF

(* ################################################# *)
340:
TON_DelayCycle(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCycle.Q) THEN
	distep_FB_NozzleDosing:= 350;	
END_IF

(* ################################################# *)
350:
TON_DelayCycle(IN:= TRUE, PT:= T#50MS, Q=> , ET=> );
IF TON_DelayCycle.Q THEN
	distep_FB_NozzleDosing:= 400;	
END_IF

(* ################################################################ *)
(* ################################################# *)
400:
nozzleValve:= TRUE;
state.dosing:= TRUE;
state.flowLatchWC:= FALSE;
state.flowNC:= TRUE;
state.flowWC:= FALSE;
distep_FB_NozzleDosing:= 410;

(* ################################################# *)
410:
TON_CycleTimeout (IN:= TRUE, PT:= timMaxTimeCylce, Q=> , ET=> );

IF HSCSimFlow.CurrentValue = oldHSCSimFlowCurrentValue THEN
	TON_FlowmeterCountError (IN:= FALSE, PT:= T#500MS, Q=> , ET=> );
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
	distep_FB_NozzleDosing:= 420;
ELSIF (HSCSimFlow.CurrentValue >= dwPresetDose) THEN
	distep_FB_NozzleDosing:= 420;
ELSIF TON_CycleTimeout.Q THEN
 	nozzleValve:= FALSE;
	state.err_DosingCycle:= TRUE;
	distep_FB_NozzleDosing:= 5000;
ELSIF TON_FlowmeterCountError.Q THEN
 	nozzleValve:= FALSE;
	state.err_FlowmeterCount:= TRUE;
	distep_FB_NozzleDosing:= 5000;
ELSIF extError OR (NOT enable) THEN
	nozzleValve:= FALSE;
	distep_FB_NozzleDosing:= 5000;
END_IF

(* ################################################# *)
420:
nozzleValve:= FALSE;
state.flowWC:= FALSE;
distep_FB_NozzleDosing:= 1000;

(* ################################################################ *)
(* ################################################# *)
1000:
// nozzle closed ,  delay to calc
rDoseAtCloseNozzle := DWORD_TO_REAL(HSCSimFlow.CurrentValue);
state.dosingStat[state.inxStat].rNozzleCloseDose:= rDoseAtCloseNozzle/10;
distep_FB_NozzleDosing:= 1010;
 
(* ################################################# *)
1010:
TON_DelayCalcCorrection(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCalcCorrection.Q) THEN
	distep_FB_NozzleDosing:= 1020;	
END_IF

(* ################################################# *)
1020:
TON_DelayCalcCorrection(IN:= TRUE, PT:= timDelayCalcCorrection, Q=> , ET=> );
IF TON_DelayCalcCorrection.Q THEN
	distep_FB_NozzleDosing:= 1030;	
ELSIF extError THEN	
	distep_FB_NozzleDosing:= 5000;
END_IF

(* ################################################# *)
1030:
rDoseAtEndCorrection := DWORD_TO_REAL(HSCSimFlow.CurrentValue);
distep_FB_NozzleDosing:= 1040;

(* ################################################# *)
1040:
rDoseOverFill := rDoseAtEndCorrection - rDoseAtCloseNozzle;
distep_FB_NozzleDosing:= 1050;

(* ################################################# *)
1050:
rCorrectionCalc:= (param.dosingCorrFactor * (rPresetDose - rDoseOverFill - rCalcDose)); 
distep_FB_NozzleDosing:= 1060;

(* ################################################# *)
1060:
IF extError THEN	
	distep_FB_NozzleDosing:= 5000;
ELSIF ((rCalcDose + rCorrectionCalc) <= 0 AND rCorrectionCalc < 0) OR 
	((rCalcDose + rCorrectionCalc) <= DWORD_TO_REAL(dwInitialDose) AND rCorrectionCalc < 0) OR
	(rDoseAtCloseNozzle > rDoseAtEndCorrection)
THEN
	state.err_CalcCorrection:= TRUE;
	distep_FB_NozzleDosing:= 5000;	
ELSE
	distep_FB_NozzleDosing:= 1080;
END_IF

(* ################################################# *)
1080:
state.dosingStat[state.inxStat].rCalcDose:= rCalcDose/10;
rCalcDose:= rCalcDose + rCorrectionCalc;// + rCorrectionDose;
distep_FB_NozzleDosing:= 1100;

(* ################################################################ *)
(* ################################################# *)
1100:
timDosingTime:= TON_CycleTimeMesurment.ET;
state.dosing:= FALSE;
distep_FB_NozzleDosing:= 1110;

(* ################################################# *)
1110:
state.dosingStat[state.inxStat].rActDose:= rDoseAtEndCorrection/10;
//state.dosingStat[state.inxStat].rCalcDose:= rCalcDose/10;
state.dosingStat[state.inxStat].rOverfill:= rDoseOverFill/10;
state.dosingStat[state.inxStat].rCycleTime:= TIME_TO_REAL(timDosingTime)/1000;

state.rDosingEndValue		:= state.dosingStat[state.inxStat].rActDose;
state.rDosingOvrValue		:= state.dosingStat[state.inxStat].rOverfill;
state.rDosingCalcValue		:= state.dosingStat[state.inxStat].rCalcDose;

distep_FB_NozzleDosing:= 1120;

(* ################################################# *)
1120:
IF (state.inxStat < 10) THEN
	state.inxStat:= state.inxStat + 1;
ELSE
	state.inxStat:= 1;	
END_IF
distep_FB_NozzleDosing:= 1130;

(* ################################################# *)
1130:
distep_FB_NozzleDosing:= 1500;

(* ################################################################ *)
(* ################################################# *)
1500:
state.runing:= FALSE;
state.inCycle:= FALSE;
state.done:= TRUE;
xStartDosing:= FALSE;
xFirstDose:= FALSE;
distep_FB_NozzleDosing:= 0;

(* ################################################# *)
(* ################################################# *)
5000:
xStartDosing:= FALSE;
nozzleValve:= FALSE;
state.runing:= FALSE;
state.inCycle:= FALSE;
state.done:= FALSE;
state.dosing:= FALSE;
state.cntReset:= FALSE;
state.flowNC:= FALSE;
state.flowWC := FALSE;
distep_FB_NozzleDosing:= 0;

END_CASE

(* ################################################################################################################# *)
