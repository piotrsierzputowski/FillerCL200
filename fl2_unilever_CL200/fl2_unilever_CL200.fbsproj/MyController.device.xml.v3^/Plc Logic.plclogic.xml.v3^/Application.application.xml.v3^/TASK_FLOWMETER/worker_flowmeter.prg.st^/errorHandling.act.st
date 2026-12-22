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
	// FIL-68: big leak (or small leak with "Leak detection error" on) -> alarm, valves closed; small leak -> warning only
	IF fillerMachine.nozzleDosing[idxErr].state.err_LeakDetection OR
		(fillerMachine.nozzleDosing[idxErr].state.warn_LeakDetection AND xMBPar_LeakErrON) THEN
		IF (NOT xMBErr_LeakDetection) THEN
			leakNozzleNR:= idxErr;
		END_IF
		xMBErr_LeakDetection:= TRUE;
		fillerMachine.nozzleDosing[idxErr].drive.clr_leakDetectionError ();
		machine.vBurkPos[idxErr].closeValve ();
		machine.vN_ManifoldValve.fastStop ();
		machine.tankPressure.drive.releasePressure ();
	ELSIF fillerMachine.nozzleDosing[idxErr].state.warn_LeakDetection THEN
		IF (NOT xMBErr_LeakDetection) AND (NOT xMBErr_LeakSmall) THEN
			leakNozzleNR:= idxErr;
		END_IF
		xMBErr_LeakSmall:= TRUE;
		fillerMachine.nozzleDosing[idxErr].drive.clr_leakDetectionError ();
	END_IF
	
	IF fillerMachine.nozzleDosing[idxErr].state.err_DosingCycle OR fillerMachine.nozzleDosing[idxErr].state.err_FlowmeterCount THEN
		xMBErr_TampTime:=TRUE;
		idxStat:=idxErr;
		fillerMachine.nozzleDosing[idxErr].drive.clr_error ();
	END_IF
END_FOR

// FIL-68: number of the leaking nozzle for the HMI, 0 after the alarm / warning is cleared
IF (NOT xMBErr_LeakDetection) AND (NOT xMBErr_LeakSmall) THEN
	leakNozzleNR:= 0;
END_IF
wMB_LeakNozzleNR:= INT_TO_WORD(leakNozzleNR);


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


IF  fillerMachine.nozzleDosing[1].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N01_06.4 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.4 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.4 := FALSE;	wMBDos_Err1_N01_06.4 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[2].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N01_06.5 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.5 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.5 := FALSE;	wMBDos_Err1_N01_06.5 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[3].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N01_06.6 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.6 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.6 := FALSE;	wMBDos_Err1_N01_06.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[4].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N01_06.7 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.7 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.7 := FALSE;	wMBDos_Err1_N01_06.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[5].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N01_06.8 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.8 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.8 := FALSE;	wMBDos_Err1_N01_06.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[6].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N01_06.9 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.9 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.9 := FALSE;	wMBDos_Err1_N01_06.9 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[7].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N07_12.4 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.4 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.4 := FALSE;	wMBDos_Err1_N07_12.4 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[8].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N07_12.5 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.5 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.5 := FALSE;	wMBDos_Err1_N07_12.5 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[9].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N07_12.6 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.6 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.6 := FALSE;	wMBDos_Err1_N07_12.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[10].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N07_12.7 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.7 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.7 := FALSE;	wMBDos_Err1_N07_12.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[11].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N07_12.8 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.8 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.8 := FALSE;	wMBDos_Err1_N07_12.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[12].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N07_12.9 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.9 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.9 := FALSE;	wMBDos_Err1_N07_12.9 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[13].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N13_18.4 := TRUE;	END_IF	
IF wMBDos_Err1Reset_N13_18.4 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.4 := FALSE;	wMBDos_Err1_N13_18.4 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[14].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N13_18.5 := TRUE;	END_IF
IF wMBDos_Err1Reset_N13_18.5 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.5 := FALSE;	wMBDos_Err1_N13_18.5 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[15].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N13_18.6 := TRUE;	END_IF
IF wMBDos_Err1Reset_N13_18.6 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.6 := FALSE;	wMBDos_Err1_N13_18.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[16].state.err_FlowmeterCount 	THEN	wMBDos_Err1_N13_18.7 := TRUE;	END_IF
IF wMBDos_Err1Reset_N13_18.7 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.7 := FALSE;	wMBDos_Err1_N13_18.7 := FALSE;		END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[1].state.err_DosingCycle 		THEN	wMBDos_Err1_N01_06.10 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.10 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.10 := FALSE;	wMBDos_Err1_N01_06.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[2].state.err_DosingCycle 		THEN	wMBDos_Err1_N01_06.11 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.11 OR machine.io.in.KeyReset							THEN	wMBDos_Err1Reset_N01_06.11 := FALSE;	wMBDos_Err1_N01_06.11 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[3].state.err_DosingCycle 		THEN	wMBDos_Err1_N01_06.12 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.12 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.12 := FALSE;	wMBDos_Err1_N01_06.12 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[4].state.err_DosingCycle 		THEN	wMBDos_Err1_N01_06.13 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.13 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.13 := FALSE;	wMBDos_Err1_N01_06.13 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[5].state.err_DosingCycle 		THEN	wMBDos_Err1_N01_06.14 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.14 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.14 := FALSE;	wMBDos_Err1_N01_06.14 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[6].state.err_DosingCycle 		THEN	wMBDos_Err1_N01_06.15 := TRUE;	END_IF
IF wMBDos_Err1Reset_N01_06.15 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N01_06.15 := FALSE;	wMBDos_Err1_N01_06.15 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[7].state.err_DosingCycle 		THEN	wMBDos_Err1_N07_12.10 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.10 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.10 := FALSE;	wMBDos_Err1_N07_12.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[8].state.err_DosingCycle 		THEN	wMBDos_Err1_N07_12.11 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.11 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.11 := FALSE;	wMBDos_Err1_N07_12.11 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[9].state.err_DosingCycle 		THEN	wMBDos_Err1_N07_12.12 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.12 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.12 := FALSE;	wMBDos_Err1_N07_12.12 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[10].state.err_DosingCycle 		THEN	wMBDos_Err1_N07_12.13 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.13 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.13 := FALSE;	wMBDos_Err1_N07_12.13 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[11].state.err_DosingCycle 		THEN	wMBDos_Err1_N07_12.14 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.14 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.14 := FALSE;	wMBDos_Err1_N07_12.14 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[12].state.err_DosingCycle 		THEN	wMBDos_Err1_N07_12.15 := TRUE;	END_IF
IF wMBDos_Err1Reset_N07_12.15 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N07_12.15 := FALSE;	wMBDos_Err1_N07_12.15 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[13].state.err_DosingCycle 		THEN	wMBDos_Err1_N13_18.10 := TRUE;	END_IF
IF wMBDos_Err1Reset_N13_18.10 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.10 := FALSE;	wMBDos_Err1_N13_18.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[14].state.err_DosingCycle 		THEN	wMBDos_Err1_N13_18.11 := TRUE;	END_IF
IF wMBDos_Err1Reset_N13_18.11 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.11 := FALSE;	wMBDos_Err1_N13_18.11 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[15].state.err_DosingCycle 		THEN	wMBDos_Err1_N13_18.12 := TRUE;	END_IF
IF wMBDos_Err1Reset_N13_18.12 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.12 := FALSE;	wMBDos_Err1_N13_18.12 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[16].state.err_DosingCycle 		THEN	wMBDos_Err1_N13_18.13 := TRUE;	END_IF
IF wMBDos_Err1Reset_N13_18.13 OR machine.io.in.KeyReset 							THEN	wMBDos_Err1Reset_N13_18.13 := FALSE;	wMBDos_Err1_N13_18.13 := FALSE;		END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[1].state.err_CalcCorrection 	THEN	wMBDos_Err2_N01_06.6 := TRUE;	END_IF
IF wMBDos_Err2Reset_N01_06.6 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N01_06.6 := FALSE;	wMBDos_Err2_N01_06.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[2].state.err_CalcCorrection 	THEN	wMBDos_Err2_N01_06.7 := TRUE;	END_IF
IF wMBDos_Err2Reset_N01_06.7 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N01_06.7 := FALSE;	wMBDos_Err2_N01_06.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[3].state.err_CalcCorrection 	THEN	wMBDos_Err2_N01_06.8 := TRUE;	END_IF
IF wMBDos_Err2Reset_N01_06.8 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N01_06.8 := FALSE;	wMBDos_Err2_N01_06.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[4].state.err_CalcCorrection 	THEN	wMBDos_Err2_N01_06.9 := TRUE;	END_IF
IF wMBDos_Err2Reset_N01_06.9 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N01_06.9 := FALSE;	wMBDos_Err2_N01_06.9 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[5].state.err_CalcCorrection 	THEN	wMBDos_Err2_N01_06.10 := TRUE;	END_IF
IF wMBDos_Err2Reset_N01_06.10 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N01_06.10 := FALSE;	wMBDos_Err2_N01_06.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[6].state.err_CalcCorrection	THEN	wMBDos_Err2_N01_06.11 := TRUE;	END_IF
IF wMBDos_Err2Reset_N01_06.11 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N01_06.11 := FALSE;	wMBDos_Err2_N01_06.11 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[7].state.err_CalcCorrection 	THEN	wMBDos_Err2_N07_12.6 := TRUE;	END_IF
IF wMBDos_Err2Reset_N07_12.6 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N07_12.6 := FALSE;	wMBDos_Err2_N07_12.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[8].state.err_CalcCorrection 	THEN	wMBDos_Err2_N07_12.7 := TRUE;	END_IF
IF wMBDos_Err2Reset_N07_12.7 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N07_12.7 := FALSE;	wMBDos_Err2_N07_12.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[9].state.err_CalcCorrection 	THEN	wMBDos_Err2_N07_12.8 := TRUE;	END_IF
IF wMBDos_Err2Reset_N07_12.8 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N07_12.8 := FALSE;	wMBDos_Err2_N07_12.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[10].state.err_CalcCorrection 	THEN	wMBDos_Err2_N07_12.9 := TRUE;	END_IF
IF wMBDos_Err2Reset_N07_12.9 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N07_12.9 := FALSE;	wMBDos_Err2_N07_12.9 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[11].state.err_CalcCorrection 	THEN	wMBDos_Err2_N07_12.10 := TRUE;	END_IF
IF wMBDos_Err2Reset_N07_12.10 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N07_12.10 := FALSE;	wMBDos_Err2_N07_12.10 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[12].state.err_CalcCorrection 	THEN	wMBDos_Err2_N07_12.11 := TRUE;	END_IF
IF wMBDos_Err2Reset_N07_12.11 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N07_12.11 := FALSE;	wMBDos_Err2_N07_12.11 := FALSE;		END_IF

(* ###################################################################################################################### *)
IF  fillerMachine.nozzleDosing[13].state.err_CalcCorrection 	THEN	wMBDos_Err2_N13_18.6 := TRUE;	END_IF
IF wMBDos_Err2Reset_N13_18.6 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N13_18.6 := FALSE;	wMBDos_Err2_N13_18.6 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[14].state.err_CalcCorrection 	THEN	wMBDos_Err2_N13_18.7 := TRUE;	END_IF
IF wMBDos_Err2Reset_N13_18.7 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N13_18.7 := FALSE;	wMBDos_Err2_N13_18.7 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[15].state.err_CalcCorrection 	THEN	wMBDos_Err2_N13_18.8 := TRUE;	END_IF
IF wMBDos_Err2Reset_N13_18.8 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N13_18.8 := FALSE;	wMBDos_Err2_N13_18.8 := FALSE;		END_IF

IF  fillerMachine.nozzleDosing[16].state.err_CalcCorrection 	THEN	wMBDos_Err2_N13_18.9 := TRUE;	END_IF
IF wMBDos_Err2Reset_N13_18.9 OR machine.io.in.KeyReset 							THEN	wMBDos_Err2Reset_N13_18.9 := FALSE;	wMBDos_Err2_N13_18.9 := FALSE;		END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
