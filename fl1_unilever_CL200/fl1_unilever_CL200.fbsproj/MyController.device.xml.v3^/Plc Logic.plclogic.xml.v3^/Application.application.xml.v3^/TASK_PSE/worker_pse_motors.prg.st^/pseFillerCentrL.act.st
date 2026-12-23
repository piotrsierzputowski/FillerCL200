__METADATA__
{
  "v3Meta": {
    "objectGuid": "dc4d1667-5612-46d6-9a12-7dd2dddea113",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
// Setup adjMotor parameters
machine.pseFillerCentr_L.param.homePos					:= CENTR_HOME_POS;
// Calculated work pos include user offset

machine.pseFillerCentr_L.param.speedManual				:= CENTR_SPEED;
machine.pseFillerCentr_L.param.speedAuto				:= CENTR_SPEED;
machine.pseFillerCentr_L.param.ratioRotations			:= CENTR_RATIO_ROT;
machine.pseFillerCentr_L.param.ratioMillimeters			:= CENTR_RATIO_MM;
machine.pseFillerCentr_L.param.direction				:= FALSE;
// zero setting mode (FIL-54): lower limit lowered by the margin, so the drive can be jogged below the current zero
IF xCentrZeroMode THEN
	machine.pseFillerCentr_L.param.negMoveLimit			:= -rCentrZeroMargin;
ELSE
	machine.pseFillerCentr_L.param.negMoveLimit			:= 0;
END_IF
machine.pseFillerCentr_L.param.posMoveLimit				:= CENTR_POS_MAX; //setup according TO mode (work, homing) AND machine LIMIT;

machine.pseFillerCentr_L.InSingleMot.StatusWord			:= iwPSE_FillerCentrL_status_word;
machine.pseFillerCentr_L.InSingleMot.ActualPosition		:= DWORD_TO_DINT(SHL(WORD_TO_DWORD(iwPSE_FillerCentrL_actual_PosH), 16) OR WORD_TO_DWORD(iwPSE_FillerCentrL_actual_PosL));
machine.pseFillerCentr_L.ethIP.wActualPosL				:= iwPSE_FillerCentrL_actual_PosL;
machine.pseFillerCentr_L.ethIP.wActualPosH				:= iwPSE_FillerCentrL_actual_PosH;												
machine.pseFillerCentr_L.InSingleMot.ActualSpeed		:= iwPSE_FillerCentrL_actual_speed;
machine.pseFillerCentr_L.InSingleMot.ParamIdent			:= iwPSE_FillerCentrL_PKE;
machine.pseFillerCentr_L.InSingleMot.Index				:= iwPSE_FillerCentrL_IND;
machine.pseFillerCentr_L.InSingleMot.ParamValue			:= WORD_TO_UDINT(iwPSE_FillerCentrL_PWE_L) + WORD_TO_UDINT(iwPSE_FillerCentrL_PWE_H) * UDINT#65536;

machine.pseFillerCentr_L.ethIP.wStatusWord				:=  iwPSE_FillerCentrL_status_word;

qwPSE_FilllerCentrL_control_word						:= machine.pseFillerCentr_L.OutSingleMot.ControlWord;
qwPSE_FilllerCentrL_target_PosL							:= UDINT_TO_WORD(machine.pseFillerCentr_L.OutSingleMot.TargetPosition AND 16#0000FFFF);
qwPSE_FilllerCentrL_target_PosH							:= DINT_TO_WORD(SHR (machine.pseFillerCentr_L.OutSingleMot.TargetPosition, 16));
qwPSE_FilllerCentrL_PKE									:= machine.pseFillerCentr_L.OutSingleMot.ParamIdent;
qwPSE_FilllerCentrL_IND									:= machine.pseFillerCentr_L.OutSingleMot.Index;
qwPSE_FilllerCentrL_PWE_L								:= DINT_TO_WORD(machine.pseFillerCentr_L.OutSingleMot.ParamValue AND 16#0000FFFF);
qwPSE_FilllerCentrL_PWE_H								:= DINT_TO_WORD(SHR (machine.pseFillerCentr_L.OutSingleMot.ParamValue, 16));


machine.pseFillerCentr_L.drive(
	iConnectionID:= 257,	// EtherNet/IP Scanner connection ID (FIL-48)
	tMoveTimeout:= CENTR_MOVE_TIMEOUT,
	enable:= machine.safetyStatus.fillerRDY, 
	alarm:= machine.state.globalAlarm, 
	bZeroSetup:= xCentrZeroMode, 
	jogCw:= ,//xJogCwFillerCenterL, 
	jogCcw:= ,//xJogCcwFillerCenterL, 
	param:= machine.pseFillerCentr_L.param, 
	state=> machine.pseFillerCentr_L.state, 
	i_iDynamicTextNumber:=13,
	i_sDriveName:='98M1',
	homeSetUpDone:= stateAfterHome_FillerCentrL, 
	statusWord:= machine.pseFillerCentr_L.ethIP.wStatusWord, 
	controlWord:=  machine.pseFillerCentr_L.ethIP.wControlWord, 
	actualPosL:= machine.pseFillerCentr_L.ethIP.wActualPosL, 
	actualPosH:= machine.pseFillerCentr_L.ethIP.wActualPosH, 
	targetPosL:= machine.pseFillerCentr_L.ethIP.wTargetPosL, 
	targetPosH:= machine.pseFillerCentr_L.ethIP.wTargetPosH, 
	input:= machine.pseFillerCentr_L.InSingleMot, 
	output:= machine.pseFillerCentr_L.OutSingleMot);


IF xMoveHomePosFillerCentrL THEN
	machine.pseFillerCentr_L.drive.moveHomePosition();
	xMoveHomePosFillerCentrL:=FALSE;	
END_IF

IF xMoveWorkPosFillerCentrL THEN
	machine.pseFillerCentr_L.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrLPosition) /10;
	machine.pseFillerCentr_L.drive.moveWorkPostion();
	xMoveWorkPosFillerCentrL:=FALSE;	
END_IF

IF xHomeSetupFillerCentrL THEN
	machine.pseFillerCentr_L.drive.homeSetup();
	xHomeSetupFillerCentrL:=FALSE;	
END_IF

IF xStopFillerCentrL THEN
	machine.pseFillerCentr_L.drive.stopMove();
	xStopFillerCentrL:=FALSE;	
END_IF



(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
