__METADATA__
{
  "v3Meta": {
    "objectGuid": "83823a5d-3f19-43ed-8a70-fd5ca4181d21",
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
PROGRAM worker_RotatorPump
(*
	Purpose     : Controls rotator 1/2 and 3/4 vacuum pump ATV drives: start/stop with machine state, speed parameters, fault alarms and ready flags.
	Called from : worker_station
*)
VAR
	RotatorModuleRunning 	:BOOL;
	xTestReject: BOOL; 
	
	TON_CheckVacumPump12 : TON;
	TON_CheckVacumPump34 : TON;
	
	TON_CheckOverflow12StopPump : TON;
	TON_CheckOverflow34StopPump : TON;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.param.rotator1On:= ETH_MCToRotator1_On;
machine.param.rotator2On:= ETH_MCToRotator2_On;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.state.overflowStopPumps12:= FALSE;
machine.state.overflowStopPumps34:= FALSE;


(* ############################################################################################################## *)
//runs when the filler runs
IF (((machine.state.active OR machine.MCpackMLState.execute OR machine.MCpackMLState.starting OR machine.MCpackMLState.completing OR
		rotatorMachine.rotator_packML_u2.state.workState.execute OR rotatorMachine.rotator_packML_u2.state.workState.starting) AND machine.param.rotator1On) OR 
		xTestReject) AND (NOT machine.state.overflowStopPumps12) THEN //machine.rotatorModule.state.runing THEN
	rotatorMachine.rotator12VacumPump.drive.startFWD ();
ELSE
	rotatorMachine.rotator12VacumPump.drive.stop ();
END_IF

IF (((machine.state.active OR machine.MCpackMLState.execute OR machine.MCpackMLState.starting OR machine.MCpackMLState.completing OR
		rotatorMachine.rotator_packML_u2.state.workState.execute OR rotatorMachine.rotator_packML_u2.state.workState.starting) AND machine.param.rotator2On) OR 
		xTestReject) AND (NOT machine.state.overflowStopPumps34) THEN //machine.rotatorModule.state.runing THEN
	rotatorMachine.rotator34VacumPump.drive.startFWD ();
ELSE
	rotatorMachine.rotator34VacumPump.drive.stop ();
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
rotatorMachine.rotator12VacumPump.driveCtrl.enable			:= machine.state.emergencyDelayed;
rotatorMachine.rotator12VacumPump.driveCtrl.can_check		:= TRUE;

rotatorMachine.rotator12VacumPump.param.speed			:= WORD_TO_REAL (wMB_RotatorPump12Speed)/10;

rotatorMachine.rotator12VacumPump.param.acc				:= 3.0;
rotatorMachine.rotator12VacumPump.param.dcc				:= 3.0;
rotatorMachine.rotator12VacumPump.param.ratio_Hz 		:= 0.6;
rotatorMachine.rotator12VacumPump.param.currentITH		:= 3.6;
rotatorMachine.rotator12VacumPump.param.config			:= machine.config.xATVrotatorVacumPump;
rotatorMachine.rotator12VacumPump.param.moveEnable		:= TRUE;


rotatorMachine.rotator12VacumPump.drive(
	i_sDriveName := '090A1 R12 VACUM PUMP',
	i_stParam := rotatorMachine.rotator12VacumPump.param, 
	i_stCtrl := rotatorMachine.rotator12VacumPump.driveCtrl,
	i_uiNodeID:= R12VacumPump_090A1.uiNodeId,
	i_uiNetworkID:= R12VacumPump_090A1.uiNetworkNo,
	i_uiCurrentRawValue := iuiR12_VacumPump_Motor_Current,
	i_iActualSpeed := iiR12_VacumPump_Output_Velocity, 
	i_ifAxis:= R12VacumPump_090A1, 
	i_iDynamicTextNumber := 10,
	q_stState=> rotatorMachine.rotator12VacumPump.state);
	

IF rotatorMachine.rotator12VacumPump.state.error THEN
	IF (rotatorMachine.rotator_packML_u2.state.workState.execute OR rotatorMachine.rotator_packML_u2.state.workState.starting OR 
			rotatorMachine.rotator_packML_u2.state.workState.stopping) AND machine.safetyStatus.multicarrierRDY THEN
		IF rotatorMachine.rotator12VacumPump.state.errAxis THEN			xMBErr_Rotator12VacuumPumpFault:= TRUE;		END_IF
		IF rotatorMachine.rotator12VacumPump.state.errTorque THEN		xMBErr_Rotator12VacuumPumpFault:= TRUE;		END_IF
		xMBErr_Rotator12VacuumPumpFault:= TRUE;
		rotatorMachine.rotator12VacumPump.drive.init();
		rotatorMachine.rotator34VacumPump.drive.init();
	END_IF
	rotatorMachine.rotator12VacumPump.drive.clrErr ();
END_IF

IF machine.param.rotator1On THEN
	TON_CheckVacumPump12(IN:=rotatorMachine.rotator12VacumPump.state.runing, PT:= T#5S, Q=> machine.state.vacumPump12Rdy, ET=> );
ELSE
	machine.state.vacumPump12Rdy:= TRUE;
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
rotatorMachine.rotator34VacumPump.driveCtrl.enable			:= machine.state.emergencyDelayed;
rotatorMachine.rotator34VacumPump.driveCtrl.can_check		:= TRUE;

rotatorMachine.rotator34VacumPump.param.speed			:= WORD_TO_REAL (wMB_RotatorPump34Speed)/10;

rotatorMachine.rotator34VacumPump.param.acc				:= 3.0;
rotatorMachine.rotator34VacumPump.param.dcc				:= 3.0;
rotatorMachine.rotator34VacumPump.param.ratio_Hz 		:= 0.6;
rotatorMachine.rotator34VacumPump.param.currentITH		:= 3.6;
rotatorMachine.rotator34VacumPump.param.config			:= machine.config.xATVrotatorVacumPump;
rotatorMachine.rotator34VacumPump.param.moveEnable		:= TRUE;

rotatorMachine.rotator34VacumPump.drive(
	i_sDriveName := '092A1 R34 VACUM PUMP',
	i_stParam := rotatorMachine.rotator34VacumPump.param, 
	i_stCtrl := rotatorMachine.rotator34VacumPump.driveCtrl,
	i_uiNodeID:= R34VacumPump_092A1.uiNodeId,
	i_uiNetworkID:= R34VacumPump_092A1.uiNetworkNo, 
	i_uiCurrentRawValue := iuiR34_VacumPump_Motor_Current,
	i_iActualSpeed := iiR34_VacumPump_Output_Velocity,
	i_ifAxis:= R34VacumPump_092A1, 
	i_iDynamicTextNumber := 32,
	q_stState=> rotatorMachine.rotator34VacumPump.state);

IF rotatorMachine.rotator34VacumPump.state.error THEN
	IF (rotatorMachine.rotator_packML_u2.state.workState.execute OR rotatorMachine.rotator_packML_u2.state.workState.starting OR 
			rotatorMachine.rotator_packML_u2.state.workState.stopping) AND machine.safetyStatus.multicarrierRDY THEN
		IF rotatorMachine.rotator34VacumPump.state.errAxis THEN			xMBErr_Rotator34VacuumPumpFault:= TRUE;		END_IF
		IF rotatorMachine.rotator34VacumPump.state.errTorque THEN		xMBErr_Rotator34VacuumPumpFault:= TRUE;		END_IF
		xMBErr_Rotator34VacuumPumpFault:= TRUE;
		rotatorMachine.rotator12VacumPump.drive.init();
		rotatorMachine.rotator34VacumPump.drive.init();
	END_IF	
	rotatorMachine.rotator34VacumPump.drive.clrErr ();
END_IF

IF machine.param.rotator2On THEN
	TON_CheckVacumPump34(IN:=rotatorMachine.rotator34VacumPump.state.runing, PT:= T#5S, Q=> machine.state.vacumPump34Rdy, ET=> );
ELSE
	machine.state.vacumPump34Rdy:= TRUE;
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
//test vacum pumps
First_RUN ();
(* ############################################################################################################## *)
(* ############################################################################################################## *)
