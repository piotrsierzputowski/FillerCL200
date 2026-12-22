__METADATA__
{
  "v3Meta": {
    "objectGuid": "0f7b5c90-efa0-409f-87b1-8ec9ca6fd477",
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
FUNCTION_BLOCK FB_PLC_NozzleDosing
VAR_INPUT
	enable						: BOOL;
	extError					: BOOL;
	initStatus					: BOOL;
	disableLeakDetection		: BOOL;
	volumeMeasureBuffertank		: REAL;
	pressureMeasureBuffertank	: REAL;
	venting						: BOOL;
	param						: PLC_NOZZLE_DOSING_PARAM;
	twin_rLeak					: REAL;		// digital twin: leak of this nozzle while it is closed [pulses/s]
END_VAR
VAR_IN_OUT
	HSCSimFlow					: HSCSimple_TM3;
	nozzleValve					: BOOL;
	pos_valve					: FB_POS_VALVE;	// FIL-60: Burkert of this nozzle
END_VAR
VAR_OUTPUT
	state						: PLC_NOZZLE_DOSING_STATE;
END_VAR
VAR
	rPosValveOffsetTarget		: REAL;	// FIL-60
	distep_FB_NozzleDosing		: E_NozzleDosingStep:= E_NozzleDosingStep.IDLE;
	
	xFirstDose					: BOOL:= TRUE;
	
	dwCalcDose					: DWORD;
	dwPresetDose				: DWORD;
	dwTotalDose					: DWORD;				// preset dose
	dwInitialDose				: DWORD;				// initial dose
	dwMainDose					: DWORD;				// main dose
	
	rCalcDose					: REAL:= 0;
	rPresetDose					: REAL;
	rDeficiencyDose				: REAL;
	rCorrectionCalc				: REAL;
	
	rTotalDose					: REAL;				// preset dose
	rInitialDose				: REAL;				// initial dose
	rMainDose					: REAL;				// main dose
	rCorrectionDose				: REAL;				// correction of dose
	rDoseAtCloseNozzle 			: REAL;	
	rDoseAtEndCorrection		: REAL;		
	rDoseOverFill				: REAL:= 0;
	rDoseDeficiency				: REAL;
	rOldPresetDose				: REAL:= 0;
	rAvgFlowSpeed				: REAL:=0;
	
	TON_DelayCalcCorrection		: TON;
	TON_DelayCycle				: TON;
	TON_CycleTimeout			: TON;
	TON_CycleTimeMesurment		: TON;
	TON_FlowmeterCountError		: TON;
	
	timDelayCalcCorrection		: TIME;
	timDelayCycle				: TIME;
	timMaxTimeCycle				: TIME;
	timDosingTime				: TIME;

	timSimDosingTime			: TIME;
	timSimFirstDose				: TIME;
	timSimTotalDose				: TIME;
	timSimEndDose				: TIME;
	TON_CycleTimeSimulate		: TON;
	TON_WaitForModule			: TON;

	distep_pulseCtrl			: DINT:= 0;
	TON_WaitForRstCnt			: TON;
	xRstPulseCnt				: BOOL;

	TON_CntReset				: TON;
	xStartDosing				: BOOL;
	xStopDosing					: BOOL;
	
	inx							: INT;
	
	oldHSCSimFlowCurrentValue	: DWORD;
	
	
	distep_AvgFlow				: DINT:= 0;
	xStartRunAvgFlow			: BOOL;
	xShowAwgFlow				: BOOL;
	timNozzleOpened				: TIME;
	
	TON_NozzleOpenTimeMesurment : TON;
	TON_NozzleOpen				: TON;
	
	// FIL-68: leak detection of the closed nozzle (work_leakDetection)
	distep_LeakDetection		: DINT:= 0;
	xLeakMeasure				: BOOL;		// nozzle closed, no dose running, counter usable
	TON_DelayLeakDetection		: TON;		// after-flow and pressure rise behind the closed nozzle
	TON_CheckFlowLeak			: TON;		// one window (1 s)
	dwLeakWindowStart			: DWORD;	// counter at the start of the window
	dwDeltaLeak					: DWORD;	// pulses in this window
	dwLeakSum					: DWORD;	// pulses since the nozzle closed
	dwLeakWindowMax				: DWORD;	// biggest window of the current sum, to recognise a fading flow
	iLeakWindows				: INT;		// windows with pulses in a row
	iLeakQuiet					: INT;		// windows without pulses in a row
	dwLeakLevel					: DWORD;	// small leak: limit of dwLeakSum
	dwLeakFlowLevel				: DWORD;	// big leak: limit of dwDeltaLeak
	dwFlowCnt					: DWORD;	// flowmeter pulses: HSCSimFlow.CurrentValue, or the digital twin flow model
	// digital twin flow model (twin_xSimInputs)
	twin_rCnt					: REAL;
	twin_rAfter					: REAL;
	twin_rStep					: REAL;
	twin_xValveOld				: BOOL;
	twin_tLast					: TIME;
	twin_rDt					: REAL;
	twin_rRate					: REAL;	// flow at the Burkert position of this nozzle [pulses/s]
	
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
IF NOT(enable) OR extError THEN
	nozzleValve := FALSE;
END_IF
(* ################################################################################################################# *)
// flowmeter pulses (0.1 g each): HSC counter, or in the digital twin a flow model - twin_rRate (tank
// pressure and Burkert position) while the
// nozzle valve is open, twin_rFlowAfter pulses of after-flow once it closes; Sync (counter reset) clears it
IF twin_xSimInputs THEN
	twin_rDt:= TIME_TO_REAL(TIME() - twin_tLast) / 1000.0;
	twin_tLast:= TIME();
	IF twin_rDt > 0.1 THEN
		twin_rDt:= 0.1;
	END_IF
	IF HSCSimFlow.Sync THEN
		twin_rCnt:= 0;
		twin_rAfter:= 0;
	END_IF
	twin_rRate:= twin_rNozDrive * TW_BurkertK(pos_valve.state.actPosition);
	IF nozzleValve THEN
		twin_rCnt:= twin_rCnt + twin_rRate * twin_rDt;
		twin_rAfter:= 0;
	ELSE
		IF twin_xValveOld THEN
			twin_rAfter:= twin_rFlowAfter;
		END_IF
		twin_rStep:= MIN(twin_rAfter, twin_rRate * twin_rDt);
		twin_rCnt:= twin_rCnt + twin_rStep;
		twin_rAfter:= twin_rAfter - twin_rStep;
		IF twin_rNozDrive > 0 THEN	// N open and pressure at the nozzle
			twin_rCnt:= twin_rCnt + twin_rLeak * twin_rDt;
		END_IF
	END_IF
	twin_xValveOld:= nozzleValve;
	dwFlowCnt:= REAL_TO_DWORD(twin_rCnt);
ELSE
	twin_tLast:= TIME();
	dwFlowCnt:= HSCSimFlow.CurrentValue;
END_IF

(* ################################################################################################################# *)
(* ################################################################################################################# *)
work_nozzleDosing ();
work_nozzleOpenAvgFlow ();
work_leakDetection ();
work_param ();
work_state ();


(* ################################################################################################################# *)
(* ################################################################################################################# *)
(* ################################################################################################################# *)
(* ################################################################################################################# *)
state.valve:= nozzleValve;
state.distep_FB_Dosing:= distep_FB_NozzleDosing;

(* ################################################################################################################# *)
(* ################################################################################################################# *)
timDelayCalcCorrection	:= REAL_TO_TIME (param.delayCalcCorrection * 1000);

timMaxTimeCycle			:= REAL_TO_TIME (param.maxTimeCycle * 1000);
timDelayCycle 			:= REAL_TO_TIME (param.delayCycle * 1000); //ToDo Check UNIT!!

timSimDosingTime		:= REAL_TO_TIME (param.simulateTimeCycle * 1000);
timSimFirstDose			:= REAL_TO_TIME (param.simulateTimeCycle * 1000 * param.firstDose);
timSimTotalDose			:= REAL_TO_TIME (param.simulateTimeCycle * 1000 * param.totalDose) - timSimFirstDose;
timSimEndDose			:= timSimDosingTime - timSimFirstDose - timSimTotalDose;

(* ################################################################################################################# *)
(* ################################################################################################################# *)
