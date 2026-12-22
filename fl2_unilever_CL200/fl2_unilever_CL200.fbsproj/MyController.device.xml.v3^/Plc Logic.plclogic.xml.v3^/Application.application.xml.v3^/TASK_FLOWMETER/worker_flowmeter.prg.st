__METADATA__
{
  "v3Meta": {
    "objectGuid": "b4903e4a-5ce5-4886-bbd5-43c47f1d02ad",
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
PROGRAM worker_flowmeter
(*
	Purpose     : Handles per-nozzle flowmeter dosing: nozzle open/close, counter reset, correction, parameters, manual mode, errors and statistics.
	Task        : Fastest (cyclic)
*)
VAR
	R_TRIG_StartDosing: R_TRIG;
	
	xCntEnable		: BOOL;
	xCntRst			: BOOL;
	xCntRstAll		: BOOL;
	TON_ClrCntRst	: TON;
	
	xClrCorDosing: BOOL;
	
	rTotalDose : REAL;
	
	rNozzleCorr : ARRAY[1..MAX_NR_NOZZLES] OF REAL;
	rInitialDose : REAL;
	rMainDose : REAL;
	rDosDelayCalcCorrection : REAL;
	rDosingCorrFactor : REAL;
	rDosDelayCycle : REAL;
	rDosMaxTimeCycle : REAL;
	
	idxNozzle : INT;
	idxStat : INT;
	idxErr	: INT;
	
	inx     : UINT;
	
	distep_checkDoseChange	: DINT:= 0;
	rOldTotalDose			: REAL;
	
	leakNozzleNR			: INT;		// FIL-68: leaking nozzle, 0 = none -> wMB_LeakNozzleNR
	rLeakLevel				: REAL:= 50;	// FIL-68: small leak [pulses since the nozzle closed], 1 pulse = 0.1 g; to be set after tests on the machine
	rLeakFlow				: REAL:= 200;	// FIL-68: big leak [pulses in 1 s]; to be set after tests on the machine
	
	timLeakDelay			: TIME:= T#1S;	// FIL-68: from the closed nozzle to the start of the measurement
	timLeakPressure			: TIME:= T#3S;	// FIL-68: N open and pressure in tolerance for this long before the measurement
	TON_LeakPressureOk		: TON;
	
	xClrLeakError	: BOOL;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
worker_festo_io ();

FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[idxNozzle].opened:= machine.io.out.Nozzle[idxNozzle];
	
	IF fillerMachine.nozzles[idxNozzle].open THEN
		fillerMachine.nozzleDosing[idxNozzle].drive.openNozzle(FALSE);
		fillerMachine.nozzles[idxNozzle].open:=FALSE;
	END_IF
	
	IF fillerMachine.nozzles[idxNozzle].close THEN
		fillerMachine.nozzleDosing[idxNozzle].drive.closeNozzle();
		fillerMachine.nozzles[idxNozzle].close:=FALSE;
	END_IF
END_FOR

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
cntRst();
clrCor();
param();
manual();
FBhandling();
errorHandling();
statistics();

// FIL-04: write the CPX outputs after the dosing FBs, so valve commands leave in the same cycle.
worker_festo_out ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
