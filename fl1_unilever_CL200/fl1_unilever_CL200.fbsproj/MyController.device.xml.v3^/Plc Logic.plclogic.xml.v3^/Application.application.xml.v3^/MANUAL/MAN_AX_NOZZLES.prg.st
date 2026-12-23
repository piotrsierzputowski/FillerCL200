__METADATA__
{
  "v3Meta": {
    "objectGuid": "ede08458-8d69-4443-98e7-63593e8cbdfa",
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
PROGRAM MAN_AX_NOZZLES
(*
	Purpose     : Handles manual HMI moves of the nozzle axis to min/mid/max positions and the nozzle move-to-outside sequence with PSE centring homing.
	Called from : MAN_WORK
*)
VAR
	distep_ManMoveNozzles 	: DINT:= 0;	
	distep_NozzleMng		: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
xMBRun_Nozzle_Pos_Min:= wMBRun_NozzleAxis.3;
xMBRun_Nozzle_Pos_MAX:= wMBRun_NozzleAxis.1;
xMBRun_Nozzle_Pos_Mid1:= wMBRun_NozzleAxis.12;
xMBRun_Nozzle_Pos_Mid2:= wMBRun_NozzleAxis.2;
xMBRun_Nozzle_HOME:= wMBRun_NozzleAxis.0;

xMBStop_Nozzle_Pos_Min:= wMBStop_NozzleAxis.3;
xMBStop_Nozzle_Pos_MAX:= wMBStop_NozzleAxis.1;
xMBStop_Nozzle_Pos_Mid1:= wMBStop_NozzleAxis.12;
xMBStop_Nozzle_Pos_Mid2:= wMBStop_NozzleAxis.2;
xMBStop_Nozzle_HOME:= wMBStop_NozzleAxis.0;


xMBRun_NozzleMoveToOutside	:= wMBRun_NozzleAxis.5;
xMBStop_NozzleMoveToOutside	:= wMBStop_NozzleAxis.5;


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
CASE distep_ManMoveNozzles OF

(* ################### *)
0: // idle: on HMI request set N1 target (max/min/mid1/mid2) speed 500
IF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_Nozzle_Pos_MAX THEN
	CLR_MAN_GO_POS ();
	xMB_Nozzle_Pos_Max:= TRUE;
	machine.MovePos_Nozzle.param.speed:=  500;
	machine.MovePos_Nozzle.param.target:= WORD_TO_REAL (wMB_NozzleMaxPos);
	distep_ManMoveNozzles:= 10;
ELSIF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_Nozzle_Pos_Min THEN
	CLR_MAN_GO_POS ();	
	xMB_Nozzle_Pos_Min:= TRUE;
	machine.MovePos_Nozzle.param.speed:=  500;
	machine.MovePos_Nozzle.param.target:= WORD_TO_REAL (wMB_NozzleMinPos);
	distep_ManMoveNozzles:= 10;
ELSIF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_Nozzle_Pos_Mid1 THEN
	CLR_MAN_GO_POS ();	
	xMB_Nozzle_Pos_Mid1:= TRUE;
	machine.MovePos_Nozzle.param.speed:=  500;
	machine.MovePos_Nozzle.param.target:= WORD_TO_REAL (wMB_NozzleMiddlePos1);
	distep_ManMoveNozzles:= 10;
ELSIF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_Nozzle_Pos_Mid2 THEN
	CLR_MAN_GO_POS ();	
	xMB_Nozzle_Pos_Mid2:= TRUE;
	machine.MovePos_Nozzle.param.speed:=  500;
	machine.MovePos_Nozzle.param.target:= WORD_TO_REAL (wMB_NozzleMiddlePos2);
	distep_ManMoveNozzles:= 10;
ELSIF machine.state.active OR (NOT machine.state.initializationStatus) THEN
	IF xMBRun_Nozzle_Pos_MAX OR xMBRun_Nozzle_Pos_Min OR xMBRun_Nozzle_Pos_Mid1 OR xMBRun_Nozzle_Pos_Mid2 THEN
		distep_ManMoveNozzles:= 1000;	
	END_IF
END_IF

(* ################### *)
10: // tray in and light curtain OK go 20, else set collision/nozzle errors
IF (machine.tray.state.inOK OR machine.io.in.TrayInSens) AND xNozzleBarrierOK THEN
	distep_ManMoveNozzles:= 20;
ELSE	
	IF xNozzleBarrierOK THEN
		xMB_NozzleColision:= TRUE;
	ELSE
		IF (NOT machine.io.in.NozzlePresent[1]) THEN xMBErr_Nozzle01_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[2]) THEN xMBErr_Nozzle02_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[3]) THEN xMBErr_Nozzle03_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[4]) THEN xMBErr_Nozzle04_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[5]) THEN xMBErr_Nozzle05_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[6]) THEN xMBErr_Nozzle06_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[7]) THEN xMBErr_Nozzle07_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[8]) THEN xMBErr_Nozzle08_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[9]) THEN xMBErr_Nozzle09_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[10]) THEN xMBErr_Nozzle10_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[11]) THEN xMBErr_Nozzle11_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[12]) THEN xMBErr_Nozzle12_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[13]) THEN xMBErr_Nozzle13_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[14]) THEN xMBErr_Nozzle14_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[15]) THEN xMBErr_Nozzle15_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[16]) THEN xMBErr_Nozzle16_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[17]) THEN xMBErr_Nozzle17_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[18]) THEN xMBErr_Nozzle18_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[19]) THEN xMBErr_Nozzle19_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[20]) THEN xMBErr_Nozzle20_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[21]) THEN xMBErr_Nozzle21_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[22]) THEN xMBErr_Nozzle22_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[23]) THEN xMBErr_Nozzle23_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[24]) THEN xMBErr_Nozzle24_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[25]) THEN xMBErr_Nozzle25_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[26]) THEN xMBErr_Nozzle26_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[27]) THEN xMBErr_Nozzle27_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[28]) THEN xMBErr_Nozzle28_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[29]) THEN xMBErr_Nozzle29_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[30]) THEN xMBErr_Nozzle30_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[31]) THEN xMBErr_Nozzle31_Extended:= TRUE; END_IF
		IF (NOT machine.io.in.NozzlePresent[32]) THEN xMBErr_Nozzle32_Extended:= TRUE; END_IF
		IF xNozzleBarrierOK THEN
			xMBErr_LightCurtain:= TRUE;	
		END_IF
	END_IF	
	distep_ManMoveNozzles:= 1000;	
END_IF

(* ################### *)
20: // init nozzle axis N1, go 30
machine.MovePos_Nozzle.drive.init ();
distep_ManMoveNozzles:= 30;

(* ################### *)
30: // move N1 to target, wait done; stop on alarm/tray/curtain/HMI stop
machine.MovePos_Nozzle.drive.startMove ();
IF machine.MovePos_Nozzle.state.done THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_ManMoveNozzles:= 50;
ELSIF machine.MovePos_Nozzle.state.error THEN
	machine.MovePos_Nozzle.drive.init ();
	distep_ManMoveNozzles:= 1000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	machine.MovePos_Nozzle.drive.init ();
	distep_ManMoveNozzles:= 1000;
ELSIF (NOT machine.tray.state.inOK) AND (NOT machine.io.in.TrayInSens) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	machine.MovePos_Nozzle.drive.init ();
	xMB_NozzleColision:= TRUE;
	distep_ManMoveNozzles:= 1000;
ELSIF (NOT xNozzleBarrierOK) THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	machine.MovePos_Nozzle.drive.init ();
	IF (NOT machine.io.in.NozzlePresent[1]) THEN xMBErr_Nozzle01_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[2]) THEN xMBErr_Nozzle02_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[3]) THEN xMBErr_Nozzle03_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[4]) THEN xMBErr_Nozzle04_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[5]) THEN xMBErr_Nozzle05_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[6]) THEN xMBErr_Nozzle06_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[7]) THEN xMBErr_Nozzle07_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[8]) THEN xMBErr_Nozzle08_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[9]) THEN xMBErr_Nozzle09_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[10]) THEN xMBErr_Nozzle10_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[11]) THEN xMBErr_Nozzle11_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[12]) THEN xMBErr_Nozzle12_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[13]) THEN xMBErr_Nozzle13_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[14]) THEN xMBErr_Nozzle14_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[15]) THEN xMBErr_Nozzle15_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[16]) THEN xMBErr_Nozzle16_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[17]) THEN xMBErr_Nozzle17_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[18]) THEN xMBErr_Nozzle18_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[19]) THEN xMBErr_Nozzle19_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[20]) THEN xMBErr_Nozzle20_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[21]) THEN xMBErr_Nozzle21_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[22]) THEN xMBErr_Nozzle22_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[23]) THEN xMBErr_Nozzle23_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[24]) THEN xMBErr_Nozzle24_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[25]) THEN xMBErr_Nozzle25_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[26]) THEN xMBErr_Nozzle26_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[27]) THEN xMBErr_Nozzle27_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[28]) THEN xMBErr_Nozzle28_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[29]) THEN xMBErr_Nozzle29_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[30]) THEN xMBErr_Nozzle30_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[31]) THEN xMBErr_Nozzle31_Extended:= TRUE;	END_IF
	IF (NOT machine.io.in.NozzlePresent[32]) THEN xMBErr_Nozzle32_Extended:= TRUE;	END_IF
IF xNozzleBarrierOK THEN
		xMBErr_LightCurtain:= TRUE;	
	END_IF
	distep_ManMoveNozzles:= 1000;
ELSIF xMBStop_Nozzle_Pos_MAX OR xMBStop_Nozzle_Pos_Min OR xMBStop_Nozzle_Pos_Mid1 OR xMBStop_Nozzle_Pos_Mid2 THEN
	machine.MovePos_Nozzle.drive.stopMove ();
	machine.MovePos_Nozzle.drive.init ();
	distep_ManMoveNozzles:= 1000;
END_IF


(* ################### *)
50: // move done, go to end (1000)
distep_ManMoveNozzles:= 1000;

(* ################### *)
1000: // clear manual move requests, return to idle 0
CLR_MAN_GO_POS ();
distep_ManMoveNozzles:= 0;


END_CASE
(* ################################################################################################################################ *)


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
CASE distep_NozzleMng OF

(* ################### *)
0: // idle: on move-to-outside request clear flags, init nozzle mgmt, go 10
IF (NOT machine.state.active) AND (xMBRun_NozzleMoveToOutside OR machine.state.nozzleMoveToOutside) THEN
	CLR_MAN_GO_POS ();
	xMBRun_NozzleMoveToOutside:= FALSE;
	wMBRun_NozzleAxis.5 := FALSE;
	machine.nozzleManagement.drive.init ();
	distep_NozzleMng:= 10;
END_IF

(* ################### *)
10: // command nozzle management move to wait pos, wait running, go 20
machine.nozzleManagement.drive.moveToWait ();
IF machine.nozzleManagement.state.runing THEN
	distep_NozzleMng:= 20;	
END_IF

(* ################### *)
20: // wait nozzle management done or error, go 30
IF machine.nozzleManagement.state.done THEN
	distep_NozzleMng:= 30;		
ELSIF machine.nozzleManagement.state.error THEN
	distep_NozzleMng:= 30;	
END_IF

(* ################### *)
30: // stop nozzle management, go 40
machine.nozzleManagement.drive.stop ();
distep_NozzleMng:= 40;	

(* ################### *)
40: // command centring device to home position, go 50
machine.pseCentrFiller.drive.moveHomePosition();
distep_NozzleMng:= 50;	

(* ###################################### *)
50: // wait centring home (or within 10 mm), go 60; error/alarm go 5000
IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
	machine.pseCentrFiller.drive.moveHomePosition();
END_IF

IF machine.pseCentrFiller.state.done THEN
	distep_NozzleMng:= 60;	
ELSIF ABS (machine.pseCentrFiller.state.actualPos_mm - machine.pseCentrFiller.param.homePos) < CENTR_HOME_DONE_TOL THEN 
	distep_NozzleMng:= 60;	
ELSIF machine.pseCentrFiller.state.err THEN
	machine.pseCentrFiller.drive.stopMove ();
	xMBErr_PozCentr:= TRUE;
	distep_NozzleMng:= 5000;	
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	distep_NozzleMng:= 5000;	
END_IF 

(* ###################################### *)
60: // done: clear request, nozzle mgmt errors and init flags, back to 0
xMBRun_NozzleMoveToOutside:= FALSE;
wMBRun_NozzleAxis.5 := FALSE;
machine.nozzleManagement.drive.clrErr ();
CLR_INIT ();
machine.state.nozzleMoveToOutside:= FALSE;
distep_NozzleMng:= 0;	


(* ###################################### *)
5000: // error: clear request, nozzle mgmt errors and init flags, back to 0
xMBRun_NozzleMoveToOutside:= FALSE;
wMBRun_NozzleAxis.5 := FALSE;
machine.nozzleManagement.drive.clrErr ();
CLR_INIT ();
machine.state.nozzleMoveToOutside:= FALSE;
distep_NozzleMng:= 0;	

END_CASE


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)



