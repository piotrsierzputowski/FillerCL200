__METADATA__
{
  "v3Meta": {
    "objectGuid": "a365083b-0c67-4e08-be26-ab5cddb42265",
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
FUNCTION_BLOCK FB_FILLER
VAR_INPUT
	enable						: BOOL;
	work						: BOOL;
	extError					: BOOL;	
	cycleEnd					: BOOL;
	trayInSensor				: BOOL;
	barrierSensor				: BOOL;
	centerCloseSens				: BOOL;
	initStatus					: BOOL;
	testCycle					: BOOL;
	prodEnd						: BOOL;
	pressureOK					: BOOL;
	containerOK					: BOOL;
	liquidRefilling				: BOOL;
	stopping					: BOOL;
	centerOnlyCheck				: BOOL;
	param						: FILLER_PARAM;
END_VAR
VAR_IN_OUT
	movePos_Nozzle				: MOVE_POS;
	tray						: FB_ACTUATOR;
	center						: FB_ACTUATOR;
	dosingModule				: PLC_DOSING;	
	pumpDryControl				: PUMP_CONTROL;
	inputValve					: FB_ACTUATOR;
	vN_ManifoldValve			: FB_ACTUATOR;	
	tankBuffer					: TANK;
	tankPressureLevel			: TANK_VOLUME;	
	lowlevelIgnore				: BOOL;
	cycleCounter				: DINT;
	fillingCycleCounter			: INT;
	fl_ProductOk 				: ARRAY [ 1 .. 32 ] OF BOOL;
END_VAR
VAR_OUTPUT
	state						: FILLER_STATE;
	distep						: E_FillerStep;
END_VAR
VAR
	xStartFiller						: BOOL;
	xStopFiller							: BOOL;
	
	distep_FB_Filler					: E_FillerStep:= E_FillerStep.IDLE;
	xCycleDosingON						: BOOL;
	
	timDelayCentrDown					: TIME;
	TON_DelayCentrDown					: TON;
	TON_CheckCentrClose					: TON;
	TON_KeepCheckCentrClose				: TON;
	
	timDelayNozzlesDown					: TIME;
	TON_DelayNozzlesDown				: TON;
	
	timDelayNozzlesUpAfterFirstDose		: TIME;
	TON_DelayNozzlesUpAfterFirstDose	: TON;
	timDelayNozzlesUpAfterDosing		: TIME;
	TON_DelayNozzlesUpAfterDosing		: TON;
	
	iCountCycleNoBottle					: INT;	
	
	ax: INT;
	TON_WaitForStartDosing: TON;
	
	distep_CheckDosingTime				: DINT:= 0;
	TON_CheckDisingTime					: TON;
	
	xNozzlesPreDown						: BOOL;			// FIL-05: N1 pre-move started while the centring device closes
	xPreDownPending						: BOOL;			// FIL-05: pre-move wanted, waiting for the drip tray to be in
	xDosingStartedEarly					: BOOL;			// FIL-06: dosing started during lowering at NozzlesPos_DosingTrigger
	xCentrOpenedEarly					: BOOL;			// FIL-08: centring opened at NozzlesPos_ReleaseCarrier
	xReleasedEarly						: BOOL;			// FIL-08: carrier released (state.done) before N1 reached Wait
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
work_state ();

distep:= distep_FB_Filler;
(* ################################################################################################################# *)
timDelayCentrDown	:= REAL_TO_TIME (param.delayCentrDown * 1000);
timDelayNozzlesDown	:= REAL_TO_TIME (param.delayNozzlesDown * 1000);

timDelayNozzlesUpAfterFirstDose:= REAL_TO_TIME (param.delayNozzlesUpAfterFirstDose * 1000);
timDelayNozzlesUpAfterDosing:= REAL_TO_TIME (param.delayNozzlesUpAfterDosin * 1000);


(* ################################################################################################################# *)
IF (NOT enable) AND (distep_FB_Filler <> E_FillerStep.IDLE) AND (distep_FB_Filler <> E_FillerStep.STOP) AND (distep_FB_Filler <> E_FillerStep.STOP_END) THEN
	distep_FB_Filler:= E_FillerStep.STOP;	
END_IF

IF (NOT initStatus) AND (distep_FB_Filler <> E_FillerStep.IDLE) AND (distep_FB_Filler <> E_FillerStep.STOP) AND (distep_FB_Filler <> E_FillerStep.STOP_END) THEN
	movePos_Nozzle.drive.stopMove ();	
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

state.distep_FB_Filler:= distep_FB_Filler;

(* ################################################################################################################# *)
// FIL-05: supervise the N1 pre-move while the cycle waits for the centring device
IF xNozzlesPreDown AND ((distep_FB_Filler = E_FillerStep.CENTR_CHECK_CLOSED) OR
	(distep_FB_Filler = E_FillerStep.CENTR_CLOSE_DEBOUNCE) OR (distep_FB_Filler = E_FillerStep.NOZZLES_DOWN_DELAY_CHECK) OR
	(distep_FB_Filler = E_FillerStep.NOZZLES_DOWN_DELAY))
THEN
	IF movePos_Nozzle.state.error THEN
		movePos_Nozzle.drive.init ();
		state.err_AxisNozzle:= TRUE;
		distep_FB_Filler:= E_FillerStep.STOP;
	ELSIF (NOT center.state.out) THEN
		movePos_Nozzle.drive.stopMove ();
		state.err_CentrClose:= TRUE;
		distep_FB_Filler:= E_FillerStep.STOP;
	ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
		movePos_Nozzle.drive.stopMove ();
		state.err_Tray:= TRUE;
		distep_FB_Filler:= E_FillerStep.STOP;
	ELSIF (NOT barrierSensor) THEN
		movePos_Nozzle.drive.stopMove ();
		state.err_Barrier:= TRUE;
		distep_FB_Filler:= E_FillerStep.STOP;
	END_IF
END_IF

(* ################################################################################################################# *)
// FIL-05: start the N1 pre-move as soon as the centring close command is on and the drip tray is in (steps 145..200).
// The tray retracts at the cycle start, so it may still be moving when step 145 runs.
IF xPreDownPending AND ((distep_FB_Filler = E_FillerStep.NOZZLES_PRE_DOWN) OR (distep_FB_Filler = E_FillerStep.CENTR_CHECK_CLOSED) OR
	(distep_FB_Filler = E_FillerStep.CENTR_CLOSE_DEBOUNCE) OR (distep_FB_Filler = E_FillerStep.NOZZLES_DOWN_DELAY_CHECK) OR
	(distep_FB_Filler = E_FillerStep.NOZZLES_DOWN_DELAY))
THEN
	IF center.state.out AND (tray.state.inOK OR trayInSensor) AND barrierSensor THEN
		movePos_Nozzle.param.target:= MIN (param.NozzlesPos_SafeDown, param.NozzlesPos_StartDosing);
		movePos_Nozzle.param.speed:=  param.NozzlesDownSpeed;
		movePos_Nozzle.drive.startMove ();
		xNozzlesPreDown:= TRUE;
		xPreDownPending:= FALSE;
	END_IF
END_IF
(* ################################################################################################################# *)
// FIL-08: after dosing, open the centring device as soon as N1 (going up to Wait) passes NozzlesPos_ReleaseCarrier,
// and release the carrier (state.done) once the centring device is confirmed open (open sensor), tray and barrier
// are OK and the dose correction is finished. N1 keeps moving to Wait; the drip tray still goes out only at Wait (RELEASE_TRAY).
IF (param.NozzlesPos_ReleaseCarrier > param.NozzlesPos_Wait) AND (NOT state.noDosing) AND (NOT xReleasedEarly) AND
	((distep_FB_Filler = E_FillerStep.DOSING_END_NOZZLES_MOVING) OR (distep_FB_Filler = E_FillerStep.DOSING_END_NOZZLES_STOPPED) OR
	(distep_FB_Filler = E_FillerStep.NOZZLES_UP_DELAY_CHECK) OR (distep_FB_Filler = E_FillerStep.NOZZLES_MOVE_WAIT_POS) OR
	(distep_FB_Filler = E_FillerStep.NOZZLES_UP_DELAY_AFTER_DOSING) OR (distep_FB_Filler = E_FillerStep.NOZZLES_WAIT_WAIT_POS) OR
	(distep_FB_Filler = E_FillerStep.CENTR_OPEN) OR (distep_FB_Filler = E_FillerStep.CENTR_WAIT_OPEN) OR
	(distep_FB_Filler = E_FillerStep.CHECK_TRAY_BARRIER_UP) OR (distep_FB_Filler = E_FillerStep.NOZZLES_FINAL_WAIT_POS) OR
	(distep_FB_Filler = E_FillerStep.CHECK_NO_DOSING) OR (distep_FB_Filler = E_FillerStep.WAIT_DOSING_DONE))
THEN
	IF (NOT xCentrOpenedEarly) AND (movePos_Nozzle.state.actPos <= param.NozzlesPos_ReleaseCarrier) THEN
		center.fastStop ();
		xCentrOpenedEarly:= TRUE;
	END_IF
	IF xCentrOpenedEarly AND (NOT center.state.out) AND center.state.inOK AND (tray.state.inOK OR trayInSensor) AND barrierSensor AND dosingModule.state.done THEN
		state.done:= TRUE;
		state.doneCycle:= TRUE;
		xStartFiller:= FALSE;	// a start() that comes before CYCLE_DONE is kept for the next cycle
		xReleasedEarly:= TRUE;
	END_IF
END_IF

(* ################################################################################################################# *)
state.readyForFilling:= (((tankPressureLevel.state.tankLowLevel OR lowlevelIgnore) AND pressureOK AND containerOK AND (NOT liquidRefilling)) OR (NOT param.dosingON));
(* ################################################################################################################# *)
(* ################################################# *)
(* ################################################# *)
(* ################################################# *)
(* ################################################# *)
(* ################################################# *)
CASE distep_FB_Filler OF

(* ################################################# *)
E_FillerStep.IDLE:
IF enable AND (NOT extError) AND xStartFiller  THEN
	state.done:= FALSE;
	state.doneCycle:= FALSE;
	state.doneBack:= FALSE;
	state.inCycle:= FALSE;
	state.runing:= TRUE;
	tray.activate ();
	center.activate ();
	inputValve.activate ();
	
	IF param.centrON AND (center.param.timStart = 0)  THEN
		center.fastStart ();	
	END_IF
	state.nozzleOnDownPos	:= FALSE;
	distep_FB_Filler:= E_FillerStep.CHECK_START_POS;
ELSIF (NOT xStartFiller) AND (NOT testCycle) THEN
	IF dosingModule.state.flowNC OR dosingModule.state.flowWC THEN
		IF param.pumpStartStop THEN
			dosingModule.drive.stopModule ();
			dosingModule.drive.init ();
		END_IF
	END_IF
END_IF

(* ################################################# *)
E_FillerStep.CHECK_START_POS:
vN_ManifoldValve.fastStart();
movePos_Nozzle.drive.init ();
IF CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE) AND
	vN_ManifoldValve.state.outOK THEN
	distep_FB_Filler:= E_FillerStep.PREPARE;
ELSE
	distep_FB_Filler:= E_FillerStep.HOME_NOZZLES_MOVE;
END_IF


(* ################################################# *)
E_FillerStep.PREPARE:
distep_FB_Filler:= E_FillerStep.CHECK_DOSING_COND;

(* ################################################# *)
E_FillerStep.CHECK_DOSING_COND:
//.IF param.dosingON AND (TankBuffer.state.tankLowLevel (*OR prodEnd*) OR lowlevelIgnore) AND pressureOK AND work THEN
IF param.dosingON AND (tankPressureLevel.state.tankLowLevel  OR lowlevelIgnore) AND pressureOK AND work AND containerOK AND (NOT liquidRefilling) THEN
	distep_FB_Filler:= E_FillerStep.START_DOSING_MODULE;
ELSIF param.dosingON AND (NOT tankPressureLevel.state.tankLowLevel) AND work AND stopping THEN	
	distep_FB_Filler:= E_FillerStep.STOP; 
ELSIF param.dosingON AND (NOT containerOK) AND work AND stopping THEN
	distep_FB_Filler:= E_FillerStep.STOP;	
ELSIF (NOT param.dosingON) THEN
	distep_FB_Filler:= E_FillerStep.START_DOSING_MODULE;	
ELSIF (NOT xStartFiller) THEN
	distep_FB_Filler:= E_FillerStep.STOP;	
ELSIF xStopFiller THEN
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.START_DOSING_MODULE:
lowlevelIgnore:= FALSE;
IF param.dosingON  THEN
	dosingModule.drive.runModule ();
END_IF
xCycleDosingON:= FALSE;
machine.tray.fastStop();
distep_FB_Filler:= E_FillerStep.CYCLE_START;

(* ################################################# *)
E_FillerStep.CYCLE_START:
state.inCycle:= TRUE;
distep_FB_Filler:= E_FillerStep.CENTR_DOWN_INIT;



(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.CENTR_DOWN_INIT:
// centring devices down 
xNozzlesPreDown:= FALSE;
xPreDownPending:= FALSE;
xDosingStartedEarly:= FALSE;
xCentrOpenedEarly:= FALSE;
xReleasedEarly:= FALSE;
TON_DelayCentrDown (IN:= FALSE, PT:= , Q=> , ET=> );
TON_CheckCentrClose (IN:= FALSE, PT:= , Q=> , ET=> );
TON_KeepCheckCentrClose (IN:= FALSE, PT:= , Q=> , ET=> );
TON_DelayNozzlesDown (IN:= FALSE, PT:= , Q=> , ET=> );
TON_DelayNozzlesUpAfterFirstDose (IN:= FALSE, PT:= , Q=> , ET=> );
TON_DelayNozzlesUpAfterDosing (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCentrDown.Q) AND (NOT TON_CheckCentrClose.Q) AND (NOT TON_KeepCheckCentrClose.Q) AND (NOT TON_DelayNozzlesDown.Q) AND 
	(NOT TON_DelayNozzlesUpAfterFirstDose.Q) AND (NOT TON_DelayNozzlesUpAfterDosing.Q) THEN
	IF (param.delayCentrDown = 0) THEN
		distep_FB_Filler:= E_FillerStep.CHECK_BARRIER_DOWN;
	ELSE
		distep_FB_Filler:= E_FillerStep.CENTR_DOWN_DELAY;	
	END_IF
END_IF

(* ################################################# *)
E_FillerStep.CENTR_DOWN_DELAY:
TON_DelayCentrDown(IN:= TRUE, PT:= timDelayCentrDown, Q=> , ET=> );
IF TON_DelayCentrDown.Q THEN
	distep_FB_Filler:= E_FillerStep.CHECK_BARRIER_DOWN;	
END_IF

(* ################################################# *)
E_FillerStep.CHECK_BARRIER_DOWN:
IF barrierSensor THEN
	distep_FB_Filler:= E_FillerStep.CENTR_CLOSE;
ELSE 
	state.err_Barrier:= TRUE;	
END_IF


(* ################################################# *)
E_FillerStep.CENTR_CLOSE:
IF (NOT param.centrON) THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_MOVE_DOWN;	
ELSE
	IF (center.param.timStart = 0) THEN
		center.fastStart ();
		distep_FB_Filler:= E_FillerStep.NOZZLES_PRE_DOWN;
	ELSE
		distep_FB_Filler:= E_FillerStep.CENTR_CLOSE_WAIT_OUT;	
	END_IF
END_IF

(* ################################################# *)
E_FillerStep.NOZZLES_PRE_DOWN:
// FIL-05: N1 goes down to NozzlesPos_SafeDown while the centring device closes (off when SafeDown <= Wait).
// Entered only after the centring close command is active (center.state.out). The move itself is started above,
// as soon as the drip tray is in (also later, in steps 160..200), the sequence does not wait for it here.
xPreDownPending:= (param.NozzlesPos_SafeDown > param.NozzlesPos_Wait);
distep_FB_Filler:= E_FillerStep.CENTR_CHECK_CLOSED;

(* ################################################# *)
E_FillerStep.CENTR_CLOSE_WAIT_OUT:
center.start ();
TON_CheckCentrClose(IN:= FALSE, PT:= T#3S, Q=> , ET=> );
IF center.state.out THEN
	IF (NOT TON_CheckCentrClose.Q) THEN
		distep_FB_Filler:= E_FillerStep.NOZZLES_PRE_DOWN;	
	END_IF
END_IF

(* ################################################# *)
E_FillerStep.CENTR_CHECK_CLOSED:
TON_CheckCentrClose(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_CheckCentrClose.Q THEN
	IF centerOnlyCheck THEN
		iCountCycleNoBottle:= iCountCycleNoBottle + 1;
		IF (iCountCycleNoBottle >= param.centerCheckCycleCnt) THEN
			state.noBottle:= TRUE;
		END_IF
		state.noDosing:= TRUE;	
		xNozzlesPreDown:= FALSE;
		xPreDownPending:= FALSE;
		distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_MOVING;
	ELSE
		IF xNozzlesPreDown THEN
			movePos_Nozzle.drive.stopMove ();
		END_IF
		state.err_CentrClose:= TRUE;
		distep_FB_Filler:= E_FillerStep.STOP;	
	END_IF
ELSIF centerCloseSens OR (NOT param.centrCtrlCloseON) THEN
	TON_CheckCentrClose(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_FB_Filler:= E_FillerStep.CENTR_CLOSE_DEBOUNCE;
END_IF

(* ################################################# *)
E_FillerStep.CENTR_CLOSE_DEBOUNCE:
TON_CheckCentrClose(IN:= TRUE, PT:= T#150MS, Q=> , ET=> );
IF centerCloseSens AND TON_CheckCentrClose.Q AND param.centrCtrlCloseON THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_DOWN_DELAY_CHECK;
ELSIF (NOT centerCloseSens) AND param.centrCtrlCloseON THEN
	TON_CheckCentrClose(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_FB_Filler:= E_FillerStep.CENTR_CHECK_CLOSED;	
ELSIF (NOT param.centrCtrlCloseON) THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_DOWN_DELAY_CHECK;
END_IF


(* ################################################# *)
E_FillerStep.NOZZLES_DOWN_DELAY_CHECK:
IF (param.delayNozzlesDown = 0) THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_MOVE_DOWN;	
ELSE
	distep_FB_Filler:= E_FillerStep.NOZZLES_DOWN_DELAY;
END_IF

(* ################################################# *)
E_FillerStep.NOZZLES_DOWN_DELAY:
TON_DelayNozzlesDown (IN:= TRUE, PT:= timDelayNozzlesDown, Q=> , ET=> );
IF TON_DelayNozzlesDown.Q THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_MOVE_DOWN;	
END_IF



(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.NOZZLES_MOVE_DOWN:
// nozzles down
xPreDownPending:= FALSE;	// FIL-05: the pre-move did not start (tray not in) - this move takes over
movePos_Nozzle.param.target:= param.NozzlesPos_StartDosing;
movePos_Nozzle.param.speed:=  param.NozzlesDownSpeed;
machine.tray.fastStop();
IF (tray.state.inOK OR trayInSensor) AND barrierSensor THEN
	IF xNozzlesPreDown AND movePos_Nozzle.state.runing THEN
		// FIL-05: N1 still on the way to NozzlesPos_SafeDown - take over the new target without stopping
		movePos_Nozzle.drive.contMove (0.0);
	ELSE
		movePos_Nozzle.drive.startMove ();
	END_IF
	IF (NOT movePos_Nozzle.state.done) THEN
		cycleCounter:= cycleCounter + 1;
		state.noDosing:= FALSE;
		distep_FB_Filler:= E_FillerStep.NOZZLES_WAIT_DOWN;	
	END_IF
ELSIF tray.state.inErr THEN
	IF xNozzlesPreDown THEN
		movePos_Nozzle.drive.stopMove ();
	END_IF
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	IF xNozzlesPreDown THEN
		movePos_Nozzle.drive.stopMove ();
	END_IF
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF


(* ################################################# *)
E_FillerStep.NOZZLES_WAIT_DOWN:
// FIL-06: start dosing during lowering once N1 passes NozzlesPos_DosingTrigger (off when DosingTrigger <= Wait).
// N1 keeps moving; DOSING_START at the bottom then does not start dosing again.
IF (param.NozzlesPos_DosingTrigger > param.NozzlesPos_Wait) AND (NOT xDosingStartedEarly) AND (NOT movePos_Nozzle.state.done) AND
	(movePos_Nozzle.state.actPos >= param.NozzlesPos_DosingTrigger)
THEN
	dosingModule.drive.start ();
	fillingCycleCounter:= fillingCycleCounter + 1;
	xDosingStartedEarly:= TRUE;
END_IF

IF movePos_Nozzle.state.done AND xNozzlesPreDown AND (NOT CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_StartDosing, 10, FALSE)) THEN
	// FIL-05: the pre-move ended before the new target was taken over - start the move to NozzlesPos_StartDosing again
	movePos_Nozzle.drive.startMove ();
ELSIF movePos_Nozzle.state.done THEN
	xNozzlesPreDown:= FALSE;
	distep_FB_Filler:= E_FillerStep.DOSING_START;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.DOSING_START:
// Dosing start
state.nozzleOnDownPos	:= TRUE;
TON_WaitForStartDosing(IN:= FALSE, PT:= , Q=> , ET=> );
movePos_Nozzle.drive.init ();
IF xDosingStartedEarly THEN
	// FIL-06: dosing already started during lowering - do not restart it (start() would reset its state)
	state.dosingRun			:= TRUE;
	distep_FB_Filler:= E_FillerStep.DOSING_WAIT_MIN_DOSE;
ELSE
	dosingModule.drive.start ();
	fillingCycleCounter:= fillingCycleCounter + 1;
	IF dosingModule.state.runing THEN
		state.dosingRun			:= TRUE;
		distep_FB_Filler:= E_FillerStep.DOSING_WAIT_MIN_DOSE;
	END_IF
END_IF

(* ################################################# *)
E_FillerStep.DOSING_WAIT_MIN_DOSE:
TON_WaitForStartDosing(IN:= TRUE, PT:= T#60S, Q=> , ET=> );
IF dosingModule.state.flowWC THEN
	// dose min ok
	distep_FB_Filler:= E_FillerStep.NOZZLES_UP_DELAY_FIRST_DOSE;
ELSIF dosingModule.state.done THEN
	// end dosing 
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_STOPPED;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	distep_FB_Filler:= E_FillerStep.DOSING_ERROR;
ELSIF dosingModule.state.allValvesClosed THEN
	// FIL-07: all valves closed - move on, the dose correction finishes in the background
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_STOPPED;
ELSIF TON_WaitForStartDosing.Q THEN
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.NOZZLES_UP_DELAY_FIRST_DOSE:
TON_DelayNozzlesUpAfterFirstDose (IN:= TRUE, PT:= timDelayNozzlesUpAfterFirstDose, Q=> , ET=> );
IF TON_DelayNozzlesUpAfterFirstDose.Q THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_UP_1;	
END_IF


(* ################################################# *)
E_FillerStep.NOZZLES_UP_1:
movePos_Nozzle.param.target:= param.NozzlesPos_InCycle2;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedInCycle1;
movePos_Nozzle.drive.startMove ();
IF (NOT movePos_Nozzle.state.done) THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_UP_1_WAIT;	
END_IF


(* ################################################# *)
E_FillerStep.NOZZLES_UP_1_WAIT:
IF dosingModule.state.done THEN
	// end dosing  - nozzles is moving 
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_MOVING;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= E_FillerStep.DOSING_ERROR;
ELSIF dosingModule.state.allValvesClosed THEN
	// FIL-07: all valves closed - move on, the dose correction finishes in the background
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_MOVING;
ELSIF movePos_Nozzle.state.actPos <= param.NozzlesPos_InCycle1 THEN
	// nozzles past pos NozzlesPos_InCycle1 - speed change
	distep_FB_Filler:= E_FillerStep.NOZZLES_UP_2;
ELSIF movePos_Nozzle.state.done THEN
	// nozzles past pos NozzlesPos_InCycle2 
	distep_FB_Filler:= E_FillerStep.WAIT_DOSING_END;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.NOZZLES_UP_2:
movePos_Nozzle.param.target:= param.NozzlesPos_InCycle2;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedInCycle2;
movePos_Nozzle.drive.contMove (0.0);
distep_FB_Filler:= E_FillerStep.NOZZLES_UP_2_WAIT;

(* ################################################# *)
E_FillerStep.NOZZLES_UP_2_WAIT:
// dosing endding
IF dosingModule.state.done THEN
	// end dosing  - nozzles is moving
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_MOVING;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= E_FillerStep.DOSING_ERROR;
ELSIF dosingModule.state.allValvesClosed THEN
	// FIL-07: all valves closed - move on, the dose correction finishes in the background
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_MOVING;
ELSIF movePos_Nozzle.state.done THEN
	// NozzlesPos_InCycle2 OK
	IF (NOT param.centrDelayOFF) THEN
		center.fastStop ();
	END_IF
	distep_FB_Filler:= E_FillerStep.WAIT_DOSING_END;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF


(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.WAIT_DOSING_END:
// wait for dosing end , nozzle on pos NozzlesPos_InCycle2
IF dosingModule.state.done THEN
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_STOPPED;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= E_FillerStep.DOSING_ERROR;
ELSIF dosingModule.state.allValvesClosed THEN
	// FIL-07: all valves closed - move on, the dose correction finishes in the background
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_STOPPED;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.DOSING_END_NOZZLES_MOVING:
// dosing end and nozzles in moving
IF (NOT param.centrDelayOFF) THEN
	center.fastStop ();
END_IF
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedAfterCycle;
movePos_Nozzle.drive.contMove (0.0);
distep_FB_Filler:= E_FillerStep.NOZZLES_MOVE_WAIT_POS;

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.DOSING_END_NOZZLES_STOPPED:
// dosing end  nozzles stoped
IF (NOT param.centrDelayOFF) THEN
	center.fastStop ();
END_IF
// manifold valve N stays open during production; it is closed only in STOP (and on leak / safety / manual / cleaning)
movePos_Nozzle.drive.init ();
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedAfterCycle;
distep_FB_Filler:= E_FillerStep.NOZZLES_UP_DELAY_CHECK;

(* ################################################# *)
E_FillerStep.NOZZLES_UP_DELAY_CHECK:
IF (param.delayNozzlesUpAfterDosin = 0) THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_MOVE_WAIT_POS;
ELSE
	distep_FB_Filler:= E_FillerStep.NOZZLES_UP_DELAY_AFTER_DOSING;	
END_IF

(* ################################################# *)
E_FillerStep.NOZZLES_MOVE_WAIT_POS:
movePos_Nozzle.drive.startMove ();
IF (NOT movePos_Nozzle.state.done) THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_WAIT_WAIT_POS;
ELSIF (NOT 	tray.state.inOK) AND (NOT trayInSensor) THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF


(* ################################################# *)
E_FillerStep.NOZZLES_UP_DELAY_AFTER_DOSING:
TON_DelayNozzlesUpAfterDosing (IN:= TRUE, PT:= timDelayNozzlesUpAfterDosing, Q=> , ET=> );
IF TON_DelayNozzlesUpAfterDosing.Q THEN
	movePos_Nozzle.drive.startMove ();
	IF (NOT movePos_Nozzle.state.done) THEN
		distep_FB_Filler:= E_FillerStep.NOZZLES_WAIT_WAIT_POS;
	END_IF
ELSIF (NOT 	tray.state.inOK) AND (NOT trayInSensor) THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.NOZZLES_WAIT_WAIT_POS:
// FIL-10: wait here until N1 is at Wait. Before, while running it went back to NOZZLES_UP_DELAY_AFTER_DOSING and
// called startMove again, which cleared state.runing during the move (and restarted it if the move had just ended).
IF movePos_Nozzle.state.done THEN
	distep_FB_Filler:= E_FillerStep.CENTR_OPEN;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.CENTR_OPEN:
center.fastStop ();
distep_FB_Filler:= E_FillerStep.CENTR_WAIT_OPEN;





(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.CENTR_WAIT_OPEN:
center.fastStop ();
IF (NOT center.state.out) AND center.state.inOK THEN	// centring device confirmed open (open sensor)
	distep_FB_Filler:= E_FillerStep.CHECK_TRAY_BARRIER_UP;	
END_IF

(* ################################################# *)
E_FillerStep.CHECK_TRAY_BARRIER_UP:
IF (tray.state.inOK OR trayInSensor) AND barrierSensor THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_FINAL_WAIT_POS;
ELSIF (NOT 	tray.state.inOK) AND (NOT trayInSensor) THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF


(* ################################################# *)
E_FillerStep.NOZZLES_FINAL_WAIT_POS:
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedAfterCycle;
IF movePos_Nozzle.state.done THEN
	distep_FB_Filler:= E_FillerStep.CHECK_NO_DOSING;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.CHECK_NO_DOSING:
IF state.noDosing THEN
	distep_FB_Filler:= E_FillerStep.NO_DOSING_DELAY_RESET;	
ELSE
	distep_FB_Filler:= E_FillerStep.WAIT_DOSING_DONE;	
END_IF

(* ################################################# *)
E_FillerStep.WAIT_DOSING_DONE:
// FIL-07: the nozzles went up as soon as all valves closed; wait for the dose correction to finish
// before the cycle is done (MC12 gets product OK from the final dose).
IF dosingModule.state.done THEN
	distep_FB_Filler:= E_FillerStep.RELEASE_TRAY;
ELSIF dosingModule.state.error THEN
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= E_FillerStep.DOSING_ERROR;
END_IF

(* ################################################# *)
E_FillerStep.NO_DOSING_DELAY_RESET:
TON_DelayNozzlesUpAfterFirstDose (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayNozzlesUpAfterFirstDose.Q) THEN
	distep_FB_Filler:= E_FillerStep.NO_DOSING_DELAY;	
END_IF

(* ################################################# *)
E_FillerStep.NO_DOSING_DELAY:
TON_DelayNozzlesUpAfterFirstDose (IN:= TRUE, PT:= T#3S, Q=> , ET=> );
IF TON_DelayNozzlesUpAfterFirstDose.Q THEN
	distep_FB_Filler:= E_FillerStep.RELEASE_TRAY;	
END_IF



(* ################################################# *)
E_FillerStep.RELEASE_TRAY:
IF CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE) THEN
	IF (NOT xReleasedEarly) THEN
		// FIL-08: after an early release do not set done again - a new start() may have cleared it already
		state.done:= TRUE;
		state.doneCycle:= TRUE;
	END_IF
	tray.start ();
ELSIF (NOT CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE)) THEN
	distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_STOPPED;
END_IF
IF tray.state.out THEN
	distep_FB_Filler:= E_FillerStep.TRAY_RELEASED;
END_IF


(* ################################################# *)
E_FillerStep.TRAY_RELEASED:
distep_FB_Filler:= E_FillerStep.CYCLE_DONE;

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.CYCLE_DONE:
state.nozzleOnDownPos	:= FALSE;
IF (NOT xReleasedEarly) THEN
	state.done:= TRUE;
	state.doneCycle:= TRUE;
	xStartFiller:= FALSE;
END_IF
// FIL-08: after an early release keep done/xStartFiller as they are - a start() for the next cycle is not lost
xCentrOpenedEarly:= FALSE;
xReleasedEarly:= FALSE;
state.inCycle:= FALSE;
state.dosingRun			:= FALSE;
dosingModule.drive.clrDone ();
xStopFiller:= FALSE;
distep_FB_Filler:= E_FillerStep.CYCLE_DONE_END;

(* ################################################# *)
E_FillerStep.CYCLE_DONE_END:
distep_FB_Filler:= E_FillerStep.IDLE;

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.STOP:
state.nozzleOnDownPos	:= FALSE;
xNozzlesPreDown:= FALSE;
xPreDownPending:= FALSE;
xDosingStartedEarly:= FALSE;
xCentrOpenedEarly:= FALSE;
xReleasedEarly:= FALSE;
lowlevelIgnore:= FALSE;
state.done:= FALSE;
state.doneCycle:= FALSE;
state.doneBack:= FALSE;
state.inCycle:= FALSE;
state.runing:= FALSE;
state.inCycle:= FALSE;
tray.deactive ();
inputValve.deactive ();
dosingModule.drive.stop ();
tankBuffer.drive.stop ();
dosingModule.drive.stopModule ();
vN_ManifoldValve.fastStop();
distep_FB_Filler:= E_FillerStep.STOP_END;

(* ################################################# *)
E_FillerStep.STOP_END:
xStartFiller:= FALSE;
xStopFiller:= FALSE;
distep_FB_Filler:= E_FillerStep.IDLE;


(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.DOSING_ERROR:
// dosing error
state.nozzleOnDownPos	:= FALSE;
movePos_Nozzle.drive.stopMove ();
distep_FB_Filler:= E_FillerStep.DOSING_ERROR_END;

(* ################################################# *)
E_FillerStep.DOSING_ERROR_END:
distep_FB_Filler:= E_FillerStep.STOP;

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.HOME_NOZZLES_MOVE:
// nozzles down
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesDownSpeed/2;
IF barrierSensor THEN
	movePos_Nozzle.drive.startMove ();
	IF (NOT movePos_Nozzle.state.done) THEN
		distep_FB_Filler:= E_FillerStep.HOME_NOZZLES_WAIT;
	END_IF
ELSE
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF


(* ################################################# *)
E_FillerStep.HOME_NOZZLES_WAIT:
IF movePos_Nozzle.state.done THEN
	movePos_Nozzle.drive.init ();
	distep_FB_Filler:= E_FillerStep.HOME_DONE;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barrierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.HOME_DONE:
distep_FB_Filler:= E_FillerStep.PREPARE;



END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)

