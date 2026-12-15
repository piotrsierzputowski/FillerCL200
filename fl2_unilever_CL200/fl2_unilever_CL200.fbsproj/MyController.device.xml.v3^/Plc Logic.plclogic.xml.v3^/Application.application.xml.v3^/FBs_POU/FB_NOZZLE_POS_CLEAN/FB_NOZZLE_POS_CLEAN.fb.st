__METADATA__
{
  "v3Meta": {
    "objectGuid": "bf15b900-b0bf-4a60-8bd5-d544131da7b8",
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
FUNCTION_BLOCK FB_NOZZLE_POS_CLEAN
(*
	Purpose     : Moves the nozzle and push axes to and from the nozzle cleaning position, with sealing valve and error monitoring.
	Called from : worker_autoVenting
	Inputs      : enable, extError, trayInSensor, barrierSensor, initStatus, param
	Outputs     : state, drive
	In/Out      : movePos_P1, movePos_Nozzle, tray, center, sealingCleanValve, xPositionerValvesOpen
*)
VAR_INPUT
	enable						: BOOL;
	extError					: BOOL;	
	trayInSensor				: BOOL;
	barrierSensor				: BOOL;
	initStatus					: BOOL;
	param						: NOZZLE_POS_CLEAN_PARAM;
END_VAR
VAR_IN_OUT
	movePos_P1					: MOVE_POS;
	movePos_Nozzle				: MOVE_POS;
	tray						: FB_ACTUATOR;
	center						: FB_ACTUATOR;
	sealingCleanValve			: FB_ACTUATOR;
	xPositionerValvesOpen		: BOOL;
END_VAR
VAR_OUTPUT
	state						: NOZZLE_POS_CLEAN_STATE;	
	drive: INT;
END_VAR
VAR
	xStartCleanPos						: BOOL;
	xStopCleanPos						: BOOL;
	xStartBack							: BOOL;
	
	distep_FB_NozzleClean				: DINT:= 0;
	
	TON_WaitForValve					: TON;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
work_state ();

state.distep:= distep_FB_NozzleClean;

(* ################################################################################################################# *)
(* ################################################################################################################# *)


(* ################################################################################################################# *)
(* ################################################################################################################# *)
(* ################################################# *)
(* ################################################# *)
(* ################################################# *)
CASE distep_FB_NozzleClean OF

(* ################################################# *)
0: // Idle: on clean-pos or back request activate sealing valve, 50 / 200
IF enable AND (NOT extError) AND xStartCleanPos  THEN
	state.done:= FALSE;
	state.doneBack:= FALSE;
	state.runing:= TRUE;
	sealingCleanValve.activate ();
	distep_FB_NozzleClean:= 50;
ELSIF enable AND (NOT extError) AND xStartBack  THEN
	state.done:= FALSE;
	state.doneBack:= FALSE;
	state.runing:= TRUE;
	sealingCleanValve.activate ();
	distep_FB_NozzleClean:= 200;
END_IF

(* ################################################# *)
50: // Set N1 nozzle axis target to normal position at up speed, go to 60
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.NozzlesUpSpeed;
MovePos_Nozzle.param.target:= param.NozzlesPos_Norm;
distep_FB_NozzleClean:= 60;

(* ################################################# *)
60: // Move N1 to normal position; done->100; axis/tray/barrier error->5000
	MovePos_Nozzle.drive.startMove ();
IF MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_FB_NozzleClean:= 100;
ELSIF MovePos_Nozzle.state.error THEN
	state.err_AxisNozzle:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT barrierSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* #################################################################################### *)
(* ################################################# *)
100: // Pass-through, go to 110
	distep_FB_NozzleClean:= 110;

(* ################################################# *)
110: // Set P1 axis target to cleaning position at out speed, go to 120
MovePos_P1.drive.init ();
MovePos_P1.param.speed:= param.NozzlesOutSpeed;
MovePos_P1.param.target:= param.NozzlesP1Pos_Clean;
distep_FB_NozzleClean:= 120;
(* ################################################# *)
120: // Move P1 to cleaning position; done->130; axis/tray error->5000
	MovePos_P1.drive.startMove ();
IF MovePos_P1.state.done THEN
	MovePos_P1.drive.init ();
	distep_FB_NozzleClean:= 130;
ELSIF MovePos_P1.state.error THEN
	state.err_AxisP1:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	MovePos_P1.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_P1.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* ################################################# *)
130: // Set N1 nozzle axis target to cleaning position at down speed, 140
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.NozzlesDownSpeed;
MovePos_Nozzle.param.target:= param.NozzlesPos_Clean;
distep_FB_NozzleClean:= 140;

(* ################################################# *)
140: // Move N1 to cleaning position; done->150; axis/tray/barrier err->5000
	MovePos_Nozzle.drive.startMove ();
IF MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_FB_NozzleClean:= 150;
ELSIF MovePos_Nozzle.state.error THEN
	state.err_AxisNozzle:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT barrierSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* ################################################# *)
150: // Open sealing clean valve and positioner valves, wait valve on, 160
sealingCleanValve.fastStart ();
xPositionerValvesOpen:=TRUE;
IF sealingCleanValve.state.out THEN
	distep_FB_NozzleClean:= 160;	
END_IF

(* ################################################# *)
160: // Clean position reached: set done, clear start request, go to 6000
state.doneBack:= FALSE;
state.done:= TRUE;
xStartCleanPos:= FALSE;
distep_FB_NozzleClean:= 6000;



(* #################################################################################### *)
(* ################################################# *)
200: // Back: close sealing clean valve, wait valve off, go to 210
TON_WaitForValve(IN:= FALSE, PT:= , Q=> , ET=> );

sealingCleanValve.fastStop ();
IF (NOT sealingCleanValve.state.out) AND (NOT TON_WaitForValve.Q) THEN
	distep_FB_NozzleClean:= 210;	
END_IF

(* ################################################# *)
210: // Wait 2 s for valve to close, then go to 300
TON_WaitForValve(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF TON_WaitForValve.Q THEN
	distep_FB_NozzleClean:= 300;	
END_IF

(* ################################################# *)
300: // Set N1 nozzle axis target to normal position at up speed, go to 310
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.NozzlesUpSpeed;
MovePos_Nozzle.param.target:= param.NozzlesPos_Norm;
distep_FB_NozzleClean:= 310;

(* ################################################# *)
310: // Move N1 to normal position; done->320; axis/tray/barrier err->5000
	MovePos_Nozzle.drive.startMove ();
IF MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_FB_NozzleClean:= 320;
ELSIF MovePos_Nozzle.state.error THEN
	state.err_AxisNozzle:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT barrierSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Barrier:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* ################################################# *)
320: // Set P1 axis target to normal position at in speed, go to 330
MovePos_P1.drive.init ();
MovePos_P1.param.speed:= param.NozzlesInSpeed;
MovePos_P1.param.target:= param.NozzlesP1Pos_Norm;
distep_FB_NozzleClean:= 330;

(* ################################################# *)
330: // Move P1 to normal position; done->340; axis/tray error->5000
	MovePos_P1.drive.startMove ();
IF MovePos_P1.state.done THEN
	MovePos_P1.drive.init ();
	distep_FB_NozzleClean:= 340;
ELSIF MovePos_P1.state.error THEN
	state.err_AxisP1:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF (NOT tray.state.inOK) AND (NOT trayInSensor) THEN
	MovePos_P1.drive.stopMove ();
	state.err_Tray:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_P1.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* ################################################# *)
340: // Back position reached: set doneBack, go to 6000
state.done:= FALSE;
state.doneBack:= TRUE;
distep_FB_NozzleClean:= 6000;




(* #################################################################################### *)
(* ################################################# *)
5000: // Error: clear done flags and running, deactivate sealing valve, 5010
state.done:= FALSE;
state.doneBack:= FALSE;
state.runing:= FALSE;
sealingCleanValve.deactive ();
distep_FB_NozzleClean:= 5010;

(* ################################################# *)
5010: // Clear start/stop/back requests, return to 0
xStartCleanPos	:= FALSE;
xStopCleanPos	:= FALSE;
xStartBack		:= FALSE;
distep_FB_NozzleClean:= 0;


(* #################################################################################### *)
(* ################################################# *)
6000: // End: clear running, deactivate sealing clean valve, go to 6010
state.runing:= FALSE;
sealingCleanValve.deactive ();
distep_FB_NozzleClean:= 6010;

(* ################################################# *)
6010: // Clear start/stop/back requests, return to 0
xStartCleanPos	:= FALSE;
xStopCleanPos	:= FALSE;
xStartBack		:= FALSE;
distep_FB_NozzleClean:= 0;



END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)
