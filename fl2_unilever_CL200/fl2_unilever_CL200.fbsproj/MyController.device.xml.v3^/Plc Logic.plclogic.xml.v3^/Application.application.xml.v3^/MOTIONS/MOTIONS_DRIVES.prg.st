__METADATA__
{
  "v3Meta": {
    "objectGuid": "a07f4be5-240a-4836-8548-dbf84824f80f",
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
PROGRAM MOTIONS_DRIVES
(*
	Purpose     : Parameterises and runs the nozzle lift axis, push axis P1 and nozzle management blocks, raising axis alarms.
	Called from : MOTIONS_MAIN
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
deltaY:= ABS(machine.MovePos_Nozzle.state.actPos - WORD_TO_REAL (wMB_NozzleMinPos));


IF ((machine.MovePos_Nozzle.state.actPos <= WORD_TO_REAL (wMB_NozzleMinPos)) OR deltaY < 50) THEN
	machine.centerNozzleSafetyPos:= TRUE;
ELSE
	machine.centerNozzleSafetyPos:= FALSE;		
END_IF


(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
machine.MovePos_Nozzle.param.enable			:= machine.config.axisN1En;
// FIL-10: HMI accelerations clamped to the N1 limits, jerk per direction from the larger of acc/dcc (no HMI parameter)
machine.MovePos_Nozzle.param.accDown		:= LIMIT (N1_ACC_MIN, rACC_Down_Nozzle, N1_ACC_MAX);
machine.MovePos_Nozzle.param.dccDown		:= LIMIT (N1_ACC_MIN, rDCC_Down_Nozzle, N1_ACC_MAX);
machine.MovePos_Nozzle.param.accUp			:= LIMIT (N1_ACC_MIN, rACC_Up_Nozzle, N1_ACC_MAX);
machine.MovePos_Nozzle.param.dccUp			:= LIMIT (N1_ACC_MIN, rDCC_Up_Nozzle, N1_ACC_MAX);
machine.MovePos_Nozzle.param.jerkDown		:= MIN (MAX (machine.MovePos_Nozzle.param.accDown, machine.MovePos_Nozzle.param.dccDown) * N1_JERK_FACTOR, N1_JERK_MAX);
machine.MovePos_Nozzle.param.jerkUp			:= MIN (MAX (machine.MovePos_Nozzle.param.accUp, machine.MovePos_Nozzle.param.dccUp) * N1_JERK_FACTOR, N1_JERK_MAX);
machine.MovePos_Nozzle.param.jerk			:= machine.MovePos_Nozzle.param.jerkDown;
machine.MovePos_Nozzle.param.maxTimeMove	:= 30.0;

machine.MovePos_Nozzle.drive (
	enable:= machine.state.emergencyDelayed, 
	safety:= TRUE, 
	safetyCtrlDown:= FALSE, 
	safetyCtrlUp:= FALSE, 
	autorisation:= (NOT machine.state.nozzleSealingCleanValve),
	param:= machine.MovePos_Nozzle.param, 
	ifAxisDevice:= N1_Axis, 
	state=> machine.MovePos_Nozzle.state);	
	
	
(* ############################################################################################################################### *)
machine.MovePos_P1.param.enable			:= machine.config.axisP1En;
machine.MovePos_P1.param.accDown		:= rACC_P;
machine.MovePos_P1.param.dccDown		:= rDCC_P;
machine.MovePos_P1.param.accUp			:= rACC_P;
machine.MovePos_P1.param.dccUp			:= rDCC_P;
machine.MovePos_P1.param.jerk			:= rACC_P * 5;
machine.MovePos_P1.param.maxTimeMove	:= 60.0;
machine.MovePos_P1.param.maxTorque		:= 300.0;

machine.MovePos_P1.drive (
	enable:= machine.state.emergencyDelayed, 
	actTorque:= iuDRV_P_Torque,
	jogRun:= machine.Jog_P1.runing,
	safety:= TRUE, 
	safetyCtrlDown:= FALSE, 
	safetyCtrlUp:= FALSE, 
	autorisation:= (NOT MOTIONS_P1_GUARD.xMoveDenied),	// FIL-74
	param:= machine.MovePos_P1.param, 
	ifAxisDevice:= P1_Axis, 
	state=> machine.MovePos_P1.state);	

IF machine.MovePos_P1.state.error THEN
	IF machine.MovePos_P1.state.errAxis THEN
		xMBErr_HNozzleDriveAxis:= TRUE;
	END_IF
	IF machine.MovePos_P1.state.errMaxTorque THEN
		xMBErr_HNozzleDriveTorque:= TRUE;
	END_IF	
	IF machine.MovePos_P1.state.errSafetyUp THEN	// permission lost during the move
		xMBErr_HNozzleDriveCollision:= TRUE;
	END_IF
	machine.MovePos_P1.drive.clrError ();
END_IF
	

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
machine.nozzleManagement.param.pushON:= TRUE;
machine.nozzleManagement.param.maxMoveTime:= 30.0;

machine.nozzleManagement.param.nozzle_PosHome			:= 0.0;
machine.nozzleManagement.param.nozzle_PosSafetyPush		:= N1_P1_SAFETY_POS;
machine.nozzleManagement.param.nozzle_PosCleaning		:= 1000;
machine.nozzleManagement.param.nozzle_PosWait			:= WORD_TO_REAL (wMB_NozzleMinPos);
machine.nozzleManagement.param.nozzle_SpeedHome			:= 1000;
machine.nozzleManagement.param.nozzle_SpeedWait			:= 1000;
machine.nozzleManagement.param.nozzle_SpeedCleaning		:= 1000;

machine.nozzleManagement.param.push_PosFilling			:= WORD_TO_REAL (wMB_ServoPush_PosFilling);
machine.nozzleManagement.param.push_PosWait				:= WORD_TO_REAL (wMB_ServoPush_PosWait);
machine.nozzleManagement.param.push_SpeedFilling		:= WORD_TO_REAL (wMB_ServoPush_SpeedFilling);
machine.nozzleManagement.param.push_SpeedWait			:= WORD_TO_REAL (wMB_ServoPush_SpeedWait);


(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.nozzleManagement.drive(
	enable:= machine.safetyStatus.fillerRDY, 
	safety:= TRUE, 
	homeSens:= iuDRV_Y_DigInput.0, 
	initState:= machine.state.initializationStatus, 
	alarm:= machine.state.globalAlarm, 
	param:= machine.nozzleManagement.param, 
	MovePos_Nozzle:= machine.MovePos_Nozzle, 
	MovePos_P1:= machine.MovePos_P1, 
	state=> machine.nozzleManagement.state);



(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)





