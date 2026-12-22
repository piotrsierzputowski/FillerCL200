__METADATA__
{
  "v3Meta": {
    "objectGuid": "d1ef650d-51dd-4e11-b8c5-7a06f6c76643",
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
METHOD work_leakDetection : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
// FIL-68: flowmeter pulses while the nozzle is closed = leak. Measured from the end of a dose to the start of the next one.
// Big leak:   dwLeakFlowLevel pulses within one window (1 s) -> state.err_LeakDetection, at once.
// Small leak: dwLeakLevel pulses since the nozzle closed and pulses in the last 3 windows -> state.warn_LeakDetection.
// 10 windows without a pulse: the flow has stopped, the sum starts from 0 (single pulses do not add up for hours).
// Fading flow (window below 3/4 of the biggest one) = liquid, air and hoses compressed after the nozzle closed, not a leak: the sum starts from 0.
// Pressure rise (N just opened, tank not at pressure): blocked by disableLeakDetection, see FBhandling.
// A limit of 0 switches its check off.
xLeakMeasure:= param.leakDetectionON AND (NOT disableLeakDetection) AND (NOT extError) AND
	(NOT nozzleValve) AND (NOT xStartDosing) AND (distep_FB_NozzleDosing = E_NozzleDosingStep.IDLE) AND (NOT state.cntReset) AND
	((volumeMeasureBuffertank > 5) OR ((distep_LeakDetection <> 0) AND (volumeMeasureBuffertank >= 4)));
IF (NOT xLeakMeasure) THEN
	distep_LeakDetection:= 0;
END_IF

(* ################################################################################################################# *)
CASE distep_LeakDetection OF

(* ################################################# *)
0: // Wait until the nozzle is closed and no dose is running, go to 10
IF xLeakMeasure THEN
	TON_DelayLeakDetection(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_LeakDetection:= 10;
END_IF

(* ################################################# *)
10: // Wait for the end of the after-flow, go to 20
TON_DelayLeakDetection(IN:= TRUE, PT:= param.leakDetectionDelay, Q=> , ET=> );
IF TON_DelayLeakDetection.Q THEN
	distep_LeakDetection:= 20;
END_IF

(* ################################################# *)
20: // Start of the measurement: clear the sum, go to 30
dwLeakWindowStart:= HSCSimFlow.CurrentValue;
dwDeltaLeak:= 0;
dwLeakSum:= 0;
dwLeakWindowMax:= 0;
iLeakWindows:= 0;
iLeakQuiet:= 0;
distep_LeakDetection:= 30;

(* ################################################# *)
30: // Reset the window timer, go to 40
TON_CheckFlowLeak(IN:= FALSE, PT:= , Q=> , ET=> );
distep_LeakDetection:= 40;

(* ################################################# *)
40: // Window: big leak -> error, go to 0; end of the window -> add to the sum, check the small leak, go to 30
TON_CheckFlowLeak(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF HSCSimFlow.CurrentValue < dwLeakWindowStart THEN
	distep_LeakDetection:= 20;	// counter was reset
ELSE
	dwDeltaLeak:= HSCSimFlow.CurrentValue - dwLeakWindowStart;
	IF (dwLeakFlowLevel > 0) AND (dwDeltaLeak >= dwLeakFlowLevel) THEN
		state.err_LeakDetection:= TRUE;
		distep_LeakDetection:= 0;
	ELSIF TON_CheckFlowLeak.Q THEN
		dwLeakWindowStart:= dwLeakWindowStart + dwDeltaLeak;
		IF (dwDeltaLeak * 4 + 8) < (dwLeakWindowMax * 3) THEN	// + 8: 2 pulses of tolerance for very small flows
			dwLeakSum:= 0;		// fading flow
			iLeakWindows:= 0;
			dwLeakWindowMax:= dwDeltaLeak;
		ELSE
			dwLeakSum:= dwLeakSum + dwDeltaLeak;
			dwLeakWindowMax:= MAX(dwLeakWindowMax, dwDeltaLeak);
			iLeakWindows:= MIN(iLeakWindows + 1, 3);
		END_IF
		IF dwDeltaLeak > 0 THEN
			iLeakQuiet:= 0;
		ELSE
			iLeakWindows:= 0;
			iLeakQuiet:= MIN(iLeakQuiet + 1, 10);
		END_IF
		IF (dwLeakLevel > 0) AND (dwLeakSum >= dwLeakLevel) AND (iLeakWindows >= 3) THEN
			state.warn_LeakDetection:= TRUE;
			dwLeakSum:= 0;
			iLeakWindows:= 0;
		ELSIF iLeakQuiet >= 10 THEN
			dwLeakSum:= 0;
			dwLeakWindowMax:= 0;
		END_IF
		distep_LeakDetection:= 30;
	END_IF
END_IF

END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)
