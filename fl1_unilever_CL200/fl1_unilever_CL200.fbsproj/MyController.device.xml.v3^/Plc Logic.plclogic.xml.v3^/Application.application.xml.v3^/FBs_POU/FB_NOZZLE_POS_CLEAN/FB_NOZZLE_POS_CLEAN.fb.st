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
VAR_INPUT
	enable						: BOOL;
	extError					: BOOL;	
	trayInSensor				: BOOL;
	barierSensor				: BOOL;
	initStatus					: BOOL;
	param						: NOZZLE_POS_CLEAN_PARAM;
END_VAR
VAR_IN_OUT
	movePos_C1					: MOVE_POS;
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
0:
IF enable AND (NOT extError) AND xStartCleanPos (*AND (NOT cycleEnd)*) THEN
	state.done:= FALSE;
	state.doneBack:= FALSE;
	state.runing:= TRUE;
	//tray.activate ();
	//center.activate ();
	sealingCleanValve.activate ();
	distep_FB_NozzleClean:= 50;
ELSIF enable AND (NOT extError) AND xStartBack (*AND (NOT cycleEnd)*) THEN
	state.done:= FALSE;
	state.doneBack:= FALSE;
	state.runing:= TRUE;
	//tray.activate ();
	//center.activate ();
	sealingCleanValve.activate ();
	distep_FB_NozzleClean:= 200;
END_IF

(* ################################################# *)
50:
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.NozzlesUpSpeed;
MovePos_Nozzle.param.target:= param.NozzlesPos_Norm;
distep_FB_NozzleClean:= 60;

(* ################################################# *)
60:
//IF tray.state.inOK AND trayInSensor THEN
	MovePos_Nozzle.drive.startMove ();
//END_IF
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
ELSIF (NOT barierSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* #################################################################################### *)
(* ################################################# *)
100:
(*tray.fastStop ();
IF (tray.state.inOK AND trayInSensor)  THEN*)
	distep_FB_NozzleClean:= 110;
(*ELSIF tray.state.inErr THEN
	state.err_Tray:= TRUE;
	distep_FB_NozzleClean:= 5000;
END_IF*)

(* ################################################# *)
110:
(*MovePos_C1.drive.init ();
MovePos_C1.param.speed:= param.CentrDownSpeed;
MovePos_C1.param.target:= param.CentrPos_Clean;
distep_FB_NozzleClean:= 120;*)
MovePos_P1.drive.init ();
MovePos_P1.param.speed:= param.NozzlesOutSpeed;
MovePos_P1.param.target:= param.NozzlesP1Pos_Clean;
distep_FB_NozzleClean:= 120;
(* ################################################# *)
120:
//IF tray.state.inOK AND trayInSensor THEN
	//MovePos_C1.drive.startMove ();
	MovePos_P1.drive.startMove ();
//END_IF
IF MovePos_P1.state.done THEN
	MovePos_P1.drive.init ();
	distep_FB_NozzleClean:= 130;
ELSIF MovePos_P1.state.error THEN
	state.err_AxisC:= TRUE;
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
130:
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.NozzlesDownSpeed;
MovePos_Nozzle.param.target:= param.NozzlesPos_Clean;
distep_FB_NozzleClean:= 140;

(* ################################################# *)
140:
//IF tray.state.inOK AND trayInSensor THEN
	MovePos_Nozzle.drive.startMove ();
//END_IF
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
ELSIF (NOT barierSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* ################################################# *)
150:
sealingCleanValve.fastStart ();
xPositionerValvesOpen:=TRUE;
IF sealingCleanValve.state.out THEN
	distep_FB_NozzleClean:= 160;	
END_IF

(* ################################################# *)
160:
state.doneBack:= FALSE;
state.done:= TRUE;
xStartCleanPos:= FALSE;
distep_FB_NozzleClean:= 6000;



(* #################################################################################### *)
(* ################################################# *)
200:
TON_WaitForValve(IN:= FALSE, PT:= , Q=> , ET=> );

//tray.fastStop ();
sealingCleanValve.fastStop ();
IF (NOT sealingCleanValve.state.out) AND (NOT TON_WaitForValve.Q) THEN
	distep_FB_NozzleClean:= 210;	
END_IF

(* ################################################# *)
210:
TON_WaitForValve(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF TON_WaitForValve.Q THEN
	distep_FB_NozzleClean:= 300;	
END_IF

(* ################################################# *)
300:
MovePos_Nozzle.drive.init ();
MovePos_Nozzle.param.speed:= param.NozzlesUpSpeed;
MovePos_Nozzle.param.target:= param.NozzlesPos_Norm;
distep_FB_NozzleClean:= 310;

(* ################################################# *)
310:
//IF tray.state.inOK AND trayInSensor THEN
	MovePos_Nozzle.drive.startMove ();
//END_IF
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
ELSIF (NOT barierSensor) THEN
	MovePos_Nozzle.drive.stopMove ();
	state.err_Barier:= TRUE;
	distep_FB_NozzleClean:= 5000;
ELSIF extError THEN
	MovePos_Nozzle.drive.stopMove ();
	distep_FB_NozzleClean:= 5000;
END_IF

(* ################################################# *)
320:
(*MovePos_C1.drive.init ();
MovePos_C1.param.speed:= param.CentrUpSpeed;
MovePos_C1.param.target:= param.CentrPos_Norm;
distep_FB_NozzleClean:= 330;*)
MovePos_P1.drive.init ();
MovePos_P1.param.speed:= param.NozzlesInSpeed;
MovePos_P1.param.target:= param.NozzlesP1Pos_Norm;
distep_FB_NozzleClean:= 330;

(* ################################################# *)
330:
//IF tray.state.inOK AND trayInSensor THEN
	//MovePos_C1.drive.startMove ();
	MovePos_P1.drive.startMove ();
//END_IF
IF MovePos_P1.state.done THEN
	MovePos_P1.drive.init ();
	distep_FB_NozzleClean:= 340;
ELSIF MovePos_P1.state.error THEN
	state.err_AxisC:= TRUE;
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
340:
state.done:= FALSE;
state.doneBack:= TRUE;
distep_FB_NozzleClean:= 6000;




(* #################################################################################### *)
(* ################################################# *)
5000:
state.done:= FALSE;
state.doneBack:= FALSE;
state.runing:= FALSE;
//tray.deactive ();
//center.deactive ();
sealingCleanValve.deactive ();
distep_FB_NozzleClean:= 5010;

(* ################################################# *)
5010:
xStartCleanPos	:= FALSE;
xStopCleanPos	:= FALSE;
xStartBack		:= FALSE;
distep_FB_NozzleClean:= 0;


(* #################################################################################### *)
(* ################################################# *)
6000:
state.runing:= FALSE;
//tray.deactive ();
//center.deactive ();
sealingCleanValve.deactive ();
distep_FB_NozzleClean:= 6010;

(* ################################################# *)
6010:
xStartCleanPos	:= FALSE;
xStopCleanPos	:= FALSE;
xStartBack		:= FALSE;
distep_FB_NozzleClean:= 0;



END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)
