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
CASE distep_LeakDetection OF

(* ################################################################ *)
(* ################################################# *)
0:
IF (NOT nozzleValve) AND (NOT dosingCycle) AND param.leakDetectionON AND
	(volumeMeasureBuffertank > 5) AND (NOT disableLeakDetection) THEN
	TON_DelayLeakDetection(IN:= FALSE, PT:= , Q=> , ET=> );
	IF (NOT TON_DelayLeakDetection.Q) THEN
		//state.cntReset:= FALSE;
		distep_LeakDetection:= 10;	
	END_IF
END_IF

(* ################################################# *)
10:
TON_DelayLeakDetection(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF TON_DelayLeakDetection.Q THEN
	//state.cntReset := TRUE;
	distep_LeakDetection:= 30;
ELSIF nozzleValve OR xStartDosing OR disableLeakDetection OR (volumeMeasureBuffertank < 4) THEN
	distep_LeakDetection:= 0;
END_IF

(* ################################################# *)
30:
dwInitLeakValue:= HSCSimFlow.CurrentValue;
oldLeakValue:= HSCSimFlow.CurrentValue;
distep_LeakDetection:= 40;

(* ################################################# *)
40:
TON_CheckFlowLeak(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckFlowLeak.Q) THEN
	distep_LeakDetection:= 50;	
END_IF

(* ################################################# *)
50:
TON_CheckFlowLeak(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_CheckFlowLeak.Q THEN
	distep_LeakDetection:= 60;	
ELSIF nozzleValve OR xStartDosing OR disableLeakDetection OR (volumeMeasureBuffertank < 4) THEN
	distep_LeakDetection:= 0;
END_IF

(* ################################################# *)
60:
diHSCActValue:= DWORD_TO_DINT (HSCSimFlow.CurrentValue);
diInitLeakValue:= DWORD_TO_DINT (dwInitLeakValue);
diDeltaLeak:= diHSCActValue - diInitLeakValue;
IF diDeltaLeak < 0 THEN
	diDeltaLeak:= 0;
END_IF
dwDeltaLeak:= DINT_TO_DWORD (diDeltaLeak);

//dwDeltaLeak:= HSCSimFlow.CurrentValue - dwInitLeakValue;
IF (dwDeltaLeak >= dwLeakFlowLevel) THEN
	distep_LeakDetection:= 70;
ELSE//ELSIF nozzleValve OR xStartDosing OR disableLeakDetection THEN
	distep_LeakDetection:= 30;
END_IF

(* ################################################# *)
70:
IF param.leakDetectionON THEN
	state.err_LeakDetection:= TRUE;
	distep_LeakDetection:= 80;
ELSE
	distep_LeakDetection:= 0;
END_IF
	

(* ################################################# *)
80:
nozzleValve:= FALSE;
IF (NOT state.error) AND (NOT extError) THEN
	distep_LeakDetection:= 0;
END_IF


END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)

