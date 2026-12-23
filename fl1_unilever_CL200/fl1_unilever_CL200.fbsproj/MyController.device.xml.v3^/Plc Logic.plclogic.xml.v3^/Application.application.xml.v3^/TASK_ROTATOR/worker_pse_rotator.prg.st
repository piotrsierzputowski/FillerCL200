__METADATA__
{
  "v3Meta": {
    "objectGuid": "89695d88-b2fb-41f5-ab6a-ac60fa462b46",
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
PROGRAM worker_pse_rotator
(*
	Purpose     : Controls PSE rotator camera adjustment drive: HMI jog and target moves, parameters and EtherNet/IP I/O mapping.
	Called from : worker_station
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
wMB_ActPosRotatorCam_PSE	:= INT_TO_WORD (REAL_TO_INT (rotatorMachine.pseRotatorCamera.state.actualPos_mm * 10.0));	// [0.1 mm]

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
xMBRun_Go_Step_RotatorCam_Up			:= wMBRun_CentrStep.8;
xMBRun_Go_Step_RotatorCam_Down			:= wMBRun_CentrStep.9;

xMBStop_Go_Step_RotatorCam_Up			:= wMBStop_CentrStep.8;
xMBStop_Go_Step_RotatorCam_Down			:= wMBStop_CentrStep.9;
(* ################################################################################################################################ *)
IF xMBRun_Go_Step_RotatorCam_Up			THEN	xJogCwRotatorAdj:= TRUE;	xMBRun_Go_Step_RotatorCam_Up:= FALSE;		wMBRun_CentrStep.8 := FALSE;	END_IF
IF xMBStop_Go_Step_RotatorCam_Up		THEN	xJogCwRotatorAdj:= FALSE;	xMBStop_Go_Step_RotatorCam_Up:= FALSE;		wMBStop_CentrStep.8 := FALSE;	END_IF
IF xMBRun_Go_Step_RotatorCam_Down		THEN	xJogCcwRotatorAdj:= TRUE;	xMBRun_Go_Step_RotatorCam_Down:= FALSE;		wMBRun_CentrStep.9 := FALSE;	END_IF
IF xMBStop_Go_Step_RotatorCam_Down		THEN	xJogCcwRotatorAdj:= FALSE;	xMBStop_Go_Step_RotatorCam_Down:= FALSE;	wMBStop_CentrStep.9 := FALSE;	END_IF

(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_RotatorCam			:= wMBRun_CentrMove.4;
xMBStop_MoveTargetPos_RotatorCam		:= wMBStop_CentrMove.4;

IF  xMBRun_MoveTargetPos_RotatorCam AND (NOT xMBRun_Go_Step_RotatorCam_Up) AND (NOT xMBRun_Go_Step_RotatorCam_Down) THEN
	xMBRun_MoveTargetPos_RotatorCam:= FALSE;
	rotatorMachine.pseRotatorCamera.drive.moveWorkPostion ();
	wMBRun_CentrMove.4 := FALSE;
ELSIF xMBRun_MoveTargetPos_RotatorCam AND (xMBRun_Go_Step_RotatorCam_Up OR xMBRun_Go_Step_RotatorCam_Down) THEN
	xMBRun_MoveTargetPos_RotatorCam:= FALSE;
	wMBRun_CentrMove.4 := FALSE;
END_IF

IF  xMBStop_MoveTargetPos_RotatorCam THEN
	xMBStop_MoveTargetPos_RotatorCam:= FALSE;
	rotatorMachine.pseRotatorCamera.drive.stopMove ();
	wMBStop_CentrMove.4 := FALSE;
END_IF


(* ################################################################################################################################ *)
// Setup adjMotor parameters
rotatorMachine.pseRotatorCamera.param.homePos					:= 0;
// Calculated work pos include user offset
rotatorMachine.pseRotatorCamera.param.workPos					:= WORD_TO_REAL (wMB_RotatorCamPosition) /10;	
rotatorMachine.pseRotatorCamera.param.speedManual				:= 500;
rotatorMachine.pseRotatorCamera.param.speedAuto					:= 500;
rotatorMachine.pseRotatorCamera.param.ratioRotations			:= 1000;
rotatorMachine.pseRotatorCamera.param.ratioMillimeters			:= 4026;
rotatorMachine.pseRotatorCamera.param.direction					:= TRUE;
rotatorMachine.pseRotatorCamera.param.negMoveLimit				:= -1000; //setup according TO mode (work, homing) AND machine LIMIT;
rotatorMachine.pseRotatorCamera.param.posMoveLimit				:= 1000; //setup according TO mode (work, homing) AND machine LIMIT;

rotatorMachine.pseRotatorCamera.InSingleMot.StatusWord			:= iwPSE_RotatorAdj_status_word;
rotatorMachine.pseRotatorCamera.InSingleMot.ActualPosition		:= DWORD_TO_DINT(SHL(WORD_TO_DWORD(iwPSE_RotatorAdj_actual_PosH), 16) OR WORD_TO_DWORD(iwPSE_RotatorAdj_actual_PosL));
rotatorMachine.pseRotatorCamera.ethIP.wActualPosL				:= iwPSE_RotatorAdj_actual_PosL;
rotatorMachine.pseRotatorCamera.ethIP.wActualPosH				:= iwPSE_RotatorAdj_actual_PosH;												
													
rotatorMachine.pseRotatorCamera.InSingleMot.ActualSpeed			:= iwPSE_RotatorAdj_actual_speed;
rotatorMachine.pseRotatorCamera.InSingleMot.ParamIdent			:= iwPSE_RotatorAdj_PKE;
rotatorMachine.pseRotatorCamera.InSingleMot.Index				:= iwPSE_RotatorAdj_IND;
rotatorMachine.pseRotatorCamera.InSingleMot.ParamValue			:= WORD_TO_UDINT(iwPSE_RotatorAdj_PWE_L) + WORD_TO_UDINT(iwPSE_RotatorAdj_PWE_H) * UDINT#65536;

rotatorMachine.pseRotatorCamera.ethIP.wStatusWord				:=  iwPSE_RotatorAdj_status_word;

qwPSE_RotatorAdj_control_word							:= rotatorMachine.pseRotatorCamera.OutSingleMot.ControlWord;
qwPSE_RotatorAdj_target_PosL							:= UDINT_TO_WORD(rotatorMachine.pseRotatorCamera.OutSingleMot.TargetPosition AND 16#0000FFFF);
qwPSE_RotatorAdj_target_PosH							:= DINT_TO_WORD(SHR (rotatorMachine.pseRotatorCamera.OutSingleMot.TargetPosition, 16));
qwPSE_RotatorAdj_PKE									:= rotatorMachine.pseRotatorCamera.OutSingleMot.ParamIdent;
qwPSE_RotatorAdj_IND									:= rotatorMachine.pseRotatorCamera.OutSingleMot.Index;
qwPSE_RotatorAdj_PWE_L									:= DINT_TO_WORD(rotatorMachine.pseRotatorCamera.OutSingleMot.ParamValue AND 16#0000FFFF);
qwPSE_RotatorAdj_PWE_H									:= DINT_TO_WORD(SHR (rotatorMachine.pseRotatorCamera.OutSingleMot.ParamValue, 16));

rotatorMachine.pseRotatorCamera.drive(
	iConnectionID:= 262,	// EtherNet/IP Scanner connection ID (FIL-48)
	enable:= ETH_PDPToFl1_safetyStatus.bottleSorterRDY AND ETH_PDPToFl1_safetyStatus.multicarrierRDY, //machine.state.emergencyDelayed, 
	alarm:= machine.state.globalAlarm, 
	jogCw:= xJogCcwRotatorAdj, 
	jogCcw:= xJogCwRotatorAdj, 
	param:= rotatorMachine.pseRotatorCamera.param, 
	state=> rotatorMachine.pseRotatorCamera.state, 
	homeSetUpDone:= stateAfterHome_RotatorCam, 
	statusWord:= rotatorMachine.pseRotatorCamera.ethIP.wStatusWord, 
	controlWord:=  rotatorMachine.pseRotatorCamera.ethIP.wControlWord, 
	actualPosL:= rotatorMachine.pseRotatorCamera.ethIP.wActualPosL, 
	actualPosH:= rotatorMachine.pseRotatorCamera.ethIP.wActualPosH, 
	targetPosL:= rotatorMachine.pseRotatorCamera.ethIP.wTargetPosL, 
	targetPosH:= rotatorMachine.pseRotatorCamera.ethIP.wTargetPosH, 
	input:= rotatorMachine.pseRotatorCamera.InSingleMot, 
	output:= rotatorMachine.pseRotatorCamera.OutSingleMot);



IF xMoveHomePosRotatorAdj THEN
	rotatorMachine.pseRotatorCamera.drive.moveHomePosition();
	xMoveHomePosRotatorAdj:=FALSE;	
END_IF

IF xMoveWorkPosRotatorAdj THEN
	rotatorMachine.pseRotatorCamera.drive.moveWorkPostion();
	xMoveWorkPosRotatorAdj:=FALSE;	
END_IF

IF xHomeSetupRotatorAdj THEN
	rotatorMachine.pseRotatorCamera.drive.homeSetup();
	xHomeSetupRotatorAdj:=FALSE;	
END_IF

IF xStopRotatorAdj THEN
	rotatorMachine.pseRotatorCamera.drive.stopMove();
	xStopRotatorAdj:=FALSE;	
END_IF



(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
