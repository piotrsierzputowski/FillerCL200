__METADATA__
{
  "v3Meta": {
    "objectGuid": "7ae78509-ae45-43d5-9794-a8accd63574c",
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
machine.pseFillerCentr_M.param.homePos					:= CENTR_HOME_POS;
// Calculated work pos include user offset

machine.pseFillerCentr_M.param.speedManual				:= CENTR_SPEED;
machine.pseFillerCentr_M.param.speedAuto				:= CENTR_SPEED;
machine.pseFillerCentr_M.param.ratioRotations			:= CENTR_RATIO_ROT;
machine.pseFillerCentr_M.param.ratioMillimeters			:= CENTR_RATIO_MM;
machine.pseFillerCentr_M.param.direction				:= FALSE;
// zero setting mode (FIL-54): lower limit lowered by the margin, so the drive can be jogged below the current zero
IF xCentrZeroMode THEN
	machine.pseFillerCentr_M.param.negMoveLimit			:= -rCentrZeroMargin;
ELSE
	machine.pseFillerCentr_M.param.negMoveLimit			:= 0;
END_IF
machine.pseFillerCentr_M.param.posMoveLimit				:= CENTR_POS_MAX; //setup according TO mode (work, homing) AND machine LIMIT;

machine.pseFillerCentr_M.InSingleMot.StatusWord			:= iwPSE_FillerCentrM_status_word;
machine.pseFillerCentr_M.InSingleMot.ActualPosition		:= DWORD_TO_DINT(SHL(WORD_TO_DWORD(iwPSE_FillerCentrM_actual_PosH), 16) OR WORD_TO_DWORD(iwPSE_FillerCentrM_actual_PosL));		
machine.pseFillerCentr_M.ethIP.wActualPosL				:= iwPSE_FillerCentrM_actual_PosL;
machine.pseFillerCentr_M.ethIP.wActualPosH				:= iwPSE_FillerCentrM_actual_PosH;												
machine.pseFillerCentr_M.InSingleMot.ActualSpeed		:= iwPSE_FillerCentrM_actual_speed;
machine.pseFillerCentr_M.InSingleMot.ParamIdent			:= iwPSE_FillerCentrM_PKE;
machine.pseFillerCentr_M.InSingleMot.Index				:= iwPSE_FillerCentrM_IND;
machine.pseFillerCentr_M.InSingleMot.ParamValue			:= WORD_TO_UDINT(iwPSE_FillerCentrM_PWE_L) + WORD_TO_UDINT(iwPSE_FillerCentrM_PWE_H) * UDINT#65536;

machine.pseFillerCentr_M.ethIP.wStatusWord				:=  iwPSE_FillerCentrM_status_word;

qwPSE_FilllerCentrM_control_word						:= machine.pseFillerCentr_M.OutSingleMot.ControlWord;
qwPSE_FilllerCentrM_target_PosL							:= UDINT_TO_WORD(machine.pseFillerCentr_M.OutSingleMot.TargetPosition AND 16#0000FFFF);
qwPSE_FilllerCentrM_target_PosH							:= DINT_TO_WORD(SHR (machine.pseFillerCentr_M.OutSingleMot.TargetPosition, 16));
qwPSE_FilllerCentrM_PKE									:= machine.pseFillerCentr_M.OutSingleMot.ParamIdent;
qwPSE_FilllerCentrM_IND									:= machine.pseFillerCentr_M.OutSingleMot.Index;
qwPSE_FilllerCentrM_PWE_L								:= DINT_TO_WORD(machine.pseFillerCentr_M.OutSingleMot.ParamValue AND 16#0000FFFF);
qwPSE_FilllerCentrM_PWE_H								:= DINT_TO_WORD(SHR (machine.pseFillerCentr_M.OutSingleMot.ParamValue, 16));


machine.pseFillerCentr_M.drive(
	iConnectionID:= 258,	// EtherNet/IP Scanner connection ID (FIL-48)
	tMoveTimeout:= CENTR_MOVE_TIMEOUT,
	enable:= machine.safetyStatus.fillerRDY, 
	alarm:= machine.state.globalAlarm, 
	bZeroSetup:= xCentrZeroMode, 
	jogCw:= ,//xJogCwFillerCenterM, 
	jogCcw:= ,//xJogCcwFillerCenterM, 
	param:= machine.pseFillerCentr_M.param, 
	state=> machine.pseFillerCentr_M.state, 
	i_iDynamicTextNumber:=14,
	i_sDriveName:='98M2', 
	homeSetUpDone:= stateAfterHome_FillerCentrM, 
	statusWord:= machine.pseFillerCentr_M.ethIP.wStatusWord, 
	controlWord:=  machine.pseFillerCentr_M.ethIP.wControlWord, 
	actualPosL:= machine.pseFillerCentr_M.ethIP.wActualPosL, 
	actualPosH:= machine.pseFillerCentr_M.ethIP.wActualPosH, 
	targetPosL:= machine.pseFillerCentr_M.ethIP.wTargetPosL, 
	targetPosH:= machine.pseFillerCentr_M.ethIP.wTargetPosH, 
	input:= machine.pseFillerCentr_M.InSingleMot, 
	output:= machine.pseFillerCentr_M.OutSingleMot);


IF xMoveHomePosFillerCentrM THEN
	machine.pseFillerCentr_M.drive.moveHomePosition();
	xMoveHomePosFillerCentrM:=FALSE;	
END_IF

IF xMoveWorkPosFillerCentrM THEN
	machine.pseFillerCentr_M.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrMPosition) /10;
	machine.pseFillerCentr_M.drive.moveWorkPostion();
	xMoveWorkPosFillerCentrM:=FALSE;	
END_IF

IF xHomeSetupFillerCentrM THEN
	machine.pseFillerCentr_M.drive.homeSetup();
	xHomeSetupFillerCentrM:=FALSE;	
END_IF

IF xStopFillerCentrM THEN
	machine.pseFillerCentr_M.drive.stopMove();
	xStopFillerCentrM:=FALSE;	
END_IF



(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
