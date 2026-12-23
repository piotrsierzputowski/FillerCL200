__METADATA__
{
  "v3Meta": {
    "objectGuid": "4def409b-3695-40d4-90ed-4dcece01e45b",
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
PROGRAM worker_positioner_valves
(*
	Purpose     : Controls Burkert nozzle positioner valves: setpoints, close-all on safety loss, positions and error mapping.
	Called from : POU_Tank_Main
*)
VAR
	xAllBurkertPosOk		: BOOL;
	
	avgFlow		: ARRAY [1..MAX_NR_NOZZLES] OF REAL;
	idx			: UINT;
	R_TRIG_Dosing	: R_TRIG;
	R_TRIG_Error	: R_TRIG;
	DosingCycleTimeErr	: BOOL;
	R_TRIG_SetCorr	: R_TRIG;
	inx 		: UINT;
	xSetAllBurkert : BOOL;
	rTotalDose	: REAL;
	distep_BurkertOffSafety		: DINT:= 0;
	aiSetpoint				: ARRAY [1..MAX_NR_NOZZLES] OF INT;	// wMB_Burkert<n>Setpoint (mapInputs)
	axErrBurkert			: ARRAY [1..MAX_NR_NOZZLES] OF BOOL;	// error raised this scan -> xMBErr_Nozzle<nn>_Burkert (mapOutputs)
	wMask					: WORD;
	xAnyBurkertTuning		: BOOL;	// FIL-61
END_VAR
VAR CONSTANT	// FIL-19
	BURKERT_MAX_TIME		: REAL := 10.0;		// [s] FB_POS_VALVE param.maxTime
	BURKERT_MIN_POS			: REAL := 130.0;		// [0.1 %] minimum work position (13 %, as in FB_POS_VALVE)
	BURKERT_MAX_POS			: REAL := 1000.0;	// [0.1 %] full open
	DOSING_ERR_CORR_STEP	: REAL := 50.0;		// [0.1 %] valve opened more after a dosing cycle time error
	VENTING_TEST_DOSE		: REAL := 100.0;		// [ml] dose of the test cycles in venting
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
IF NOT machine.config.burkertEn THEN
	 xAllBurkertPosOk:=TRUE;
	 RETURN;
 END_IF

(* ###################################################################################################################### *)
CASE distep_BurkertOffSafety OF
	
0:
IF (NOT machine.safetyStatus.fillerRDY) OR ETH_PDPToFl_SafetyOff THEN
	distep_BurkertOffSafety:= 10;
END_IF

10:
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	machine.vBurkPos[inx].closeValve ();	
END_FOR
distep_BurkertOffSafety:= 20;

20:
IF machine.safetyStatus.fillerRDY AND NOT ETH_PDPToFl_SafetyOff THEN
	distep_BurkertOffSafety:= 0;	
END_IF


END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


xMBRun_BurkertAll_Setpoint:=wMBStr_PositionerAll.15;

IF xMBRun_BurkertAll_Setpoint THEN
	machine.CorrectPositions.ClearCorrection();
	wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].setPosition ();	
	END_FOR
	xMBRun_BurkertAll_Setpoint:=FALSE;
	wMBStr_PositionerAll.15 := FALSE;
END_IF


(* ###################################################################################################################### *)

xMBClose_BurkertAll:=wMBStr_PositionerAll.8;

IF xMBClose_BurkertAll THEN
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].closeValve ();	
	END_FOR
	xMBClose_BurkertAll:=FALSE;
	wMBStr_PositionerAll.8 := FALSE;
END_IF

(* ###################################################################################################################### *)

xMBOpen_BurkertAll:=wMBStr_PositionerAll.9;

IF xMBOpen_BurkertAll OR xPositionerValvesOpenAll THEN
	xPositionerValvesOpenAll:=FALSE;
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].openValve ();	
	END_FOR
	xMBOpen_BurkertAll:=FALSE;
	wMBStr_PositionerAll.9 := FALSE;
END_IF


(* ###################################################################################################################### *)
// HMI, I/O and IO-Link port of each valve -> vBurkPos[n] inputs
mapInputs();

FOR inx:= 1 TO MAX_NR_NOZZLES DO
	// HMI: set position of one valve (wMBStr_PositionerSet1.0..15 = valves 1..16, wMBStr_PositionerSet2.0..15 = valves 17..32)
	wMask:= SHL(WORD#1, (inx - 1) MOD 16);
	IF inx <= 16 THEN
		IF (wMBStr_PositionerSet1 AND wMask) <> 0 THEN
			machine.vBurkPos[inx].setPosition();
			wMBStr_PositionerSet1:= wMBStr_PositionerSet1 AND NOT wMask;
		END_IF
	ELSE
		IF (wMBStr_PositionerSet2 AND wMask) <> 0 THEN
			machine.vBurkPos[inx].setPosition();
			wMBStr_PositionerSet2:= wMBStr_PositionerSet2 AND NOT wMask;
		END_IF
	END_IF

	machine.vBurkPos[inx].param.maxTime:= BURKERT_MAX_TIME;
	IF machine.safetyStatus.fillerRDY THEN
		machine.vBurkPos[inx].param.workPosition:= (aiSetpoint[inx] + wMB_BurkertAllSetPoint + machine.correctionValves[inx]
			+ fillerMachine.nozzleDosing[inx].state.rPosValveOffset) / 10.0;	// FIL-60: offset during dosing
	ELSE
		machine.vBurkPos[inx].param.workPosition:= 0;
	END_IF

	machine.vBurkPos[inx](active:= machine.state.active);

	axErrBurkert[inx]:= FALSE;
	IF machine.vBurkPos[inx].state.error OR machine.vBurkPos[inx].state.commErr OR machine.vBurkPos[inx].state.posErr THEN
		axErrBurkert[inx]:= machine.safetyStatus.fillerRDY;
		machine.vBurkPos[inx].clrErrors();
	END_IF
END_FOR

// vBurkPos[n] outputs -> I/O, HMI actual position, alarms
mapOutputs();

(* ###################################################################################################################### *)
xAllBurkertPosOk:= TRUE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	xAllBurkertPosOk:= xAllBurkertPosOk AND machine.vBurkPos[inx].state.posOk;
END_FOR

// FIL-61: FL2 (worker_ethip_params) writes the Burkert parameters of FL1 again when the autotune is finished
xAnyBurkertTuning:= FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	xAnyBurkertTuning:= xAnyBurkertTuning OR machine.vBurkPos[inx].sw.XTune;
END_FOR
ETH_FL1ToFL2_BurkertTuning:= xAnyBurkertTuning;

(* ###################################################################################################################### *)
FOR idx :=1 TO MAX_NR_NOZZLES DO
	IF fillerMachine.arrCycleTime[idx] > 0 THEN
		avgFlow[idx]:=fillerMachine.nozzleDosing[idx].state.dosingStat[1].rCalcDose/(fillerMachine.arrCycleTime[idx]);
	ELSE
		avgFlow[idx]:=0;
	END_IF
END_FOR

xMBPar_BurkertCorrection_Enable:=wMBPar_Options3.5;

IF xMBPar_BurkertCorrection_Enable AND xMBPar_DosingON  THEN
	R_TRIG_Dosing(CLK:=fillerMachine.dosingModule.state.done);
	IF R_TRIG_Dosing.Q AND NOT machine.fillerAutoVenting.state.testCyclesRunning THEN
		FOR idx :=1 TO MAX_NR_NOZZLES DO
			fillerMachine.arrCycleTime[idx]:=fillerMachine.nozzleDosing[idx].state.rOpenNozzleTime;
			IF fillerMachine.arrCycleTime[idx] > 0 THEN
				avgFlow[idx]:=fillerMachine.nozzleDosing[idx].state.dosingStat[1].rCalcDose/(fillerMachine.arrCycleTime[idx]);
			ELSE
				avgFlow[idx]:=0;
			END_IF
		END_FOR
		machine.CorrectPositions.StartCorrection();
	END_IF
	
	DosingCycleTimeErr:=FALSE;
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		IF fillerMachine.nozzleDosing[inx].state.err_DosingCycle THEN
			DosingCycleTimeErr:=TRUE;
		END_IF	
	END_FOR
	R_TRIG_Error(CLK:=DosingCycleTimeErr);
	IF R_TRIG_Error.Q THEN
		FOR inx:= 1 TO MAX_NR_NOZZLES DO
			IF fillerMachine.nozzleDosing[inx].state.err_DosingCycle THEN
				// dosing cycle time error: open the Burkert more by DOSING_ERR_CORR_STEP, not above maxCorr
				machine.correctionValves[inx]:=MIN(machine.correctionValves[inx] + DOSING_ERR_CORR_STEP, machine.CorrectPositions.param.maxCorr);
			END_IF	
		END_FOR
	END_IF
	
	R_TRIG_SetCorr(CLK:= xPositionerValvesSetoPositionAll);
	IF R_TRIG_SetCorr.Q THEN
		FOR inx:= 1 TO MAX_NR_NOZZLES DO
			machine.vBurkPos[inx].setPosition();	
		END_FOR
	END_IF
ELSE
	machine.CorrectPositions.ClearCorrection();
END_IF

rTotalDose := UDINT_TO_REAL(WORD_TO_UDINT(wMB_Plc_TotalDoseL) + WORD_TO_UDINT(wMB_Plc_TotalDoseH) * UDINT#65536);

machine.CorrectPositions.param.deadband:=wMB_PosValveCorrDeadband;

IF xMB_AutoVentingStart AND machine.fillerAutoVenting.state.firstNozzleTestCycles THEN
	machine.CorrectPositions.param.dosingTime:= (VENTING_TEST_DOSE * 10.0)/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;
	machine.CorrectPositions.param.dose:= VENTING_TEST_DOSE;
ELSIF xMB_AutoVentingStart AND NOT machine.fillerAutoVenting.state.firstNozzleTestCycles THEN
	machine.CorrectPositions.param.dosingTime:= (VENTING_TEST_DOSE * 10.0)/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;
	machine.CorrectPositions.param.dose:= VENTING_TEST_DOSE;
ELSE
	machine.CorrectPositions.param.dosingTime:=WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;
machine.CorrectPositions.param.dose:= UDINT_TO_REAL((WORD_TO_UDINT(wMB_Plc_TotalDoseL) + WORD_TO_UDINT(wMB_Plc_TotalDoseH) * UDINT#65536)/10);
END_IF

machine.CorrectPositions.param.positionChange:=wMB_PosValveCorrDeltaPos;
machine.CorrectPositions.param.positionChangeProduction:=wMB_PosValveDeltaPosProduction;
machine.CorrectPositions.param.minCorr:= BURKERT_MIN_POS - WORD_TO_REAL(wMB_BurkertAllSetPoint);
machine.CorrectPositions.param.maxCorr:= BURKERT_MAX_POS - WORD_TO_REAL(wMB_BurkertAllSetPoint);

machine.CorrectPositions(
	nozzleOpenTimeActual:= fillerMachine.arrCycleTime,
	param:=machine.CorrectPositions.param,
	Correction := machine.correctionValves,
	vBurkPos:= machine.vBurkPos,
	ProductionMode:= fl_production,
	SetPositionAll:=xPositionerValvesSetoPositionAll);
	
