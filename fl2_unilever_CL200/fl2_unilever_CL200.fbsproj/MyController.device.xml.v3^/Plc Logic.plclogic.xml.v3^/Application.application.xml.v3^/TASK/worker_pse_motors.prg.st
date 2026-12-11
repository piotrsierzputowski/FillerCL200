__METADATA__
{
  "v3Meta": {
    "objectGuid": "4bd00c37-3017-4790-805c-ef7f7d8d5b47",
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
PROGRAM worker_pse_motors
VAR
	

END_VAR
__IMPLEMENTATION__

pseFillerCentrL ();
pseFillerCentrM ();
pseFillerCentrR ();
pseCentrFiller ();






(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(*
// Setup adjMotor parameters
machine.pseCentr_L.param.homePos						:= 0;
// Calculated work pos include user offset
machine.pseCentr_L.param.workPos					:= 100;
machine.pseCentr_L.param.speedManual				:= 500;
machine.pseCentr_L.param.speedAuto					:= 500;
machine.pseCentr_L.param.ratioRotations				:= 1000;
machine.pseCentr_L.param.ratioMillimeters			:= 1964;
machine.pseCentr_L.param.direction					:= FALSE;
machine.pseCentr_L.param.negMoveLimit				:= -1000; //setup according TO mode (work, homing) AND machine LIMIT;
machine.pseCentr_L.param.posMoveLimit				:= 1000; //180; //setup according TO mode (work, homing) AND machine LIMIT;

machine.pseCentr_L.InSingleMot.StatusWord		:= iwPSE_FillerCentrL_status_word;
machine.pseCentr_L.InSingleMot.ActualPosition	:= DWORD_TO_DINT(SHL(WORD_TO_DWORD(iwPSE_FillerCentrL_actual_PosH), 16) OR WORD_TO_DWORD(iwPSE_FillerCentrL_actual_PosL));													
machine.pseCentr_L.InSingleMot.ActualSpeed		:= iwPSE_FillerCentrL_actual_speed;
machine.pseCentr_L.InSingleMot.ParamIdent		:= iwPSE_FillerCentrL_PKE;
machine.pseCentr_L.InSingleMot.Index			:= iwPSE_FillerCentrL_IND;
machine.pseCentr_L.InSingleMot.ParamValue		:= iwPSE_FillerCentrL_PWE_L + (16#FFFF * iwPSE_FillerCentrL_PWE_H);

machine.pseCentr_L.ethIP.wStatusWord			:=  iwPSE_FillerCentrL_status_word;

qwPSE_FilllerCentrL_control_word				:= machine.pseCentr_L.OutSingleMot.ControlWord;
qwPSE_FilllerCentrL_target_PosL					:= UDINT_TO_WORD(machine.pseCentr_L.OutSingleMot.TargetPosition AND 16#0000FFFF);
qwPSE_FilllerCentrL_target_PosH					:= DINT_TO_WORD(SHR (machine.pseCentr_L.OutSingleMot.TargetPosition, 16));
qwPSE_FilllerCentrL_PKE							:= machine.pseCentr_L.OutSingleMot.ParamIdent;
qwPSE_FilllerCentrL_IND							:= machine.pseCentr_L.OutSingleMot.Index;
qwPSE_FilllerCentrL_PWE_L						:= DINT_TO_WORD(machine.pseCentr_L.OutSingleMot.ParamValue AND 16#0000FFFF);
qwPSE_FilllerCentrL_PWE_H						:= DINT_TO_WORD(SHR (machine.pseCentr_L.OutSingleMot.ParamValue, 16));


machine.pseCentr_L.drive(
	enable:= machine.state.emergencyDelayed, 
	alarm:= machine.state.globalAlarm, 
	jogCw:= xJogCwFillerCenterL, 
	jogCcw:= xJogCcwFillerCenterL, 
	param:= machine.pseCentr_L.param, 
	state=> machine.pseCentr_L.state, 
	homeSetUpDone:= stateAfterHome_FillerCentrL, 
	statusWord:= machine.pseCentr_L.ethIP.wStatusWord, 
	controlWord:=  machine.pseCentr_L.ethIP.wControlWord, 
	actualPosL:= machine.pseCentr_L.ethIP.wActualPosL, 
	actualPosH:= machine.pseCentr_L.ethIP.wActualPosH, 
	targetPosL:= machine.pseCentr_L.ethIP.wTargetPosL, 
	targetPosH:= machine.pseCentr_L.ethIP.wTargetPosH, 
	input:= machine.pseCentr_L.InSingleMot, 
	output:= machine.pseCentr_L.OutSingleMot);


IF xMoveHomePosFillerCentrL THEN
	machine.pseCentr_L.drive.moveHomePosition();
	xMoveHomePosFillerCentrL:=FALSE;	
END_IF

IF xMoveWorkPosFillerCentrL THEN
	machine.pseCentr_L.drive.moveWorkPostion();
	xMoveWorkPosFillerCentrL:=FALSE;	
END_IF

IF xHomeSetupFillerCentrL THEN
	machine.pseCentr_L.drive.homeSetup();
	xHomeSetupFillerCentrL:=FALSE;	
END_IF

IF xStopFillerCentrL THEN
	machine.pseCentr_L.drive.stopMove();
	xStopFillerCentrL:=FALSE;	
END_IF

*)

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
