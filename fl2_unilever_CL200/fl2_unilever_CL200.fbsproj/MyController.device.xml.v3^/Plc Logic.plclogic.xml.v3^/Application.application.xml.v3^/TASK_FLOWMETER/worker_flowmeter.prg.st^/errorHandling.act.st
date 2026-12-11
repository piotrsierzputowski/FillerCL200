__METADATA__
{
  "v3Meta": {
    "objectGuid": "18b82bf8-b11b-4387-ae5a-c4c2d0a800c9",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
FOR idxErr:=1 TO machine.config.iNozzleNumbers DO
	IF fillerMachine.nozzleDosing[idxErr].state.err_LeakDetection THEN
		leakNozzleNR:= idxErr;
		xMBErr_LeakDetection:= TRUE;
		fillerMachine.nozzleDosing[idxErr].drive.clr_error ();
		machine.vBurkPos[idxErr].closeValve ();
		machine.vN_ManifoldValve.fastStop ();
		machine.tankPressure.drive.releasePressure ();
	END_IF
	
	IF fillerMachine.nozzleDosing[idxErr].state.err_DosingCycle OR fillerMachine.nozzleDosing[idxErr].state.err_FlowmeterCount THEN
		xMBErr_TampTime:=TRUE;
		idxStat:=idxErr;
		fillerMachine.nozzleDosing[idxErr].drive.clr_error ();
	END_IF
END_FOR


(* ###################################################################################################################### *)
machine.leakDetectionModule.param.detectionTime:= 10.0;
machine.leakDetectionModule.param.minPressureDiff:= 0.5;

machine.leakDetectionModule.drive(
	volumeMeasureBuffertank:= rVolumeMeasureBuffertank_L,
	pressureMeasureBuffertank:= rPressureMeasureBuffertank_Bar, 
	xAlarm:= machine.state.globalAlarm, 
	param:= machine.leakDetectionModule.param, 
	tankPressure:= machine.tankPressure, 
	tankVolume:= machine.tankVolume, 
	nozzles:= fillerMachine.nozzles, 
	vN_ManifoldValve:= machine.vN_ManifoldValve,
	state=> machine.leakDetectionModule.state);

IF machine.leakDetectionModule.state.error_leak THEN
	xMBErr_LeakDetection:= TRUE;
	machine.leakDetectionModule.drive.clearError ();
END_IF

(* ###################################################################################################################### *)


IF  fillerMachine.nozzleDosing[1].state.err_FlowmeterCount 	THEN	R46003.4 := TRUE;	END_IF
IF R46051.4 OR xIn_KeyReset 							THEN	R46051.4 := FALSE;	R46003.4 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[2].state.err_FlowmeterCount 	THEN	R46003.5 := TRUE;	END_IF
IF R46051.5 OR xIn_KeyReset 							THEN	R46051.5 := FALSE;	R46003.5 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[3].state.err_FlowmeterCount 	THEN	R46003.6 := TRUE;	END_IF
IF R46051.6 OR xIn_KeyReset 							THEN	R46051.6 := FALSE;	R46003.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[4].state.err_FlowmeterCount 	THEN	R46003.7 := TRUE;	END_IF
IF R46051.7 OR xIn_KeyReset 							THEN	R46051.7 := FALSE;	R46003.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[5].state.err_FlowmeterCount 	THEN	R46003.8 := TRUE;	END_IF
IF R46051.8 OR xIn_KeyReset 							THEN	R46051.8 := FALSE;	R46003.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[6].state.err_FlowmeterCount 	THEN	R46003.9 := TRUE;	END_IF
IF R46051.9 OR xIn_KeyReset 							THEN	R46051.9 := FALSE;	R46003.9 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[7].state.err_FlowmeterCount 	THEN	R46203.4 := TRUE;	END_IF
IF R46251.4 OR xIn_KeyReset 							THEN	R46251.4 := FALSE;	R46203.4 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[8].state.err_FlowmeterCount 	THEN	R46203.5 := TRUE;	END_IF
IF R46251.5 OR xIn_KeyReset 							THEN	R46251.5 := FALSE;	R46203.5 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[9].state.err_FlowmeterCount 	THEN	R46203.6 := TRUE;	END_IF
IF R46251.6 OR xIn_KeyReset 							THEN	R46251.6 := FALSE;	R46203.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[10].state.err_FlowmeterCount 	THEN	R46203.7 := TRUE;	END_IF
IF R46251.7 OR xIn_KeyReset 							THEN	R46251.7 := FALSE;	R46203.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[11].state.err_FlowmeterCount 	THEN	R46203.8 := TRUE;	END_IF
IF R46251.8 OR xIn_KeyReset 							THEN	R46251.8 := FALSE;	R46203.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[12].state.err_FlowmeterCount 	THEN	R46203.9 := TRUE;	END_IF
IF R46251.9 OR xIn_KeyReset 							THEN	R46251.9 := FALSE;	R46203.9 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[13].state.err_FlowmeterCount 	THEN	R46403.4 := TRUE;	END_IF	
IF R46451.4 OR xIn_KeyReset 							THEN	R46451.4 := FALSE;	R46403.4 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[14].state.err_FlowmeterCount 	THEN	R46403.5 := TRUE;	END_IF
IF R46451.5 OR xIn_KeyReset 							THEN	R46451.5 := FALSE;	R46403.5 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[15].state.err_FlowmeterCount 	THEN	R46403.6 := TRUE;	END_IF
IF R46451.6 OR xIn_KeyReset 							THEN	R46451.6 := FALSE;	R46403.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[16].state.err_FlowmeterCount 	THEN	R46403.7 := TRUE;	END_IF
IF R46451.7 OR xIn_KeyReset 							THEN	R46451.7 := FALSE;	R46403.7 := FALSE;		END_IF
(*
IF  fillerMachine.nozzleDosing[17].state.err_FlowmeterCount 	THEN	R46403.8 := TRUE;	END_IF
IF R46451.8 OR xIn_KeyReset 							THEN	R46451.8 := FALSE;	R46403.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[18].state.err_FlowmeterCount 	THEN	R46403.9 := TRUE;	END_IF
IF R46451.9 OR xIn_KeyReset 							THEN	R46451.9 := FALSE;	R46403.9 := FALSE;		END_IF *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[1].state.err_DosingCycle 		THEN	R46003.10 := TRUE;	END_IF
IF R46051.10 OR xIn_KeyReset 							THEN	R46051.10 := FALSE;	R46003.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[2].state.err_DosingCycle 		THEN	R46003.11 := TRUE;	END_IF
IF R46051.11 OR xIn_KeyReset							THEN	R46051.11 := FALSE;	R46003.11 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[3].state.err_DosingCycle 		THEN	R46003.12 := TRUE;	END_IF
IF R46051.12 OR xIn_KeyReset 							THEN	R46051.12 := FALSE;	R46003.12 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[4].state.err_DosingCycle 		THEN	R46003.13 := TRUE;	END_IF
IF R46051.13 OR xIn_KeyReset 							THEN	R46051.13 := FALSE;	R46003.13 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[5].state.err_DosingCycle 		THEN	R46003.14 := TRUE;	END_IF
IF R46051.14 OR xIn_KeyReset 							THEN	R46051.14 := FALSE;	R46003.14 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[6].state.err_DosingCycle 		THEN	R46003.15 := TRUE;	END_IF
IF R46051.15 OR xIn_KeyReset 							THEN	R46051.15 := FALSE;	R46003.15 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[7].state.err_DosingCycle 		THEN	R46203.10 := TRUE;	END_IF
IF R46251.10 OR xIn_KeyReset 							THEN	R46251.10 := FALSE;	R46203.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[8].state.err_DosingCycle 		THEN	R46203.11 := TRUE;	END_IF
IF R46251.11 OR xIn_KeyReset 							THEN	R46251.11 := FALSE;	R46203.11 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[9].state.err_DosingCycle 		THEN	R46203.12 := TRUE;	END_IF
IF R46251.12 OR xIn_KeyReset 							THEN	R46251.12 := FALSE;	R46203.12 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[10].state.err_DosingCycle 		THEN	R46203.13 := TRUE;	END_IF
IF R46251.13 OR xIn_KeyReset 							THEN	R46251.13 := FALSE;	R46203.13 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[11].state.err_DosingCycle 		THEN	R46203.14 := TRUE;	END_IF
IF R46251.14 OR xIn_KeyReset 							THEN	R46251.14 := FALSE;	R46203.14 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[12].state.err_DosingCycle 		THEN	R46203.15 := TRUE;	END_IF
IF R46251.15 OR xIn_KeyReset 							THEN	R46251.15 := FALSE;	R46203.15 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[13].state.err_DosingCycle 		THEN	R46403.10 := TRUE;	END_IF
IF R46451.10 OR xIn_KeyReset 							THEN	R46451.10 := FALSE;	R46403.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[14].state.err_DosingCycle 		THEN	R46403.11 := TRUE;	END_IF
IF R46451.11 OR xIn_KeyReset 							THEN	R46451.11 := FALSE;	R46403.11 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[15].state.err_DosingCycle 		THEN	R46403.12 := TRUE;	END_IF
IF R46451.12 OR xIn_KeyReset 							THEN	R46451.12 := FALSE;	R46403.12 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[16].state.err_DosingCycle 		THEN	R46403.13 := TRUE;	END_IF
IF R46451.13 OR xIn_KeyReset 							THEN	R46451.13 := FALSE;	R46403.13 := FALSE;		END_IF
(*
IF  fillerMachine.nozzleDosing[17].state.err_DosingCycle 		THEN	R46403.14 := TRUE;	END_IF
IF R46451.14 OR xIn_KeyReset 							THEN	R46451.14 := FALSE;	R46403.14 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[18].state.err_DosingCycle 		THEN	R46403.15 := TRUE;	END_IF
IF R46451.15 OR xIn_KeyReset 							THEN	R46451.15 := FALSE;	R46403.15 := FALSE;		END_IF *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[1].state.err_CalcCorrection 	THEN	R46004.6 := TRUE;	END_IF
IF R46053.6 OR xIn_KeyReset 							THEN	R46053.6 := FALSE;	R46004.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[2].state.err_CalcCorrection 	THEN	R46004.7 := TRUE;	END_IF
IF R46053.7 OR xIn_KeyReset 							THEN	R46053.7 := FALSE;	R46004.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[3].state.err_CalcCorrection 	THEN	R46004.8 := TRUE;	END_IF
IF R46053.8 OR xIn_KeyReset 							THEN	R46053.8 := FALSE;	R46004.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[4].state.err_CalcCorrection 	THEN	R46004.9 := TRUE;	END_IF
IF R46053.9 OR xIn_KeyReset 							THEN	R46053.9 := FALSE;	R46004.9 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[5].state.err_CalcCorrection 	THEN	R46004.10 := TRUE;	END_IF
IF R46053.10 OR xIn_KeyReset 							THEN	R46053.10 := FALSE;	R46004.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[6].state.err_CalcCorrection	THEN	R46004.11 := TRUE;	END_IF
IF R46053.11 OR xIn_KeyReset 							THEN	R46053.11 := FALSE;	R46004.11 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[7].state.err_CalcCorrection 	THEN	R46204.6 := TRUE;	END_IF
IF R46253.6 OR xIn_KeyReset 							THEN	R46253.6 := FALSE;	R46204.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[8].state.err_CalcCorrection 	THEN	R46204.7 := TRUE;	END_IF
IF R46253.7 OR xIn_KeyReset 							THEN	R46253.7 := FALSE;	R46204.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[9].state.err_CalcCorrection 	THEN	R46204.8 := TRUE;	END_IF
IF R46253.8 OR xIn_KeyReset 							THEN	R46253.8 := FALSE;	R46204.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[10].state.err_CalcCorrection 	THEN	R46204.9 := TRUE;	END_IF
IF R46253.9 OR xIn_KeyReset 							THEN	R46253.9 := FALSE;	R46204.9 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[11].state.err_CalcCorrection 	THEN	R46204.10 := TRUE;	END_IF
IF R46253.10 OR xIn_KeyReset 							THEN	R46253.10 := FALSE;	R46204.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[12].state.err_CalcCorrection 	THEN	R46204.11 := TRUE;	END_IF
IF R46253.11 OR xIn_KeyReset 							THEN	R46253.11 := FALSE;	R46204.11 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[13].state.err_CalcCorrection 	THEN	R46404.6 := TRUE;	END_IF
IF R46453.6 OR xIn_KeyReset 							THEN	R46453.6 := FALSE;	R46404.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[14].state.err_CalcCorrection 	THEN	R46404.7 := TRUE;	END_IF
IF R46453.7 OR xIn_KeyReset 							THEN	R46453.7 := FALSE;	R46404.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[15].state.err_CalcCorrection 	THEN	R46404.8 := TRUE;	END_IF
IF R46453.8 OR xIn_KeyReset 							THEN	R46453.8 := FALSE;	R46404.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[16].state.err_CalcCorrection 	THEN	R46404.9 := TRUE;	END_IF
IF R46453.9 OR xIn_KeyReset 							THEN	R46453.9 := FALSE;	R46404.9 := FALSE;		END_IF
(*
IF  fillerMachine.nozzleDosing[17].state.err_CalcCorrection 	THEN	R46404.10 := TRUE;	END_IF
IF R46453.10 OR xIn_KeyReset 							THEN	R46453.10 := FALSE;	R46404.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[18].state.err_CalcCorrection 	THEN	R46404.11 := TRUE;	END_IF
IF R46453.11 OR xIn_KeyReset 							THEN	R46453.11 := FALSE;	R46404.11 := FALSE;		END_IF *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
