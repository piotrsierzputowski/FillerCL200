__METADATA__
{
  "v3Meta": {
    "objectGuid": "a9264905-33e5-4782-bab5-dc1705afc278",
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
PROGRAM worker_nozzle_for_clean
(*
	Purpose     : Controls nozzle sealing clean valve and nozzle cleaning position block, mapping nozzle cleaning alarms.
	Called from : POU_Faster
*)
VAR
	TOF_NozzleSealingCleanValve	: TOF;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.sealingCleanValve.param.initActive		:= FALSE;
machine.sealingCleanValve.param.ctrl			:= FALSE;

machine.sealingCleanValve.param.timStart		:= 0.0;
machine.sealingCleanValve.param.timStop			:= 0.0;
machine.sealingCleanValve.param.speed			:= machine.conveyorSpeed_m_s;
machine.sealingCleanValve.sens.disable			:= FALSE;
machine.sealingCleanValve.sens.in				:= FALSE;

machine.sealingCleanValve (
	sens:= machine.sealingCleanValve.sens, 
	active:= machine.state.manualMode, 
	inEndSensor:= TRUE, 
	outEndSensor:= TRUE, 
	param:= machine.sealingCleanValve.param, 
	state=> );

machine.io.out.NozzleSealingCleanValve		:= machine.sealingCleanValve.state.out;

TOF_NozzleSealingCleanValve(IN:= machine.io.out.NozzleSealingCleanValve, PT:= T#2S, Q=> machine.state.nozzleSealingCleanValve, ET=> );
(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF 	CHECK_POSITION(machine.movePos_Nozzle.state.actPos, machine.nozzlePosCleaning.param.NozzlesPos_Clean, 20, FALSE) THEN
	machine.state.nozzleOnCleaningPos:= TRUE;
ELSE
	machine.state.nozzleOnCleaningPos:= FALSE;
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.nozzlePosCleaning.param.delayCentrDown		:= 0.0;
machine.nozzlePosCleaning.param.delayNozzlesDown	:= 0.0;
machine.nozzlePosCleaning.param.NozzlesDownSpeed	:= 500.0;
machine.nozzlePosCleaning.param.NozzlesUpSpeed		:= 1000.0;
machine.nozzlePosCleaning.param.NozzlesPos_Clean	:= machine.config.nozzlesPos_Clean;
machine.nozzlePosCleaning.param.NozzlesPos_Norm		:= 0.0;
machine.nozzlePosCleaning.param.NozzlesOutSpeed		:= 500.0;
machine.nozzlePosCleaning.param.NozzlesInSpeed		:= 500.0;
machine.nozzlePosCleaning.param.NozzlesP1Pos_Clean	:= wMB_ServoPush_PosWait;
machine.nozzlePosCleaning.param.NozzlesP1Pos_Norm	:= wMB_ServoPush_PosWait;

machine.nozzlePosCleaning.drive(
	enable:= machine.state.emergencyDelayed, 
	extError:= machine.state.globalAlarm, 
	trayInSensor:= machine.io.in.TrayInSens, 
	barrierSensor:= xNozzleBarrierOK, 
	initStatus:= machine.state.initializationStatus, 
	param:= machine.nozzlePosCleaning.param, 
	movePos_Nozzle:= machine.MovePos_Nozzle, 
	movePos_P1 := machine.MovePos_P1,
	tray:= machine.tray, 
	center:= machine.center, 
	sealingCleanValve:= machine.sealingCleanValve, 
	xPositionerValvesOpen:=xPositionerValvesOpenAll, 
	state=> machine.nozzlePosCleaning.state);

IF machine.nozzlePosCleaning.state.error THEN
	IF machine.nozzlePosCleaning.state.err_AxisP1 THEN
		xMBErr_Centr:= TRUE;
	END_IF
	IF machine.nozzlePosCleaning.state.err_AxisNozzle THEN
		xMBErr_NozzleAxis:= TRUE;
	END_IF
	IF machine.nozzlePosCleaning.state.err_Barrier THEN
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
	END_IF
	IF machine.nozzlePosCleaning.state.err_Tray THEN
		xMBErr_DripTray:= TRUE;
	END_IF
	machine.nozzlePosCleaning.drive.clr_error ();	
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.nozzlesequenceOpening.param.iCycleNumber		:= WORD_TO_INT (wMB_BlowingReapeatCycle);
machine.nozzlesequenceOpening.param.iNumberOfNozzles	:= 8;
machine.nozzlesequenceOpening.param.rTimeOnNozzle		:= WORD_TO_REAL(wMB_BlowingTimeOpenNozzle);
machine.nozzlesequenceOpening.param.rTimeOverlap		:= 0.5;
machine.nozzlesequenceOpening.param.overpressureBlow	:= TRUE;

machine.nozzlesequenceOpening.drive(
	enable:= machine.state.emergencyDelayed,
	rActPressure:= rPressureMeasureBuffertank_Bar,
	rSetPointPresssure:= WORD_TO_REAL (wMB_BlowingPointPressureMeasureBuffertank),
	rMinHiztPressure:= rVolumeMeasureBuffertank_Hist_Low,
	rMaxHiztPressure:= rVolumeMeasureBuffertank_Hist_High,
	param:= machine.nozzlesequenceOpening.param, 
	nozzles:= fillerMachine.nozzles,
	vF_V4_TankDrainValve:= machine.vF_V4_TankDrainValve, 
	state=> machine.nozzlesequenceOpening.state);






(* ############################################################################################################## *)
(* ############################################################################################################## *)


