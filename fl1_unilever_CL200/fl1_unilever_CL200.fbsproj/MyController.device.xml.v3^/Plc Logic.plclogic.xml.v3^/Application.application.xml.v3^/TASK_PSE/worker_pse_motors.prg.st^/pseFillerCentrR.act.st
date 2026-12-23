__METADATA__
{
  "v3Meta": {
    "objectGuid": "5e7004aa-1a6f-416b-8977-a297a5f4eef5",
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
machine.pseFillerCentr_R.param.homePos					:= CENTR_HOME_POS;
// Calculated work pos include user offset

machine.pseFillerCentr_R.param.speedManual				:= CENTR_SPEED;
machine.pseFillerCentr_R.param.speedAuto				:= CENTR_SPEED;
machine.pseFillerCentr_R.param.ratioRotations			:= CENTR_RATIO_ROT;
machine.pseFillerCentr_R.param.ratioMillimeters			:= CENTR_RATIO_MM;
machine.pseFillerCentr_R.param.direction				:= FALSE;
// zero setting mode (FIL-54): lower limit lowered by the margin, so the drive can be jogged below the current zero
IF xCentrZeroMode THEN
	machine.pseFillerCentr_R.param.negMoveLimit			:= -rCentrZeroMargin;
ELSE
	machine.pseFillerCentr_R.param.negMoveLimit			:= 0;
END_IF
machine.pseFillerCentr_R.param.posMoveLimit				:= CENTR_POS_MAX; //setup according TO mode (work, homing) AND machine LIMIT;

machine.pseFillerCentr_R.InSingleMot.StatusWord			:= iwPSE_FillerCentrR_status_word;
machine.pseFillerCentr_R.InSingleMot.ActualPosition		:= DWORD_TO_DINT(SHL(WORD_TO_DWORD(iwPSE_FillerCentrR_actual_PosH), 16) OR WORD_TO_DWORD(iwPSE_FillerCentrR_actual_PosL));
machine.pseFillerCentr_R.ethIP.wActualPosL				:= iwPSE_FillerCentrR_actual_PosL;
machine.pseFillerCentr_R.ethIP.wActualPosH				:= iwPSE_FillerCentrR_actual_PosH;																								
machine.pseFillerCentr_R.InSingleMot.ActualSpeed		:= iwPSE_FillerCentrR_actual_speed;
machine.pseFillerCentr_R.InSingleMot.ParamIdent			:= iwPSE_FillerCentrR_PKE;
machine.pseFillerCentr_R.InSingleMot.Index				:= iwPSE_FillerCentrR_IND;
machine.pseFillerCentr_R.InSingleMot.ParamValue			:= WORD_TO_UDINT(iwPSE_FillerCentrR_PWE_L) + WORD_TO_UDINT(iwPSE_FillerCentrR_PWE_H) * UDINT#65536;

machine.pseFillerCentr_R.ethIP.wStatusWord				:=  iwPSE_FillerCentrR_status_word;

qwPSE_FilllerCentrR_control_word						:= machine.pseFillerCentr_R.OutSingleMot.ControlWord;
qwPSE_FilllerCentrR_target_PosL							:= UDINT_TO_WORD(machine.pseFillerCentr_R.OutSingleMot.TargetPosition AND 16#0000FFFF);
qwPSE_FilllerCentrR_target_PosH							:= DINT_TO_WORD(SHR (machine.pseFillerCentr_R.OutSingleMot.TargetPosition, 16));
qwPSE_FilllerCentrR_PKE									:= machine.pseFillerCentr_R.OutSingleMot.ParamIdent;
qwPSE_FilllerCentrR_IND									:= machine.pseFillerCentr_R.OutSingleMot.Index;
qwPSE_FilllerCentrR_PWE_L								:= DINT_TO_WORD(machine.pseFillerCentr_R.OutSingleMot.ParamValue AND 16#0000FFFF);
qwPSE_FilllerCentrR_PWE_H								:= DINT_TO_WORD(SHR (machine.pseFillerCentr_R.OutSingleMot.ParamValue, 16));


machine.pseFillerCentr_R.drive(
	iConnectionID:= 259,	// EtherNet/IP Scanner connection ID (FIL-48)
	tMoveTimeout:= CENTR_MOVE_TIMEOUT,
	enable:= machine.safetyStatus.fillerRDY, 
	alarm:= machine.state.globalAlarm, 
	bZeroSetup:= xCentrZeroMode, 
	jogCw:= ,//xJogCwFillerCenterR, 
	jogCcw:= ,//xJogCcwFillerCenterR, 
	param:= machine.pseFillerCentr_R.param, 
	state=> machine.pseFillerCentr_R.state, 
	i_iDynamicTextNumber:=15,
	i_sDriveName:='98M3',
	homeSetUpDone:= stateAfterHome_FillerCentrR, 
	statusWord:= machine.pseFillerCentr_R.ethIP.wStatusWord, 
	controlWord:=  machine.pseFillerCentr_R.ethIP.wControlWord, 
	actualPosL:= machine.pseFillerCentr_R.ethIP.wActualPosL, 
	actualPosH:= machine.pseFillerCentr_R.ethIP.wActualPosH, 
	targetPosL:= machine.pseFillerCentr_R.ethIP.wTargetPosL, 
	targetPosH:= machine.pseFillerCentr_R.ethIP.wTargetPosH, 
	input:= machine.pseFillerCentr_R.InSingleMot, 
	output:= machine.pseFillerCentr_R.OutSingleMot);


IF xMoveHomePosFillerCentrR THEN
	machine.pseFillerCentr_R.drive.moveHomePosition();
	xMoveHomePosFillerCentrR:=FALSE;	
END_IF

IF xMoveWorkPosFillerCentrR THEN
	machine.pseFillerCentr_R.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrRPosition) /10;
	machine.pseFillerCentr_R.drive.moveWorkPostion();
	xMoveWorkPosFillerCentrR:=FALSE;	
END_IF

IF xHomeSetupFillerCentrR THEN
	machine.pseFillerCentr_R.drive.homeSetup();
	xHomeSetupFillerCentrR:=FALSE;	
END_IF

IF xStopFillerCentrR THEN
	machine.pseFillerCentr_R.drive.stopMove();
	xStopFillerCentrR:=FALSE;	
END_IF



(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
