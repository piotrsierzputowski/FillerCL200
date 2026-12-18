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
	              all nozzles dose ventingDose into the nozzle cleaning collector (drain J1, J2), test cycles with Burkert correction, final rinse X, Y, Z.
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
	vN_ManifoldValve			: FB_ACTUATOR;
	collectorDrainValve1			: FB_ACTUATOR;
	collectorDrainValve2			: FB_ACTUATOR;
	vF_TankDrainValve			: FB_ACTUATOR;
	sealingCleanValve			: FB_ACTUATOR;
	waterRinsingValveX			: FB_ACTUATOR;
	waterRinsingValveY			: FB_ACTUATOR;
	waterRinsingValveZ			: FB_ACTUATOR;
	manifoldvalveO				: FB_ACTUATOR;
	manifoldvalveP				: FB_ACTUATOR;
	manifoldvalveR				: FB_ACTUATOR;
	manifoldvalveS				: FB_ACTUATOR;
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

	timDelayStartVenting		: TIME;
	rStartVentingLevel			: REAL;
	TON_DelayStartVenting		: TON;

	timMaxTimeVenting			: TIME;
	TON_MaxTimeVenting			: TON;
	inx							: INT;

	TON_NozzleOpen				: TON;
	iCycleCount					: INT;

	timFinalRinse				: TIME;
	TON_RinseOn					: TON;
	xDosingTimeErr				: BOOL;
	TON_tankLowLevel			: TON;

	ventingByDosingDone		: BOOL;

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
timDelayStartVenting	:= REAL_TO_TIME (param.delayStartVenting * 1000);
timMaxTimeVenting		:= REAL_TO_TIME (param.maxTimeWork * 1000);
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
IF tankVolume.state.tankActlevel > 3.0 THEN
	vF_TankDrainValve.fastStart();
	TON_DrainFirstPhase(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.DRAIN_FIRST_PHASE;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.DRAIN_FIRST_PHASE:
IF NOT vF_TankDrainValve.state.out THEN
	vF_TankDrainValve.fastStart();
END_IF

TON_DrainFirstPhase(IN:= TRUE, PT:= T#20S);

IF (tankVolume.state.tankActlevel < 1.0) OR TON_DrainFirstPhase.Q THEN	// level reached or step takes longer than 20 s
	vF_TankDrainValve.fastStop();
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
vN_ManifoldValve.fastStart();	// product path tank -> manifold -> nozzles: opened only here, after pressure release and first-phase drain
IF tankPressure.state.xPressureValueOk AND tankVolume.state.tankMinLevel AND tankVolume.state.done AND vN_ManifoldValve.state.outOK THEN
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
collectorDrainValve1.fastStart ();
collectorDrainValve2.fastStart ();
TON_NozzleOpen(IN:= FALSE);
IF collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK THEN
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
		iCycleCount:=5;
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
collectorDrainValve1.fastStart ();
collectorDrainValve2.fastStart ();

manifoldvalveO.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveO.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveO.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_P_OPEN;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_P_OPEN:
manifoldvalveP.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveP.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveP.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_R_OPEN;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_R_OPEN:
manifoldvalveR.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveR.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveR.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_S_OPEN;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_S_OPEN:
manifoldvalveS.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveS.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveS.faststop();
	distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_CLOSE;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.MANIFOLD_CLOSE:
manifoldvalveO.faststop();
manifoldvalveP.faststop();
manifoldvalveR.faststop();
manifoldvalveS.faststop();
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_MaxTimeVenting(IN:=FALSE);
TON_NoFlow(IN:=FALSE);
TON_FlowSample(IN:=FALSE);
ventingFlowChanging:=TRUE;
dosingModule.drive.init();
distep_FB_AutoVenting:= E_VentingStep.HSC_SYNC;

(* ################################################# *)
E_VentingStep.HSC_SYNC:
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
TON_RstHSC(IN:= TRUE, PT:= T#50MS, Q=> , ET=> );
IF TON_RstHSC.Q THEN
	FOR inx := 1 TO MAX_NR_NOZZLES DO
		HSCSimFlow[inx].Sync:= FALSE;
	END_FOR
	distep_FB_AutoVenting:= E_VentingStep.ALL_BY_DOSE_OPEN;
END_IF

(* ################################################# *)
E_VentingStep.ALL_BY_DOSE_OPEN:
IF tankVolume.state.tankMinLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF
distep_FB_AutoVenting:= E_VentingStep.ALL_BY_DOSE_WAIT;


(* ################################################# *)
E_VentingStep.ALL_BY_DOSE_WAIT:
IF NOT collectorDrainValve1.state.out THEN
	collectorDrainValve1.fastStart ();
END_IF
IF NOT collectorDrainValve2.state.out THEN
	collectorDrainValve2.fastStart ();
END_IF

ventingByDosingDone:=TRUE;

TON_MaxTimeVenting(IN:=CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel AND collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK,PT:=T#180S);

IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		IF adwFlowCnt[inx] < param.ventingDose THEN
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
		END_IF
	END_FOR
END_IF

FOR inx := 1 TO MAX_NR_NOZZLES DO
	IF adwFlowCnt[inx] > param.ventingDose THEN
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	ELSE
		ventingByDosingDone := FALSE;
	END_IF
END_FOR

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timLowLevelTolerance, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q OR NOT (collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK) THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR
END_IF

// no flow: every 1 s check that each open nozzle below the dose got flow pulses; counts only while venting conditions are OK
TON_FlowSample(IN:= TRUE, PT:= T#1S);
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
	collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK, PT:= timNoFlow);

IF ventingByDosingDone THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOn(IN:=FALSE);
	TON_NoFlow(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.ALL_BY_DOSE_CLOSE;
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
END_IF

(* ################################################# *)
E_VentingStep.ALL_BY_DOSE_CLOSE:
TON_NozzleOpen(IN:= TRUE, PT:= T#2S , Q=> , ET=> );

FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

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
		iCycleCount:=5;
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
TON_NozzleOpen(IN:= TRUE, PT:= T#6S);

IF NOT collectorDrainValve1.state.out THEN
	collectorDrainValve1.fastStart ();
END_IF
IF NOT collectorDrainValve2.state.out THEN
	collectorDrainValve2.fastStart ();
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
TON_NozzleOpen(IN:= TRUE, PT:= T#6S);

IF NOT collectorDrainValve1.state.out THEN
	collectorDrainValve1.fastStart ();
END_IF
IF NOT collectorDrainValve2.state.out THEN
	collectorDrainValve2.fastStart ();
END_IF

IF TON_NozzleOpen.Q AND CIP_input.CIP_Purge_ready AND  tankVolume.state.tankLowLevel AND (collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK) THEN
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
waterRinsingValveY.fastStart();
waterRinsingValveZ.fastStart();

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
waterRinsingValveX.fastStart();
waterRinsingValveY.fastStart();
waterRinsingValveZ.fastStart();

TON_RinseOn(IN:=CIP_input.CIP_Purge_ready,PT:=timFinalRinse);
IF TON_RinseOn.Q THEN
	waterRinsingValveX.fastStop();
	waterRinsingValveY.fastStop();
	waterRinsingValveZ.fastStop();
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
TON_RinseOn(IN:=TRUE,PT:=T#3S);
IF TON_RinseOn.Q AND waterRinsingValveX.state.inOK AND waterRinsingValveY.state.inOK AND waterRinsingValveZ.state.inOK THEN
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
TON_NozzleOpen(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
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
collectorDrainValve1.fastStop ();
collectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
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
vN_ManifoldValve.fastStop();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
state.firstNozzleTestCycles:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
distep_FB_AutoVenting:= E_VentingStep.END_DELAY_1;

(* ################################################# *)
E_VentingStep.END_DELAY_1:
TON_NozzleOpen(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_VentingStep.END_STOP_VALVES:
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_ManifoldValve.fastStop();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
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
TON_NozzleOpen(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.END_DONE;
END_IF

(* ################################################# *)
E_VentingStep.END_DONE:
sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_ManifoldValve.fastStop();
collectorDrainValve1.fastStop ();
collectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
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
vN_ManifoldValve.fastStop();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
distep_FB_AutoVenting:= E_VentingStep.ERROR_END_DELAY_1;

(* ################################################# *)
E_VentingStep.ERROR_END_DELAY_1:
TON_NozzleOpen(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END_STOP_VALVES;
END_IF

(* ################################################# *)
E_VentingStep.ERROR_END_STOP_VALVES:
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_ManifoldValve.fastStop();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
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
TON_NozzleOpen(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END_DONE;
END_IF

(* ################################################# *)
E_VentingStep.ERROR_END_DONE:
sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
vN_ManifoldValve.fastStop();
collectorDrainValve1.fastStop ();
collectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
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
