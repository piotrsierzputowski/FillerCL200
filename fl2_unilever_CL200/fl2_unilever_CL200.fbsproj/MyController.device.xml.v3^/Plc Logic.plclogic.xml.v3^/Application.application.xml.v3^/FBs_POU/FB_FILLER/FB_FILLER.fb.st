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
	barierSensor				: BOOL;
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
	movePos_C1					: MOVE_POS;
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
movePos_C1.drive.init ();
movePos_Nozzle.drive.init ();
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) AND
	CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE) AND
		vN_ManifoldValve.state.outOK THEN
	distep_FB_Filler:= E_FillerStep.PREPARE;
ELSE
	distep_FB_Filler:= E_FillerStep.HOME_C1_MOVE;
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
// zjazd centrownikow 
TON_DelayCentrDown (IN:= FALSE, PT:= , Q=> , ET=> );
TON_CheckCentrClose (IN:= FALSE, PT:= , Q=> , ET=> );
TON_KeepCheckCentrClose (IN:= FALSE, PT:= , Q=> , ET=> );
TON_DelayNozzlesDown (IN:= FALSE, PT:= , Q=> , ET=> );
TON_DelayNozzlesUpAfterFirstDose (IN:= FALSE, PT:= , Q=> , ET=> );
TON_DelayNozzlesUpAfterDosing (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCentrDown.Q) AND (NOT TON_CheckCentrClose.Q) AND (NOT TON_KeepCheckCentrClose.Q) AND (NOT TON_DelayNozzlesDown.Q) AND 
	(NOT TON_DelayNozzlesUpAfterFirstDose.Q) AND (NOT TON_DelayNozzlesUpAfterDosing.Q) THEN
	IF (param.delayCentrDown = 0) THEN
		distep_FB_Filler:= E_FillerStep.C1_MOVE_DOSING_POS;
	ELSE
		distep_FB_Filler:= E_FillerStep.CENTR_DOWN_DELAY;	
	END_IF
END_IF

(* ################################################# *)
E_FillerStep.CENTR_DOWN_DELAY:
TON_DelayCentrDown(IN:= TRUE, PT:= timDelayCentrDown, Q=> , ET=> );
IF TON_DelayCentrDown.Q THEN
	distep_FB_Filler:= E_FillerStep.C1_MOVE_DOSING_POS;	
END_IF

(* ################################################# *)
E_FillerStep.C1_MOVE_DOSING_POS:
MovePos_C1.param.target:= param.CentrPos_Dosing;
MovePos_C1.param.speed:=  param.CentrDownSpeed;
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Dosing, 10, FALSE) THEN
	distep_FB_Filler:= E_FillerStep.CENTR_CLOSE;
ELSE
	IF barierSensor THEN
		movePos_C1.drive.startMove ();
		distep_FB_Filler:= E_FillerStep.C1_WAIT_DOSING_POS;
	ELSE 
		state.err_Barier:= TRUE;	
	END_IF
END_IF


(* ################################################# *)
E_FillerStep.C1_WAIT_DOSING_POS:
IF movePos_C1.state.done THEN
	movePos_C1.drive.init ();
	distep_FB_Filler:= E_FillerStep.CENTR_CLOSE;
ELSIF MovePos_C1.state.error THEN
	movePos_C1.drive.init ();
	state.err_AxisC:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.CENTR_CLOSE:
IF (NOT param.centrON) THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_MOVE_DOWN;	
ELSE
	IF (center.param.timStart = 0) THEN
		center.fastStart ();
		distep_FB_Filler:= E_FillerStep.CENTR_CHECK_CLOSED;
	ELSE
		distep_FB_Filler:= E_FillerStep.CENTR_CLOSE_WAIT_OUT;	
	END_IF
END_IF

(* ################################################# *)
E_FillerStep.CENTR_CLOSE_WAIT_OUT:
center.start ();
TON_CheckCentrClose(IN:= FALSE, PT:= T#3S, Q=> , ET=> );
IF center.state.out THEN
	IF (NOT TON_CheckCentrClose.Q) THEN
		distep_FB_Filler:= E_FillerStep.CENTR_CHECK_CLOSED;	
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
		distep_FB_Filler:= E_FillerStep.DOSING_END_NOZZLES_MOVING;
	ELSE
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
// zjazd wylewek
movePos_Nozzle.param.target:= param.NozzlesPos_StartDosing;
movePos_Nozzle.param.speed:=  param.NozzlesDownSpeed;
machine.tray.fastStop();
IF (tray.state.inOK OR trayInSensor) AND barierSensor THEN
	movePos_Nozzle.drive.startMove ();
	IF (NOT movePos_Nozzle.state.done) THEN
		cycleCounter:= cycleCounter + 1;
		state.noDosing:= FALSE;
		distep_FB_Filler:= E_FillerStep.NOZZLES_WAIT_DOWN;	
	END_IF
ELSIF tray.state.inErr THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF


(* ################################################# *)
E_FillerStep.NOZZLES_WAIT_DOWN:
// TODO FIL-06: start dozowania od progu pozycji N1 (actPos > NozzlesPos_StartDosing - 300) zamiast czekania na done - wersja zakomentowana w historii Git (commit 2ea15ed).
IF movePos_Nozzle.state.done THEN
	distep_FB_Filler:= E_FillerStep.DOSING_START;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.DOSING_START:
// Dosing start
state.nozzleOnDownPos	:= TRUE;
TON_WaitForStartDosing(IN:= FALSE, PT:= , Q=> , ET=> );
movePos_Nozzle.drive.init ();
dosingModule.drive.start ();
fillingCycleCounter:= fillingCycleCounter + 1;
IF dosingModule.state.runing THEN
	state.dosingRun			:= TRUE;
	distep_FB_Filler:= E_FillerStep.DOSING_WAIT_MIN_DOSE;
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
ELSIF movePos_Nozzle.state.actPos <= param.NozzlesPos_InCycle1 THEN
	// wylewki odn pos NozzlesPos_InCycle1 - zmiana predkosci
	distep_FB_Filler:= E_FillerStep.NOZZLES_UP_2;
ELSIF movePos_Nozzle.state.done THEN
	// wylewki odn pos NozzlesPos_InCycle2 
	distep_FB_Filler:= E_FillerStep.WAIT_DOSING_END;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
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
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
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
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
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
vN_ManifoldValve.fastStop();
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
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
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
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.NOZZLES_WAIT_WAIT_POS:
IF movePos_Nozzle.state.done THEN
	distep_FB_Filler:= E_FillerStep.CENTR_OPEN;
ELSIF movePos_Nozzle.state.runing THEN
	distep_FB_Filler:= E_FillerStep.NOZZLES_UP_DELAY_AFTER_DOSING;	
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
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
IF (NOT center.state.out) THEN
	distep_FB_Filler:= E_FillerStep.C1_MOVE_WAIT_POS;	
END_IF

(* ################################################# *)
E_FillerStep.C1_MOVE_WAIT_POS:
MovePos_C1.param.target:= param.CentrPos_Wait;
MovePos_C1.param.speed:=  param.CentrUpSpeed;
IF (tray.state.inOK OR trayInSensor) AND barierSensor THEN
	IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) THEN
		distep_FB_Filler:= E_FillerStep.NOZZLES_FINAL_WAIT_POS;
	ELSE
		movePos_C1.drive.startMove ();
		distep_FB_Filler:= E_FillerStep.C1_WAIT_WAIT_POS;
	END_IF
ELSIF (NOT 	tray.state.inOK) AND (NOT trayInSensor) THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF


(* ################################################# *)
E_FillerStep.C1_WAIT_WAIT_POS:
IF movePos_C1.state.done THEN
	movePos_C1.drive.init ();
	distep_FB_Filler:= E_FillerStep.NOZZLES_FINAL_WAIT_POS;
ELSIF MovePos_C1.state.error THEN
	movePos_C1.drive.init ();
	state.err_AxisC:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Barier:= TRUE;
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
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.CHECK_NO_DOSING:
IF state.noDosing THEN
	distep_FB_Filler:= E_FillerStep.NO_DOSING_DELAY_RESET;	
ELSE
	distep_FB_Filler:= E_FillerStep.RELEASE_TRAY;	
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
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) AND
	CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE) THEN
	state.done:= TRUE;
	state.doneCycle:= TRUE;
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
state.done:= TRUE;
state.doneCycle:= TRUE;
state.inCycle:= FALSE;
state.dosingRun			:= FALSE;
dosingModule.drive.clrDone ();
xStartFiller:= FALSE;
xStopFiller:= FALSE;
distep_FB_Filler:= E_FillerStep.CYCLE_DONE_END;

(* ################################################# *)
E_FillerStep.CYCLE_DONE_END:
distep_FB_Filler:= E_FillerStep.IDLE;

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.STOP:
state.nozzleOnDownPos	:= FALSE;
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
movePos_C1.drive.stopMove ();
movePos_Nozzle.drive.stopMove ();
distep_FB_Filler:= E_FillerStep.DOSING_ERROR_END;

(* ################################################# *)
E_FillerStep.DOSING_ERROR_END:
distep_FB_Filler:= E_FillerStep.STOP;

(* #################################################################################### *)
(* ################################################# *)
E_FillerStep.HOME_C1_MOVE:
movePos_C1.param.target:= param.CentrPos_Wait;
movePos_C1.param.speed:=  param.CentrDownSpeed/2;
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) THEN
	distep_FB_Filler:= E_FillerStep.HOME_NOZZLES_MOVE;
ELSE
	IF barierSensor THEN
		movePos_C1.drive.startMove ();
		distep_FB_Filler:= E_FillerStep.HOME_C1_WAIT;
	ELSIF (NOT 	barierSensor) THEN
		state.err_Barier:= TRUE;
		distep_FB_Filler:= E_FillerStep.STOP;
	END_IF
END_IF


(* ################################################# *)
E_FillerStep.HOME_C1_WAIT:
IF movePos_C1.state.done THEN
	movePos_C1.drive.init ();
	distep_FB_Filler:= E_FillerStep.HOME_NOZZLES_MOVE;
ELSIF MovePos_C1.state.error THEN
	movePos_C1.drive.init ();
	state.err_AxisC:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
ELSIF (NOT barierSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.HOME_NOZZLES_MOVE:
// zjazd wylewek
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesDownSpeed/2;
IF barierSensor THEN
	movePos_Nozzle.drive.startMove ();
	IF (NOT movePos_Nozzle.state.done) THEN
		distep_FB_Filler:= E_FillerStep.HOME_NOZZLES_WAIT;
	END_IF
ELSE
	state.err_Barier:= TRUE;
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
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= E_FillerStep.STOP;
END_IF

(* ################################################# *)
E_FillerStep.HOME_DONE:
distep_FB_Filler:= E_FillerStep.PREPARE;



END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)

