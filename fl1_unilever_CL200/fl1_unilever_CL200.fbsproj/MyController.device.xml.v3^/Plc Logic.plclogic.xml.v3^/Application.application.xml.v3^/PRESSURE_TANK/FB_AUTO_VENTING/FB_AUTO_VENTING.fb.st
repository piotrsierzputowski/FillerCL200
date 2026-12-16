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
VAR_INPUT
	xAlarm						: BOOL;
	draingValveOpen				: BOOL;
	param						: AUTO_VENTING_PARAM;
	CIP_input					: CIP_IN;
	dosingTimeOk				: BOOL;
END_VAR

VAR_IN_OUT
	tankVolume					: TANK_VOLUME;
	tankPressure				: TANK_PRESSURE;
	inputValve					: FB_ACTUATOR;
	collectorDrainValve1			: FB_ACTUATOR;
	collectorDrainValve2			: FB_ACTUATOR;
	vF_TankDrainValve			: FB_ACTUATOR;
	nozzleCleaning				: FB_NOZZLE_POS_CLEAN;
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
	TON_NozzleCloseDelay		: TON;
	timNozzlesOpen				: TIME;
	timNozzlesDelayClose		: TIME;
	iCycleCount					: INT;
	
	timRinseOn					: TIME;
	timRinseOff					: TIME;
	timFinalRinse				: TIME;
	TON_RinseOn					: TON;
	TON_RinseOff				: TON;
	xDosingTimeErr				: BOOL;
	TON_OPRS					: TON;
	R_Vent_O					: R_TRIG;
	R_Vent_P					: R_TRIG;
	R_Vent_R					: R_TRIG;
	R_Vent_S					: R_TRIG;
	
	Nozzles_order				: ARRAY [1..32] OF INT;
	TON_tankLowLevel			: TON;
	
	ventingByDosing				: BOOL; //venting by volume or by time
	ventingByDosingDone		: BOOL;
	
	ventingFlowChanging		: BOOL;
	FlowOldValue			: ARRAY [1..MAX_NR_NOZZLES] OF DWORD;
	TON_NoFlow				: TON;
	TON_RstHSC				: TON;
	TON_DrainFirstPhase		: TON;	// max. time of DRAIN_FIRST_PHASE (20 s), then go on to WAIT_PRESSURE_LEVEL
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timDelayStartVenting	:= REAL_TO_TIME (param.delayStartVenting * 1000);
timMaxTimeVenting		:= REAL_TO_TIME (param.maxTimeWork * 1000);

timNozzlesOpen			:= REAL_TO_TIME (param.nozlleOpen * 1000);
timNozzlesDelayClose	:= REAL_TO_TIME (param.nozzleDelay * 1000);

timRinseOn				:= REAL_TO_TIME (param.rinseOn * 1000);
timRinseOff				:= REAL_TO_TIME (param.rinseOff * 1000);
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
E_VentingStep.NOZZLE_CLEAN_INIT:
nozzleCleaning.init ();
distep_FB_AutoVenting:= E_VentingStep.NOZZLE_CLEAN_START;

(* ################################################# *)
E_VentingStep.NOZZLE_CLEAN_START:
nozzleCleaning.start ();
distep_FB_AutoVenting:= E_VentingStep.NOZZLE_CLEAN_WAIT;

(* ################################################# *)
E_VentingStep.NOZZLE_CLEAN_WAIT:
IF nozzleCleaning.state.done THEN
	distep_FB_AutoVenting:= E_VentingStep.OPEN_POSITIONER_VALVES;
ELSIF nozzleCleaning.state.error THEN
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END;	
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;	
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

IF tankVolume.state.tankLowLevel THEN // IF low level, do NOT open F valve to drop first phase, wait for minimum level
	IF tankVolume.state.tankMinLevel THEN
		distep_FB_AutoVenting:= E_VentingStep.PRESSURE_START;
	END_IF	
ELSE  // IF NO low level, drop first mixed phase through valve F, then wait for minimum level - go to 80 - NOT ACTIVE NOW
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
IF tankPressure.state.xPressureValueOk AND tankVolume.state.tankMinLevel AND tankVolume.state.done THEN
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
inputValve.fastStart ();
inx:=1;
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK AND (NOT TON_NozzleOpen.Q) AND (NOT TON_NozzleCloseDelay.Q) THEN
	distep_FB_AutoVenting:= E_VentingStep.SELECT_MODE;
END_IF

(* ################################################# *)
E_VentingStep.SELECT_MODE:

inx:=1;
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
	IF NOT param.ventingByDose THEN
		IF param.nozzleGroup = 0 THEN
			nozzlesOrder();
			distep_FB_AutoVenting:= E_VentingStep.BY_ORDER_OPEN;
		ELSIF param.nozzleGroup = 1 THEN
			distep_FB_AutoVenting:= E_VentingStep.BY_8_NOZZLES_1_8;
		ELSE
			distep_FB_AutoVenting:= E_VentingStep.ALL_OPEN;
		END_IF
	ELSE
		TON_NozzleOpen(IN:= FALSE);
		dosingModule.drive.init();
		distep_FB_AutoVenting:= E_VentingStep.MANIFOLD_O_OPEN;
	END_IF
END_IF

(* ################################################# *)
E_VentingStep.BY_ONE_PREPARE:
collectorDrainValve1.fastStart ();
collectorDrainValve2.fastStart ();

manifoldvalveO.fastStart();	
manifoldvalveP.fastStart();	
manifoldvalveR.fastStart();	
manifoldvalveS.fastStart();	

IF manifoldvalveO.state.outOK AND manifoldvalveP.state.outOK AND manifoldvalveR.state.outOK AND manifoldvalveS.state.outOK THEN
	TON_RinseOn.IN:=TRUE;
END_IF

TON_RinseOn(PT:=timNozzlesDelayClose);

IF TON_RinseOn.Q THEN
	TON_RinseOn(IN:=FALSE);
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
	
	IF param.nozzleGroup = 0 THEN
		distep_FB_AutoVenting:= E_VentingStep.BY_ONE_OPEN;
	ELSIF param.nozzleGroup = 1 THEN
		distep_FB_AutoVenting:= E_VentingStep.BY_8_NOZZLES_1_8;
	ELSE
		distep_FB_AutoVenting:= E_VentingStep.ALL_OPEN;
	END_IF
END_IF

////////////////////////////////////////////////////////////////////// By one
(* ################################################# *)
E_VentingStep.BY_ONE_OPEN:
IF tankVolume.state.tankLowLevel AND CIP_input.CIP_Purge_ready THEN
	nozzles[inx].open:= TRUE;
	nozzles[inx].close:= FALSE;
END_IF

IF NOT CIP_input.CIP_Purge_ready THEN
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;	
END_IF

TON_NozzleCloseDelay(IN:= TRUE, PT:= timNozzlesDelayClose, Q=> , ET=> );
IF TON_NozzleCloseDelay.Q THEN
	IF inx>1 THEN
		nozzles[inx-1].close:= TRUE;
		nozzles[inx-1].open:= FALSE;
	ELSE
		nozzles[MAX_NR_NOZZLES].close:=TRUE;
		nozzles[MAX_NR_NOZZLES].open:=FALSE;
	END_IF
END_IF

//////////////////////////////////////////////////////////////////////
R_Vent_O(CLK:=inx=1);
R_Vent_P(CLK:=inx=16);
R_Vent_R(CLK:=inx=17);
R_Vent_S(CLK:=inx=32);
TON_OPRS(IN:=NOT manifoldvalveO.inEndSensor OR
	 NOT manifoldvalveP.inEndSensor OR
	 NOT manifoldvalveR.inEndSensor OR
	 NOT manifoldvalveS.inEndSensor,PT:=T#1S);

IF R_Vent_O.Q THEN
	manifoldvalveO.fastStart();	
END_IF
IF R_Vent_P.Q THEN
	manifoldvalveP.fastStart();	
END_IF
IF R_Vent_R.Q THEN
	manifoldvalveR.fastStart();	
END_IF
IF R_Vent_S.Q THEN
	manifoldvalveS.fastStart();	
END_IF
	 
IF (inx<>1 AND inx<>16 AND inx<>17 AND inx<>32) OR TON_OPRS.Q THEN
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
END_IF

////////////////////////////////////////////

TON_NozzleOpen(IN:= (*TRUE*) CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
	distep_FB_AutoVenting:= E_VentingStep.BY_ONE_NEXT;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END;	
END_IF

(* ################################################# *)
E_VentingStep.BY_ONE_NEXT:
inx:=inx+1;
IF inx>MAX_NR_NOZZLES THEN
	distep_FB_AutoVenting:= E_VentingStep.DEC_CYCLE_COUNT;
ELSE
	distep_FB_AutoVenting:= E_VentingStep.BY_ONE_OPEN;
END_IF	

////////////////////////////////////////////////////////////////////// By one from inside using array
(* ################################################# *)
E_VentingStep.BY_ORDER_OPEN:
IF tankVolume.state.tankLowLevel AND CIP_input.CIP_Purge_ready THEN
	nozzles[Nozzles_order[inx]].open:= TRUE;
	nozzles[Nozzles_order[inx]].close:= FALSE;
END_IF

IF NOT CIP_input.CIP_Purge_ready THEN
	nozzles[Nozzles_order[inx]].open:= FALSE;
	nozzles[Nozzles_order[inx]].close:= TRUE;	
END_IF

TON_NozzleCloseDelay(IN:= TRUE, PT:= timNozzlesDelayClose, Q=> , ET=> );
IF TON_NozzleCloseDelay.Q THEN
	IF inx>1 THEN
		nozzles[Nozzles_order[inx-1]].close:= TRUE;
		nozzles[Nozzles_order[inx-1]].open:= FALSE;
	ELSE
		nozzles[Nozzles_order[MAX_NR_NOZZLES]].close:=TRUE;
		nozzles[Nozzles_order[MAX_NR_NOZZLES]].open:=FALSE;
	END_IF
END_IF

//////////////////////////////////////////////////////////////////////
R_Vent_O(CLK:=Nozzles_order[inx]=1);
R_Vent_P(CLK:=Nozzles_order[inx]=16);
R_Vent_R(CLK:=Nozzles_order[inx]=17);
R_Vent_S(CLK:=Nozzles_order[inx]=32);
TON_OPRS(IN:=NOT manifoldvalveO.inEndSensor OR
	 NOT manifoldvalveP.inEndSensor OR
	 NOT manifoldvalveR.inEndSensor OR
	 NOT manifoldvalveS.inEndSensor,PT:=T#200MS);

IF R_Vent_O.Q THEN
	manifoldvalveO.fastStart();	
END_IF
IF R_Vent_P.Q THEN
	manifoldvalveP.fastStart();	
END_IF
IF R_Vent_R.Q THEN
	manifoldvalveR.fastStart();	
END_IF
IF R_Vent_S.Q THEN
	manifoldvalveS.fastStart();	
END_IF
	 
IF (Nozzles_order[inx]<>1 AND Nozzles_order[inx]<>16 AND Nozzles_order[inx]<>17 AND Nozzles_order[inx]<>32) OR TON_OPRS.Q THEN
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
END_IF

////////////////////////////////////////////

TON_NozzleOpen(IN:= (*TRUE*) CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
	distep_FB_AutoVenting:= E_VentingStep.BY_ORDER_NEXT;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END;	
END_IF

(* ################################################# *)
E_VentingStep.BY_ORDER_NEXT:
inx:=inx+1;
IF inx>MAX_NR_NOZZLES THEN
	distep_FB_AutoVenting:= E_VentingStep.DEC_CYCLE_COUNT;
ELSE
	distep_FB_AutoVenting:= E_VentingStep.BY_ORDER_OPEN;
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
dosingModule.drive.init();
distep_FB_AutoVenting:= E_VentingStep.HSC_SYNC;



(* ################################################# *)
E_VentingStep.HSC_SYNC:
FOR inx := 1 TO MAX_NR_NOZZLES DO
	HSCSimFlow[inx].Sync:= TRUE;	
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
ventingFlowChanging:=TRUE;

TON_MaxTimeVenting(IN:=CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel AND collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK,PT:=T#180S);

IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		IF HSCSimFlow[inx].CurrentValue < param.ventingDose THEN
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
		END_IF
	END_FOR
END_IF

FOR inx := 1 TO MAX_NR_NOZZLES DO
	IF HSCSimFlow[inx].CurrentValue > param.ventingDose THEN
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	ELSE
		ventingByDosingDone := FALSE;		
	END_IF
	
	IF (HSCSimFlow[inx].CurrentValue = FlowOldValue[inx]) AND (HSCSimFlow[inx].CurrentValue < param.ventingDose) THEN
		ventingFlowChanging:=FALSE;
	END_IF
	FlowOldValue[inx]:=HSCSimFlow[inx].CurrentValue;
END_FOR

TON_NoFlow(IN:=NOT ventingFlowChanging, PT:=T#10S);

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q OR NOT (collectorDrainValve1.state.outOK AND collectorDrainValve2.state.outOK) THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

IF ventingByDosingDone THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.ALL_BY_DOSE_CLOSE;
ELSIF TON_MaxTimeVenting.Q THEN
	state.errDosingTime := TRUE;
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
END_IF	

///////////////////////////////////////////////////////////////////// By 8
(* ################################################# *)
E_VentingStep.BY_8_NOZZLES_1_8:
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO 8 DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=1 TO 8 DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

IF manifoldvalveO.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveO.fastStop();
END_IF

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.BY_8_NOZZLES_9_16;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.BY_8_NOZZLES_9_16:
FOR inx :=1 TO 8 DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=9 TO 16 DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=9 TO 16 DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveO.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

IF manifoldvalveP.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveP.fastStop();
END_IF

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.BY_8_NOZZLES_17_24;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF

(* ################################################# *)
E_VentingStep.BY_8_NOZZLES_17_24:
FOR inx :=9 TO 16 DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=17 TO 24 DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=17 TO 24 DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveP.fastStop();
manifoldvalveO.fastStop();
manifoldvalveS.fastStop();

IF manifoldvalveR.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveR.fastStop();
END_IF

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.BY_8_NOZZLES_25_32;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF
	
(* ################################################# *)
E_VentingStep.BY_8_NOZZLES_25_32:
FOR inx :=17 TO 24 DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=25 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=25 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveO.fastStop();

IF manifoldvalveS.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveS.fastStop();
END_IF

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.BY_8_CLOSE;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF;
	
(* ################################################# *)
E_VentingStep.BY_8_CLOSE:

FOR inx :=25 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

distep_FB_AutoVenting:= E_VentingStep.DEC_CYCLE_COUNT;

/////////////////////////////////////////////////////////// All
(* ################################################# *)
E_VentingStep.ALL_OPEN:
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

IF manifoldvalveO.state.outOK AND manifoldvalveP.state.outOK AND manifoldvalveR.state.outOK AND manifoldvalveS.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveO.fastStop();
	manifoldvalveS.fastStop();
END_IF

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= E_VentingStep.ALL_CLOSE;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= E_VentingStep.END;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= E_VentingStep.END;
END_IF;
	
(* ################################################# *)
E_VentingStep.ALL_CLOSE:

FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

distep_FB_AutoVenting:= E_VentingStep.DEC_CYCLE_COUNT;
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
	state.productSum:=state.productSum+HSCSimFlow[inx].CurrentValue/10;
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
	state.productSum:=state.productSum+HSCSimFlow[inx].CurrentValue/10;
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
ELSIF iCycleCount > -5 AND NOT dosingTimeOk THEN //max 5 additional test cycles to get target dosing time
	distep_FB_AutoVenting:= E_VentingStep.RINSE_START;
ELSIF iCycleCount > -5 AND dosingTimeOk THEN
	distep_FB_AutoVenting :=E_VentingStep.RINSE_START;
ELSE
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
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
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
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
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
E_VentingStep.NOZZLE_CLEAN_BACK_DELAY:
TON_NozzleOpen(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= E_VentingStep.NOZZLE_CLEAN_BACK_INIT;	
END_IF

(* ################################################# *)
E_VentingStep.NOZZLE_CLEAN_BACK_INIT:
nozzleCleaning.init ();
distep_FB_AutoVenting:= E_VentingStep.NOZZLE_CLEAN_BACK;

(* ################################################# *)
E_VentingStep.NOZZLE_CLEAN_BACK:
nozzleCleaning.back ();
distep_FB_AutoVenting:= E_VentingStep.NOZZLE_CLEAN_BACK_WAIT;

(* ################################################# *)
E_VentingStep.NOZZLE_CLEAN_BACK_WAIT:
IF nozzleCleaning.state.doneBack THEN
	distep_FB_AutoVenting:= E_VentingStep.CLOSE_VALVES;	
ELSIF (NOT xStartVenting) THEN
	nozzleCleaning.stop ();
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END;	
ELSIF xAlarm THEN
	nozzleCleaning.stop ();
	distep_FB_AutoVenting:= E_VentingStep.ERROR_END;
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
inputValve.fastStop ();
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
inputValve.fastStop ();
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
inputValve.fastStop ();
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
inputValve.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
FOR inx:= 1 TO MAX_NR_NOZZLES DO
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
inputValve.fastStop ();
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
inputValve.fastStop ();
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
