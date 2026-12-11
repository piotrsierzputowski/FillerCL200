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
	distep						: DINT;
END_VAR
VAR
	xStartFiller						: BOOL;
	xStopFiller							: BOOL;
	
	distep_FB_Filler					: DINT:= 0;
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
IF (NOT enable) AND (distep_FB_Filler > 0) AND (distep_FB_Filler <> 5000) AND (distep_FB_Filler <> 5010) THEN
	distep_FB_Filler:= 5000;	
END_IF

IF (NOT initStatus) AND (distep_FB_Filler > 0) AND (distep_FB_Filler <> 5000) AND (distep_FB_Filler <> 5010) THEN
	movePos_Nozzle.drive.stopMove ();	
	distep_FB_Filler:= 5000;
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
0:
IF enable AND (NOT extError) AND xStartFiller (*AND (NOT cycleEnd)*) THEN
	state.done:= FALSE;
	state.doneCycle:= FALSE;
	state.doneBack:= FALSE;
	state.inCycle:= FALSE;
	state.runing:= TRUE;
	tray.activate ();
	center.activate ();
	//spillway.activate ();
	inputValve.activate ();
	
	IF param.centrON AND (center.param.timStart = 0)  THEN
		center.fastStart ();	
	END_IF
	state.nozzleOnDownPos	:= FALSE;
	distep_FB_Filler:= 10;
(*ELSIF cycleEnd AND xStartFiller THEN
	xStartFiller:= FALSE;*)
ELSIF (NOT xStartFiller) AND (NOT testCycle) THEN
	IF dosingModule.state.flowNC OR dosingModule.state.flowWC THEN
		IF param.pumpStartStop THEN
			dosingModule.drive.stopModule ();
			dosingModule.drive.init ();
		END_IF
		//dosingModule.drive.stopModule ();
		//dosingModule.drive.init ();
	END_IF
END_IF

(* ################################################# *)
10:
vN_ManifoldValve.fastStart();
movePos_C1.drive.init ();
movePos_Nozzle.drive.init ();
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) AND
	CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE) AND
		vN_ManifoldValve.state.outOK THEN
	distep_FB_Filler:= 20;
ELSE
	distep_FB_Filler:= 8000;
END_IF


(* ################################################# *)
20:
distep_FB_Filler:= 30;

(* ################################################# *)
30:
//.IF param.dosingON AND (TankBuffer.state.tankLowLevel (*OR prodEnd*) OR lowlevelIgnore) AND pressureOK AND work THEN
IF param.dosingON AND (tankPressureLevel.state.tankLowLevel (*OR prodEnd*) OR lowlevelIgnore) AND pressureOK AND work AND containerOK AND (NOT liquidRefilling) THEN
	distep_FB_Filler:= 40;
//ELSIF param.dosingON AND (NOT TankBuffer.state.tankLowLevel) AND work AND stopping THEN
ELSIF param.dosingON AND (NOT tankPressureLevel.state.tankLowLevel) AND work AND stopping THEN	
	distep_FB_Filler:= 5000; 
ELSIF param.dosingON AND (NOT containerOK) AND work AND stopping THEN
	distep_FB_Filler:= 5000;	
ELSIF (NOT param.dosingON) THEN
	distep_FB_Filler:= 40;	
ELSIF (NOT xStartFiller) THEN
	distep_FB_Filler:= 5000;	
ELSIF xStopFiller THEN
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
40:
lowlevelIgnore:= FALSE;
IF param.dosingON  THEN
	dosingModule.drive.runModule ();
END_IF
xCycleDosingON:= FALSE;
machine.tray.fastStop();
distep_FB_Filler:= 50;

(* ################################################# *)
50:
state.inCycle:= TRUE;
distep_FB_Filler:= 100;



(* #################################################################################### *)
(* ################################################# *)
100:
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
		distep_FB_Filler:= 120;
	ELSE
		distep_FB_Filler:= 110;	
	END_IF
END_IF

(* ################################################# *)
110:
TON_DelayCentrDown(IN:= TRUE, PT:= timDelayCentrDown, Q=> , ET=> );
IF TON_DelayCentrDown.Q THEN
	distep_FB_Filler:= 120;	
END_IF

(* ################################################# *)
120:
MovePos_C1.param.target:= param.CentrPos_Dosing;
MovePos_C1.param.speed:=  param.CentrDownSpeed;
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Dosing, 10, FALSE) THEN
	distep_FB_Filler:= 140;
ELSE
	IF barierSensor THEN
		movePos_C1.drive.startMove ();
		distep_FB_Filler:= 130;
	ELSE 
		state.err_Barier:= TRUE;	
	END_IF
END_IF


(* ################################################# *)
130:
IF movePos_C1.state.done THEN
	movePos_C1.drive.init ();
	distep_FB_Filler:= 140;
ELSIF MovePos_C1.state.error THEN
	movePos_C1.drive.init ();
	state.err_AxisC:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
140:
IF (NOT param.centrON) THEN
	distep_FB_Filler:= 300;	
ELSE
	IF (center.param.timStart = 0) THEN
		center.fastStart ();
		distep_FB_Filler:= 160;
	ELSE
		distep_FB_Filler:= 150;	
	END_IF
END_IF

(* ################################################# *)
150:
center.start ();
TON_CheckCentrClose(IN:= FALSE, PT:= T#3S, Q=> , ET=> );
IF center.state.out THEN
	IF (NOT TON_CheckCentrClose.Q) THEN
		distep_FB_Filler:= 160;	
	END_IF
END_IF

(* ################################################# *)
160:
TON_CheckCentrClose(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_CheckCentrClose.Q THEN
	IF centerOnlyCheck THEN
		iCountCycleNoBottle:= iCountCycleNoBottle + 1;
		IF (iCountCycleNoBottle >= param.centerCheckCycleCnt) THEN
			state.noBottle:= TRUE;
		END_IF
		state.noDosing:= TRUE;	
		distep_FB_Filler:= 900;
	ELSE
		state.err_CentrClose:= TRUE;
		distep_FB_Filler:= 5000;	
	END_IF
ELSIF centerCloseSens OR (NOT param.centrCtrlCloseON) THEN
	TON_CheckCentrClose(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_FB_Filler:= 162;
END_IF

(* ################################################# *)
162:
TON_CheckCentrClose(IN:= TRUE, PT:= T#150MS, Q=> , ET=> );
IF centerCloseSens AND TON_CheckCentrClose.Q AND param.centrCtrlCloseON THEN
	distep_FB_Filler:= 170;
ELSIF (NOT centerCloseSens) AND param.centrCtrlCloseON THEN
	TON_CheckCentrClose(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_FB_Filler:= 160;	
ELSIF (NOT param.centrCtrlCloseON) THEN
	distep_FB_Filler:= 170;
END_IF


(* ################################################# *)
170:
IF (param.delayNozzlesDown = 0) THEN
	distep_FB_Filler:= 300;	
ELSE
	distep_FB_Filler:= 200;
END_IF

(* ################################################# *)
200:
TON_DelayNozzlesDown (IN:= TRUE, PT:= timDelayNozzlesDown, Q=> , ET=> );
IF TON_DelayNozzlesDown.Q THEN
	distep_FB_Filler:= 300;	
END_IF



(* #################################################################################### *)
(* ################################################# *)
300:
// zjazd wylewek
movePos_Nozzle.param.target:= param.NozzlesPos_StartDosing;
movePos_Nozzle.param.speed:=  param.NozzlesDownSpeed;
machine.tray.fastStop();
IF (tray.state.inOK OR trayInSensor) AND barierSensor THEN
	movePos_Nozzle.drive.startMove ();
	IF (NOT movePos_Nozzle.state.done) THEN
		cycleCounter:= cycleCounter + 1;
		state.noDosing:= FALSE;
		distep_FB_Filler:= 310;	
	END_IF
ELSIF tray.state.inErr THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF


(* ################################################# *)
310:
(*IF movePos_Nozzle.state.actPos > (param.NozzlesPos_StartDosing - 300) AND (NOT dosingModule.state.runing) THEN
	dosingModule.drive.start ();	
	state.dosingRun			:= TRUE;
END_IF*)
IF movePos_Nozzle.state.done THEN
	//movePos_Nozzle.drive.clrDone ();
	distep_FB_Filler:= 320;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
320:
// Dosing start
state.nozzleOnDownPos	:= TRUE;
TON_WaitForStartDosing(IN:= FALSE, PT:= , Q=> , ET=> );
movePos_Nozzle.drive.init ();
dosingModule.drive.start ();
fillingCycleCounter:= fillingCycleCounter + 1;
IF dosingModule.state.runing THEN
	state.dosingRun			:= TRUE;
	distep_FB_Filler:= 330;
END_IF

(* ################################################# *)
330:
TON_WaitForStartDosing(IN:= TRUE, PT:= T#60S, Q=> , ET=> );
IF dosingModule.state.flowWC THEN
	// dose min ok
	distep_FB_Filler:= 340;
ELSIF dosingModule.state.done THEN
	// end dosing 
	distep_FB_Filler:= 1000;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	distep_FB_Filler:= 6000;
(*ELSIF (NOT initStatus) THEN
	movePos_Nozzle.drive.stopMove ();
	distep_FB_Filler:= 5000;*)
ELSIF TON_WaitForStartDosing.Q THEN
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
340:
TON_DelayNozzlesUpAfterFirstDose (IN:= TRUE, PT:= timDelayNozzlesUpAfterFirstDose, Q=> , ET=> );
IF TON_DelayNozzlesUpAfterFirstDose.Q THEN
	distep_FB_Filler:= 400;	
END_IF


(* ################################################# *)
400:
movePos_Nozzle.param.target:= param.NozzlesPos_InCycle2;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedInCycle1;
movePos_Nozzle.drive.startMove ();
IF (NOT movePos_Nozzle.state.done) THEN
	distep_FB_Filler:= 410;	
END_IF


(* ################################################# *)
410:
IF dosingModule.state.done THEN
	// end dosing  - nozzles is moving 
	distep_FB_Filler:= 900;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= 6000;
ELSIF movePos_Nozzle.state.actPos <= param.NozzlesPos_InCycle1 THEN
	// wylewki odn pos NozzlesPos_InCycle1 - zmiana predkosci
	distep_FB_Filler:= 500;
ELSIF movePos_Nozzle.state.done THEN
	// wylewki odn pos NozzlesPos_InCycle2 
	distep_FB_Filler:= 600;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* #################################################################################### *)
(* ################################################# *)
500:
movePos_Nozzle.param.target:= param.NozzlesPos_InCycle2;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedInCycle2;
movePos_Nozzle.drive.contMove (0.0);
distep_FB_Filler:= 510;

(* ################################################# *)
510:
// dosing endding
IF dosingModule.state.done THEN
	// end dosing  - nozzles is moving
	distep_FB_Filler:= 900;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= 6000;
ELSIF movePos_Nozzle.state.done THEN
	// NozzlesPos_InCycle2 OK
	//movePos_Nozzle.drive.clrDone ();
	IF (NOT param.centrDelayOFF) THEN
		center.fastStop ();
	END_IF
	distep_FB_Filler:= 600;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF


(* #################################################################################### *)
(* ################################################# *)
600:
// wait for dosing end , nozzle on pos NozzlesPos_InCycle2
IF dosingModule.state.done THEN
	distep_FB_Filler:= 1000;
ELSIF dosingModule.state.error THEN
	// error during dosing 
	state.err_DosingCycle:= TRUE;
	distep_FB_Filler:= 6000;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* #################################################################################### *)
(* ################################################# *)
900:
// dosing end and nozzles in moving
IF (NOT param.centrDelayOFF) THEN
	center.fastStop ();
END_IF
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedAfterCycle;
movePos_Nozzle.drive.contMove (0.0);
distep_FB_Filler:= 1020;

(* #################################################################################### *)
(* ################################################# *)
1000:
// dosing end  nozzles stoped
IF (NOT param.centrDelayOFF) THEN
	center.fastStop ();
END_IF
vN_ManifoldValve.fastStop();
movePos_Nozzle.drive.init ();
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedAfterCycle;
distep_FB_Filler:= 1010;

(* ################################################# *)
1010:
IF (param.delayNozzlesUpAfterDosin = 0) THEN
	distep_FB_Filler:= 1020;
ELSE
	distep_FB_Filler:= 1030;	
END_IF

(* ################################################# *)
1020:
movePos_Nozzle.drive.startMove ();
IF (NOT movePos_Nozzle.state.done) THEN
	distep_FB_Filler:= 1040;
ELSIF (NOT 	tray.state.inOK) AND (NOT trayInSensor) THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF


(* ################################################# *)
1030:
TON_DelayNozzlesUpAfterDosing (IN:= TRUE, PT:= timDelayNozzlesUpAfterDosing, Q=> , ET=> );
IF TON_DelayNozzlesUpAfterDosing.Q THEN
	movePos_Nozzle.drive.startMove ();
	IF (NOT movePos_Nozzle.state.done) THEN
		distep_FB_Filler:= 1040;
	END_IF
ELSIF (NOT 	tray.state.inOK) AND (NOT trayInSensor) THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
1040:
IF movePos_Nozzle.state.done THEN
	//movePos_Nozzle.drive.clrDone ();
	distep_FB_Filler:= 1050;
ELSIF movePos_Nozzle.state.runing THEN
	distep_FB_Filler:= 1030;	
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
1050:
center.fastStop ();
distep_FB_Filler:= 1100;





(* #################################################################################### *)
(* ################################################# *)
1100:
center.fastStop ();
IF (NOT center.state.out) THEN
	distep_FB_Filler:= 1110;	
END_IF

(* ################################################# *)
1110:
MovePos_C1.param.target:= param.CentrPos_Wait;
MovePos_C1.param.speed:=  param.CentrUpSpeed;
IF (tray.state.inOK OR trayInSensor) AND barierSensor THEN
	IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) THEN
		distep_FB_Filler:= 1130;
	ELSE
		movePos_C1.drive.startMove ();
		distep_FB_Filler:= 1120;
	END_IF
ELSIF (NOT 	tray.state.inOK) AND (NOT trayInSensor) THEN
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF


(* ################################################# *)
1120:
IF movePos_C1.state.done THEN
	movePos_C1.drive.init ();
	distep_FB_Filler:= 1130;
ELSIF MovePos_C1.state.error THEN
	movePos_C1.drive.init ();
	state.err_AxisC:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
1130:
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesUpSpeedAfterCycle;
IF movePos_Nozzle.state.done THEN
	//movePos_Nozzle.drive.clrDone ();
	distep_FB_Filler:= 1140;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
1140:
IF state.noDosing THEN
	distep_FB_Filler:= 1150;	
ELSE
	distep_FB_Filler:= 1200;	
END_IF

(* ################################################# *)
1150:
TON_DelayNozzlesUpAfterFirstDose (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayNozzlesUpAfterFirstDose.Q) THEN
	distep_FB_Filler:= 1160;	
END_IF

(* ################################################# *)
1160:
TON_DelayNozzlesUpAfterFirstDose (IN:= TRUE, PT:= T#3S, Q=> , ET=> );
IF TON_DelayNozzlesUpAfterFirstDose.Q THEN
	distep_FB_Filler:= 1200;	
END_IF



(* ################################################# *)
1200:
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) AND
	CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE) THEN
	state.done:= TRUE;
	state.doneCycle:= TRUE;
	tray.start ();
ELSIF (NOT CHECK_POSITION(movePos_Nozzle.state.actPos, param.NozzlesPos_Wait, 10, FALSE)) THEN
	distep_FB_Filler:= 1000;
END_IF
IF tray.state.out THEN
	distep_FB_Filler:= 1220;
(*ELSIF (NOT initStatus) THEN
	movePos_Nozzle.drive.stopMove ();
	distep_FB_Filler:= 5000;*)
END_IF


(* ################################################# *)
1220:
distep_FB_Filler:= 2000;

(* #################################################################################### *)
(* ################################################# *)
2000:
state.nozzleOnDownPos	:= FALSE;
state.done:= TRUE;
state.doneCycle:= TRUE;
state.inCycle:= FALSE;
state.dosingRun			:= FALSE;
dosingModule.drive.clrDone ();
xStartFiller:= FALSE;
xStopFiller:= FALSE;
distep_FB_Filler:= 2010;

(* ################################################# *)
2010:
distep_FB_Filler:= 0;

(* #################################################################################### *)
(* ################################################# *)
5000:
state.nozzleOnDownPos	:= FALSE;
lowlevelIgnore:= FALSE;
state.done:= FALSE;
state.doneCycle:= FALSE;
state.doneBack:= FALSE;
state.inCycle:= FALSE;
state.runing:= FALSE;
state.inCycle:= FALSE;
tray.deactive ();
//center.deactive ();
//spillway.deactive ();
inputValve.deactive ();
dosingModule.drive.stop ();
tankBuffer.drive.stop ();
dosingModule.drive.stopModule ();
vN_ManifoldValve.fastStop();
distep_FB_Filler:= 5010;

(* ################################################# *)
5010:
xStartFiller:= FALSE;
xStopFiller:= FALSE;
distep_FB_Filler:= 0;


(* #################################################################################### *)
(* ################################################# *)
6000:
// dosing error
state.nozzleOnDownPos	:= FALSE;
movePos_C1.drive.stopMove ();
movePos_Nozzle.drive.stopMove ();
distep_FB_Filler:= 6010;

(* ################################################# *)
6010:
distep_FB_Filler:= 5000;

(* #################################################################################### *)
(* ################################################# *)
8000:
movePos_C1.param.target:= param.CentrPos_Wait;
movePos_C1.param.speed:=  param.CentrDownSpeed/2;
IF CHECK_POSITION(movePos_C1.state.actPos, param.CentrPos_Wait, 10, FALSE) THEN
	distep_FB_Filler:= 8020;
ELSE
	IF barierSensor THEN
		movePos_C1.drive.startMove ();
		distep_FB_Filler:= 8010;
	ELSIF (NOT 	barierSensor) THEN
		state.err_Barier:= TRUE;
		distep_FB_Filler:= 5000;
	END_IF
END_IF


(* ################################################# *)
8010:
IF movePos_C1.state.done THEN
	movePos_C1.drive.init ();
	distep_FB_Filler:= 8020;
ELSIF MovePos_C1.state.error THEN
	movePos_C1.drive.init ();
	state.err_AxisC:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_C1.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
8020:
// zjazd wylewek
movePos_Nozzle.param.target:= param.NozzlesPos_Wait;
movePos_Nozzle.param.speed:=  param.NozzlesDownSpeed/2;
IF barierSensor THEN
	movePos_Nozzle.drive.startMove ();
	IF (NOT movePos_Nozzle.state.done) THEN
		distep_FB_Filler:= 8030;
	END_IF
ELSE
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF


(* ################################################# *)
8030:
IF movePos_Nozzle.state.done THEN
	//movePos_Nozzle.drive.clrDone ();
	movePos_Nozzle.drive.init ();
	distep_FB_Filler:= 8040;
ELSIF movePos_Nozzle.state.error THEN
	movePos_Nozzle.drive.init ();
	state.err_AxisNozzle:= TRUE;
	distep_FB_Filler:= 5000;
ELSIF (NOT barierSensor) THEN
	movePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_Filler:= 5000;
END_IF

(* ################################################# *)
8040:
distep_FB_Filler:= 20;



END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)

