__METADATA__
{
  "v3Meta": {
    "objectGuid": "a3debaa4-1d9c-4388-9acb-45eeb94bdaf1",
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
FUNCTION_BLOCK FB_AUTO_VENTING
(*
	Purpose     : Auto venting by dose: tank level and pressure, purge request to the CIP station, short opening of manifold ends O, P, R, S,
	              nozzles dose ventingDose in 4 groups of 8 (aiNozzleGroup) into the nozzle cleaning collector (drain J1, J2), test cycles with Burkert correction, final rinse Y, Z.
	Called from : worker_autoVenting
*)
VAR_INPUT
	xAlarm						: BOOL;
	draingValveOpen				: BOOL;
	param						: AUTO_VENTING_PARAM;
	CIP_input					: CIP_IN;
END_VAR

VAR_IN_OUT
	tankVolume					: TANK_VOLUME;
	tankPressure				: TANK_PRESSURE;
	vN_V25_ManifoldValve			: FB_ACTUATOR;
	vJ1_V10_collectorDrainValve			: FB_ACTUATOR;
	vJ2_V11_collectorDrainValve			: FB_ACTUATOR;
	vF_V4_TankDrainValve			: FB_ACTUATOR;
	sealingCleanValve			: FB_ACTUATOR;
	waterRinsingValveY_V31			: FB_ACTUATOR;
	waterRinsingValveZ_V32			: FB_ACTUATOR;
	manifoldvalveO_V26				: FB_ACTUATOR;
	manifoldvalveP_V27				: FB_ACTUATOR;
	manifoldvalveR_V28				: FB_ACTUATOR;
	manifoldvalveS_V29				: FB_ACTUATOR;
	nozzles						: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	CIP_output					: CIP_OUT;
	dosingModule				: PLC_DOSING;
	positionerValves			: ARRAY [1..MAX_NR_NOZZLES] OF FB_POS_VALVE;
	HSCSimFlow				: ARRAY [1..MAX_NR_NOZZLES] OF HSCSimple_TM3;
	correction				: ARRAY [1..MAX_NR_NOZZLES] OF REAL;
END_VAR

VAR_OUTPUT
	state						: AUTO_VENTING_STATE;
END_VAR
VAR
	xStartVenting				: BOOL;
	distep_FB_AutoVenting		: E_VentingStep:= E_VentingStep.IDLE;


	TON_MaxTimeVenting			: TON;
	inx							: INT;

	TON_NozzleOpen				: TON;
	iCycleCount					: INT;

	timFinalRinse				: TIME;
	TON_RinseOn					: TON;
	xDosingTimeErr				: BOOL;
	TON_tankLowLevel			: TON;

	ventingByDosingDone		: BOOL;	// all nozzles of the active group have the dose
	iVentingGroup			: INT;	// active nozzle group 1..4 (aiNozzleGroup)

	ventingFlowChanging		: BOOL;	// FALSE: an open nozzle below the dose had no flow pulses since the last sample
	FlowOldValue			: ARRAY [1..MAX_NR_NOZZLES] OF DWORD;
	TON_FlowSample			: TON;	// flow counters sampled every 1 s
	TON_NoFlow				: TON;	// no flow on an open nozzle for 10 s -> errNoFlow
	TON_RstHSC				: TON;
	TON_DrainFirstPhase		: TON;	// max. time of DRAIN_FIRST_PHASE (20 s), then go on to WAIT_PRESSURE_LEVEL
	adwFlowCnt				: ARRAY [1..MAX_NR_NOZZLES] OF DWORD;	// flowmeter pulses: HSC, or the digital twin flow model
	twin_adwBase			: ARRAY [1..MAX_NR_NOZZLES] OF DWORD;	// digital twin: model count at the venting counter reset
	twin_dwCnt				: DWORD;
	twin_inx				: INT;
END_VAR
VAR CONSTANT
	timLowLevelTolerance	: TIME := T#6S;	// nozzles close when tank low level or CIP purge ready is missing longer than this
	timNoFlow				: TIME := T#10S;	// no flow on an open nozzle below the dose longer than this -> errNoFlow
	// FIL-19
	MAX_LEVEL_FIRST_PHASE	: REAL := 3.0;	// level above this: first mixed phase dropped through F
	MIN_LEVEL_FIRST_PHASE	: REAL := 1.0;	// level below this: end of DRAIN_FIRST_PHASE
	FIRST_TEST_CYCLES		: INT := 5;	// test cycles with nozzle 1 only
	timDrainFirstPhase		: TIME := T#20S;	// max. time of DRAIN_FIRST_PHASE
	timManifoldOpen			: TIME := T#200MS;	// MANIFOLD_x_OPEN
	timRstHSC				: TIME := T#50MS;	// HSC_SYNC_WAIT
	timGroupDoseMax			: TIME := T#180S;	// max. dose time of one group -> errDosingTime
	timFlowSample			: TIME := T#1S;	// flow check period
	timGroupClose			: TIME := T#2S;	// BY_8_DOSE_CLOSE
	timTestDrain			: TIME := T#6S;	// FIRST_TEST_WAIT_DRAIN, TEST_WAIT_DRAIN
	timRinseValves			: TIME := T#3S;	// RINSE_WAIT_VALVES
	timDrainWait			: TIME := T#10S;	// DRAIN_WAIT
	timEndDelay1			: TIME := T#5S;	// END_DELAY_1, ERROR_END_DELAY_1
	timEndDelay2			: TIME := T#10S;	// END_DELAY_2, ERROR_END_DELAY_2
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################################ *)
// flowmeter pulses: HSC counters, or in the digital twin the flow model of FB_PLC_NozzleDosing (state.rDosingActValue),
// counted from the venting counter reset (HSC_SYNC)
FOR twin_inx := 1 TO MAX_NR_NOZZLES DO
	IF twin_xSimInputs THEN
		twin_dwCnt:= REAL_TO_DWORD(fillerMachine.nozzleDosing[twin_inx].state.rDosingActValue);
		IF twin_dwCnt < twin_adwBase[twin_inx] THEN		// model counter reset by the dosing block
			twin_adwBase[twin_inx]:= 0;
		END_IF
		adwFlowCnt[twin_inx]:= twin_dwCnt - twin_adwBase[twin_inx];
	ELSE
		adwFlowCnt[twin_inx]:= HSCSimFlow[twin_inx].CurrentValue;
	END_IF
END_FOR
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timFinalRinse			:= REAL_TO_TIME (param.finalrinse * 1000);

state.step				:= distep_FB_AutoVenting;
(* ################################################################################################################################ *)
IF distep_FB_AutoVenting >= E_VentingStep.TEST_SET_BURKERT AND distep_FB_AutoVenting <= E_VentingStep.RINSE_START THEN
	state.flushing := TRUE;
ELSE
	state.flushing := FALSE;
END_IF
(* ######################################################################################################### *)
IF distep_FB_AutoVenting >= E_VentingStep.TEST_SET_BURKERT AND distep_FB_AutoVenting < E_VentingStep.RINSE_START THEN
	state.testCyclesRunning := TRUE;
ELSE
	state.testCyclesRunning := FALSE;
END_IF
(* ######################################################################################################### *)

(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_AutoVenting OF

(* ################################################# *)
E_VentingStep.IDLE:
state.errNoFlow:=FALSE;
state.errDosingTime:=FALSE;
IF xStartVenting  THEN
	state.done:= FALSE;
	state.runing:= TRUE;
	state.productSum:=0;
	iCycleCount:= param.cycleRepeat;
	distep_FB_AutoVenting:= E_VentingStep.OPEN_POSITIONER_VALVES;
END_IF

(* ################################################# *)
E_VentingStep.OPEN_POSITIONER_VALVES:
FOR inx:=1 TO MAX_NR_NOZZLES DO
	positionerValves[inx].openValve();
END_FOR

tankVolume.drive.runWork ();
tankPressure.drive.releasePressure();
distep_FB_AutoVenting:= E_VentingStep.RELEASE_PRESSURE;

(* ################################################# *)
E_VentingStep.RELEASE_PRESSURE:
tankPressure.drive.releasePressure();

IF tankVolume.state.tankLowLevel THEN // low level: do NOT drop the first phase, wait for minimum level
	IF tankVolume.state.tankMinLevel THEN
		distep_FB_AutoVenting:= E_VentingStep.PRESSURE_START;
	END_IF
ELSE  // no low level: start pressure, drop the first mixed phase through valve F (85, 90), then wait for minimum level
	distep_FB_AutoVenting:= E_VentingStep.PRESSURE_START_DRAIN;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.PRESSURE_START:
tankPressure.drive.start();
distep_FB_AutoVenting:= E_VentingStep.WAIT_PRESSURE_LEVEL;

(* ################################################# *)
E_VentingStep.PRESSURE_START_DRAIN:
tankPressure.drive.start();
distep_FB_AutoVenting:= E_VentingStep.DRAIN_FIRST_PHASE_START;

(* ################################################# *)
E_VentingStep.DRAIN_FIRST_PHASE_START:
IF tankVolume.state.tankActlevel > MAX_LEVEL_FIRST_PHASE THEN
	vF_V4_TankDrainValve.fastStart();
	TON_DrainFirstPhase(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.DRAIN_FIRST_PHASE;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.DRAIN_FIRST_PHASE:
IF NOT vF_V4_TankDrainValve.state.out THEN
	vF_V4_TankDrainValve.fastStart();
END_IF

TON_DrainFirstPhase(IN:= TRUE, PT:= timDrainFirstPhase);

IF (tankVolume.state.tankActlevel < MIN_LEVEL_FIRST_PHASE) OR TON_DrainFirstPhase.Q THEN	// level reached or step takes longer than 20 s
	vF_V4_TankDrainValve.fastStop();
	TON_DrainFirstPhase(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.WAIT_PRESSURE_LEVEL;
ELSIF (NOT xStartVenting) THEN
	TON_DrainFirstPhase(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	TON_DrainFirstPhase(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.WAIT_PRESSURE_LEVEL:
vN_V25_ManifoldValve.fastStart();	// product path tank -> manifold -> nozzles: opened only here, after pressure release and first-phase drain
IF tankPressure.state.xPressureValueOk AND tankVolume.state.tankMinLevel AND tankVolume.state.done AND vN_V25_ManifoldValve.state.outOK THEN
	distep_FB_AutoVenting:= E_VentingStep.WAIT_CIP_PURGE_READY;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.WAIT_CIP_PURGE_READY:
CIP_output.CIP_purge_request:=TRUE;
IF CIP_input.CIP_Purge_ready THEN
	distep_FB_AutoVenting:= E_VentingStep.OPEN_DRAIN_VALVES;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.OPEN_DRAIN_VALVES:
vJ1_V10_collectorDrainValve.fastStart ();
vJ2_V11_collectorDrainValve.fastStart ();
TON_NozzleOpen(IN:= FALSE);
IF vJ1_V10_collectorDrainValve.state.outOK AND vJ2_V11_collectorDrainValve.state.outOK THEN
	distep_FB_AutoVenting:= E_VentingStep.SELECT_MODE;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.SELECT_MODE:
IF param.testCyclesOnly THEN
	IF param.testCycles > 0 THEN
		state.firstNozzleTestCycles:=TRUE;
		FOR inx:=1 TO MAX_NR_NOZZLES DO
			positionerValves[inx].setPosition();
		END_FOR
		iCycleCount:= FIRST_TEST_CYCLES;
		distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_PREPARE;
	ELSE
		distep_FB_AutoVenting:= E_VentingStep.RINSE_START;
	END_IF
ELSE
	TON_NozzleOpen(IN:= FALSE);
	dosingModule.drive.init();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_O_OPEN;
END_IF

/////////////////////////////////////////////////////////// All by dosing
(* ################################################# *)
E_VentingStep.MANIFOLD_O_OPEN:
vJ1_V10_collectorDrainValve.fastStart ();
vJ2_V11_collectorDrainValve.fastStart ();

manifoldvalveO_V26.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveO_V26.inEndSensor, PT:= timManifoldOpen);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveO_V26.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_P_OPEN;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_P_OPEN:
manifoldvalveP_V27.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveP_V27.inEndSensor, PT:= timManifoldOpen);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveP_V27.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_R_OPEN;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_R_OPEN:
manifoldvalveR_V28.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveR_V28.inEndSensor, PT:= timManifoldOpen);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveR_V28.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_S_OPEN;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_S_OPEN:
manifoldvalveS_V29.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveS_V29.inEndSensor, PT:= timManifoldOpen);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveS_V29.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_CLOSE;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_CLOSE:
manifoldvalveO_V26.faststop();
manifoldvalveP_V27.faststop();
manifoldvalveR_V28.faststop();
manifoldvalveS_V29.faststop();
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_MaxTimeVenting(IN:=FALSE);
TON_NoFlow(IN:=FALSE);
TON_FlowSample(IN:=FALSE);
ventingFlowChanging:=TRUE;
dosingModule.drive.init();
distep_FB_AutoVenting:= E_VentingStep.HSC_SYNC;

(* ################################################# *)
E_VentingStep.HSC_SYNC:
iVentingGroup:= 1;
FOR inx := 1 TO MAX_NR_NOZZLES DO
	HSCSimFlow[inx].Sync:= TRUE;
	FlowOldValue[inx]:= 0;
	twin_adwBase[inx]:= REAL_TO_DWORD(fillerMachine.nozzleDosing[inx].state.rDosingActValue);	// digital twin: count from here
	adwFlowCnt[inx]:= 0;
END_FOR
TON_RstHSC(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_RstHSC.Q) THEN
	distep_FB_AutoVenting:= E_VentingStep.HSC_SYNC_WAIT;
END_IF

(* ################################################# *)
E_VentingStep.HSC_SYNC_WAIT:
TON_RstHSC(IN:= TRUE, PT:= timRstHSC, Q=> , ET=> );
IF TON_RstHSC.Q THEN
	FOR inx := 1 TO MAX_NR_NOZZLES DO
		HSCSimFlow[inx].Sync:= FALSE;
	END_FOR
	distep_FB_AutoVenting:= E_VentingStep.BY_8_DOSE_OPEN;
END_IF

(* ################################################# *)
E_VentingStep.BY_8_DOSE_OPEN:
IF tankVolume.state.tankMinLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= (aiNozzleGroup[inx] = iVentingGroup);
		nozzles[inx].close:= (aiNozzleGroup[inx] <> iVentingGroup);
	END_FOR
END_IF
distep_FB_AutoVenting:= E_VentingStep.BY_8_DOSE_WAIT;


(* ################################################# *)
E_VentingStep.BY_8_DOSE_WAIT:
IF NOT vJ1_V10_collectorDrainValve.state.out THEN
	vJ1_V10_collectorDrainValve.fastStart ();
END_IF
IF NOT vJ2_V11_collectorDrainValve.state.out THEN
	vJ2_V11_collectorDrainValve.fastStart ();
END_IF

ventingByDosingDone:=TRUE;

TON_MaxTimeVenting(IN:=CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel AND vJ1_V10_collectorDrainValve.state.outOK AND vJ2_V11_collectorDrainValve.state.outOK,PT:= timGroupDoseMax);	// per group

IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		IF (aiNozzleGroup[inx] = iVentingGroup) AND (adwFlowCnt[inx] < param.ventingDose) THEN
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
		END_IF
	END_FOR
END_IF

FOR inx := 1 TO MAX_NR_NOZZLES DO
	IF (aiNozzleGroup[inx] <> iVentingGroup) OR (adwFlowCnt[inx] > param.ventingDose) THEN
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	ELSE
		ventingByDosingDone := FALSE;
	END_IF
END_FOR

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timLowLevelTolerance, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q OR NOT (vJ1_V10_collectorDrainValve.state.outOK AND vJ2_V11_collectorDrainValve.state.outOK) THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR
END_IF

// no flow: every 1 s check that each open nozzle below the dose got flow pulses; counts only while venting conditions are OK
TON_FlowSample(IN:= TRUE, PT:= timFlowSample);
IF TON_FlowSample.Q THEN
	TON_FlowSample(IN:= FALSE);
	ventingFlowChanging:= TRUE;
	FOR inx := 1 TO MAX_NR_NOZZLES DO
		IF nozzles[inx].open AND (adwFlowCnt[inx] < param.ventingDose) AND (adwFlowCnt[inx] = FlowOldValue[inx]) THEN
			ventingFlowChanging:= FALSE;
		END_IF
		FlowOldValue[inx]:= adwFlowCnt[inx];
	END_FOR
END_IF
TON_NoFlow(IN:= NOT ventingFlowChanging AND CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel AND
	vJ1_V10_collectorDrainValve.state.outOK AND vJ2_V11_collectorDrainValve.state.outOK, PT:= timNoFlow);

IF ventingByDosingDone AND iVentingGroup >= NR_NOZZLE_GROUPS THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOn(IN:=FALSE);
	TON_NoFlow(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.BY_8_DOSE_CLOSE;
ELSIF TON_MaxTimeVenting.Q THEN
	state.errDosingTime := TRUE;
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF TON_NoFlow.Q THEN
	state.errNoFlow := TRUE;
	TON_NoFlow(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF ventingByDosingDone THEN	// next group: time limit and flow check start from zero
	TON_MaxTimeVenting(IN:=FALSE);
	TON_NoFlow(IN:=FALSE);
	TON_FlowSample(IN:=FALSE);
	ventingFlowChanging:=TRUE;
	iVentingGroup:= iVentingGroup + 1;
	distep_FB_AutoVenting:= E_VentingStep.BY_8_DOSE_OPEN;
END_IF

(* ################################################# *)
E_VentingStep.BY_8_DOSE_CLOSE:
TON_NozzleOpen(IN:= TRUE, PT:= timGroupClose , Q=> , ET=> );

FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
manifoldvalveO_V26.fastStop();
manifoldvalveP_V27.fastStop();
manifoldvalveR_V28.fastStop();
manifoldvalveS_V29.fastStop();

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_FB_AutoVenting:= E_VentingStep.DEC_CYCLE_COUNT;
ELSIF (NOT xStartVenting) THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.DEC_CYCLE_COUNT:
IF (iCycleCount > 0) THEN
	iCycleCount:= iCycleCount - 1;
END_IF
distep_FB_AutoVenting:= E_VentingStep.CHECK_CYCLES;

(* ################################################# *)
E_VentingStep.CHECK_CYCLES:
IF iCycleCount > 0 THEN
	distep_FB_AutoVenting:= E_VentingStep.SELECT_MODE;
ELSE
	IF param.testCycles > 0 THEN
		state.firstNozzleTestCycles:=TRUE;
		FOR inx:=1 TO MAX_NR_NOZZLES DO
			positionerValves[inx].setPosition();
		END_FOR
		iCycleCount:= FIRST_TEST_CYCLES;
		distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_PREPARE;
	ELSE
		distep_FB_AutoVenting:= E_VentingStep.RINSE_START;
	END_IF
END_IF

//////////////////////////////////////////////////////////////////////////////Test cycles through nozzle nr 1 to calculate Burkert position
E_VentingStep.FIRST_TEST_PREPARE:

FOR inx:=1 TO MAX_NR_NOZZLES DO
	state.productSum:=state.productSum+adwFlowCnt[inx]/10;
END_FOR

dosingModule.drive.init ();
distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_WAIT_DRAIN;

E_VentingStep.FIRST_TEST_WAIT_DRAIN:
TON_NozzleOpen(IN:= TRUE, PT:= timTestDrain);

IF NOT vJ1_V10_collectorDrainValve.state.out THEN
	vJ1_V10_collectorDrainValve.fastStart ();
END_IF
IF NOT vJ2_V11_collectorDrainValve.state.out THEN
	vJ2_V11_collectorDrainValve.fastStart ();
END_IF

IF TON_NozzleOpen.Q AND CIP_input.CIP_Purge_ready AND  tankVolume.state.tankLowLevel THEN
	TON_NozzleOpen(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_RUN_MODULE;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################ *)
E_VentingStep.FIRST_TEST_RUN_MODULE:
dosingModule.drive.runModule ();
distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_START_DOSING;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ###################################### *)
E_VentingStep.FIRST_TEST_START_DOSING:
dosingModule.drive.start ();
distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_WAIT_DONE;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ###################################### *)
E_VentingStep.FIRST_TEST_WAIT_DONE:
IF dosingModule.state.done THEN
	distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_DEC_COUNT;
ELSIF dosingModule.state.error THEN
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END;
END_IF

IF (NOT xStartVenting) THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.FIRST_TEST_DEC_COUNT:
iCycleCount:= iCycleCount - 1;
distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_CHECK_CYCLES;

(* ################################################# *)
E_VentingStep.FIRST_TEST_CHECK_CYCLES:
IF iCycleCount > 0 THEN
	distep_FB_AutoVenting:= E_VentingStep.FIRST_TEST_PREPARE;
ELSE
	IF param.testCycles > 0 THEN
		state.firstNozzleTestCycles:=FALSE;
		FOR inx:=2 TO MAX_NR_NOZZLES DO
			correction[inx]:=correction[1]; //copy corrections from nozzle 1 to all Burkerts
		END_FOR
		iCycleCount:=param.testCycles;
		distep_FB_AutoVenting:= E_VentingStep.TEST_SET_BURKERT;
	ELSE
		distep_FB_AutoVenting:= E_VentingStep.RINSE_START;
	END_IF
END_IF

////////////////////////////////////////////////////////////////////////////// test cycles

E_VentingStep.TEST_SET_BURKERT:
FOR inx:=1 TO MAX_NR_NOZZLES DO
	positionerValves[inx].setPosition(); //set all Burkerts to the position with the correction calculated on nozzle 1
END_FOR

FOR inx:=1 TO MAX_NR_NOZZLES DO
	state.productSum:=state.productSum+adwFlowCnt[inx]/10;
END_FOR

dosingModule.drive.init ();
distep_FB_AutoVenting:= E_VentingStep.TEST_WAIT_DRAIN;

E_VentingStep.TEST_WAIT_DRAIN:
TON_NozzleOpen(IN:= TRUE, PT:= timTestDrain);

IF NOT vJ1_V10_collectorDrainValve.state.out THEN
	vJ1_V10_collectorDrainValve.fastStart ();
END_IF
IF NOT vJ2_V11_collectorDrainValve.state.out THEN
	vJ2_V11_collectorDrainValve.fastStart ();
END_IF

IF TON_NozzleOpen.Q AND CIP_input.CIP_Purge_ready AND  tankVolume.state.tankLowLevel AND (vJ1_V10_collectorDrainValve.state.outOK AND vJ2_V11_collectorDrainValve.state.outOK) THEN
	TON_NozzleOpen(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.TEST_RUN_MODULE;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################ *)
E_VentingStep.TEST_RUN_MODULE:
dosingModule.drive.runModule ();
distep_FB_AutoVenting:= E_VentingStep.TEST_START_DOSING;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ###################################### *)
E_VentingStep.TEST_START_DOSING:
waterRinsingValveY_V31.fastStart();
waterRinsingValveZ_V32.fastStart();

dosingModule.drive.start ();
distep_FB_AutoVenting:= E_VentingStep.TEST_WAIT_DONE;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ###################################### *)
E_VentingStep.TEST_WAIT_DONE:
IF dosingModule.state.done THEN
	distep_FB_AutoVenting:= E_VentingStep.TEST_DEC_COUNT;
ELSIF dosingModule.state.error THEN
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END;
END_IF

IF (NOT xStartVenting) THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.TEST_DEC_COUNT:
iCycleCount:= iCycleCount - 1;
distep_FB_AutoVenting:= E_VentingStep.TEST_CHECK_CYCLES;

(* ################################################# *)
E_VentingStep.TEST_CHECK_CYCLES:
IF iCycleCount > 0 THEN //next test cycle
	distep_FB_AutoVenting:= E_VentingStep.TEST_SET_BURKERT;
ELSE //all test cycles done
	distep_FB_AutoVenting:= E_VentingStep.RINSE_START;
END_IF

///////////////////////////////////////////////////////////////////////////////////

(* ################################################# *)
E_VentingStep.RINSE_START:
waterRinsingValveY_V31.fastStart();
waterRinsingValveZ_V32.fastStart();

TON_RinseOn(IN:=CIP_input.CIP_Purge_ready,PT:=timFinalRinse);
IF TON_RinseOn.Q THEN
	waterRinsingValveY_V31.fastStop();
	waterRinsingValveZ_V32.fastStop();
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.RINSE_WAIT_VALVES;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.RINSE_WAIT_VALVES:
TON_RinseOn(IN:=TRUE,PT:= timRinseValves);
IF TON_RinseOn.Q AND waterRinsingValveY_V31.state.inOK AND waterRinsingValveZ_V32.state.inOK THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.WAIT_DRAIN_VALVE;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.WAIT_DRAIN_VALVE:
IF draingValveOpen THEN
	distep_FB_AutoVenting:= E_VentingStep.DRAIN_TIMER_RESET;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.DRAIN_TIMER_RESET:
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_NozzleOpen.Q) THEN
	distep_FB_AutoVenting:= E_VentingStep.DRAIN_WAIT;
END_IF
E_VentingStep.DRAIN_WAIT:
TON_NozzleOpen(IN:= TRUE, PT:= timDrainWait, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	distep_FB_AutoVenting:= E_VentingStep.FINISH_PREPARE;
ELSIF (NOT draingValveOpen) THEN
	distep_FB_AutoVenting:= E_VentingStep.RINSE_WAIT_VALVES;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF


(* ################################################# *)
(* ################################################# *)
E_VentingStep.FINISH_PREPARE:
sealingCleanValve.fastStop ();
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_NozzleOpen.Q) THEN
	distep_FB_AutoVenting:= E_VentingStep.CLOSE_VALVES;
END_IF

(* ################################################# *)
E_VentingStep.CLOSE_VALVES:
vJ1_V10_collectorDrainValve.fastStop ();
vJ2_V11_collectorDrainValve.fastStop ();
waterRinsingValveY_V31.fastStop();
waterRinsingValveZ_V32.fastStop();
CIP_output.CIP_purge_request:=FALSE;
state.runing:= FALSE;
state.done:= TRUE;
distep_FB_AutoVenting:= E_VentingStep.END;


(* ################################################# *)
E_VentingStep.END:
CIP_output.CIP_purge_request:=FALSE;
TON_NozzleOpen(IN:= FALSE);
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_V25_ManifoldValve.fastStop();
waterRinsingValveY_V31.fastStop();
waterRinsingValveZ_V32.fastStop();
manifoldvalveO_V26.fastStop();
manifoldvalveP_V27.fastStop();
manifoldvalveR_V28.fastStop();
manifoldvalveS_V29.fastStop();
vF_V4_TankDrainValve.fastStop();
state.firstNozzleTestCycles:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
distep_FB_AutoVenting:= E_VentingStep.END_DELAY_1;

(* ################################################# *)
E_VentingStep.END_DELAY_1:
TON_NozzleOpen(IN:= TRUE, PT:= timEndDelay1, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_VentingStep.END_STOP_VALVES:
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_V25_ManifoldValve.fastStop();
waterRinsingValveY_V31.fastStop();
waterRinsingValveZ_V32.fastStop();
manifoldvalveO_V26.fastStop();
manifoldvalveP_V27.fastStop();
manifoldvalveR_V28.fastStop();
manifoldvalveS_V29.fastStop();
vF_V4_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
distep_FB_AutoVenting:= E_VentingStep.END_DELAY_2;

(* ################################################# *)
E_VentingStep.END_DELAY_2:
TON_NozzleOpen(IN:= TRUE, PT:= timEndDelay2, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END_DONE;
END_IF

(* ################################################# *)
E_VentingStep.END_DONE:
sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_V25_ManifoldValve.fastStop();
vJ1_V10_collectorDrainValve.fastStop ();
vJ2_V11_collectorDrainValve.fastStop ();
waterRinsingValveY_V31.fastStop();
waterRinsingValveZ_V32.fastStop();
manifoldvalveO_V26.fastStop();
manifoldvalveP_V27.fastStop();
manifoldvalveR_V28.fastStop();
manifoldvalveS_V29.fastStop();
vF_V4_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
distep_FB_AutoVenting:= E_VentingStep.IDLE;

(* ################################################# *)
(* ################################################# *)
E_VentingStep.ERROR_END:
CIP_output.CIP_purge_request:=FALSE;
TON_NozzleOpen(IN:= FALSE);
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_V25_ManifoldValve.fastStop();
waterRinsingValveY_V31.fastStop();
waterRinsingValveZ_V32.fastStop();
manifoldvalveO_V26.fastStop();
manifoldvalveP_V27.fastStop();
manifoldvalveR_V28.fastStop();
manifoldvalveS_V29.fastStop();
vF_V4_TankDrainValve.fastStop();
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
distep_FB_AutoVenting:= E_VentingStep.ERROR_END_DELAY_1;

(* ################################################# *)
E_VentingStep.ERROR_END_DELAY_1:
TON_NozzleOpen(IN:= TRUE, PT:= timEndDelay1, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END_STOP_VALVES;
END_IF

(* ################################################# *)
E_VentingStep.ERROR_END_STOP_VALVES:
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_V25_ManifoldValve.fastStop();
waterRinsingValveY_V31.fastStop();
waterRinsingValveZ_V32.fastStop();
manifoldvalveO_V26.fastStop();
manifoldvalveP_V27.fastStop();
manifoldvalveR_V28.fastStop();
manifoldvalveS_V29.fastStop();
vF_V4_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
distep_FB_AutoVenting:= E_VentingStep.ERROR_END_DELAY_2;

(* ################################################# *)
E_VentingStep.ERROR_END_DELAY_2:
TON_NozzleOpen(IN:= TRUE, PT:= timEndDelay2, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END_DONE;
END_IF

(* ################################################# *)
E_VentingStep.ERROR_END_DONE:
sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_V25_ManifoldValve.fastStop();
vJ1_V10_collectorDrainValve.fastStop ();
vJ2_V11_collectorDrainValve.fastStop ();
waterRinsingValveY_V31.fastStop();
waterRinsingValveZ_V32.fastStop();
manifoldvalveO_V26.fastStop();
manifoldvalveP_V27.fastStop();
manifoldvalveR_V28.fastStop();
manifoldvalveS_V29.fastStop();
vF_V4_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
state.firstNozzleTestCycles:=FALSE;
distep_FB_AutoVenting:= E_VentingStep.IDLE;


END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
