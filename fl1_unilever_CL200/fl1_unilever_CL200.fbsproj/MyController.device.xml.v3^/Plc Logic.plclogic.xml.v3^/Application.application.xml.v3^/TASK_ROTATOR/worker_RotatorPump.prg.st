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


(*
TON_CheckOverflow12StopPump (IN:= (ETH_PackMLToFl1_OUTpackMLState.suspended OR ETH_PackMLToFl1_OUTpackMLState.held), PT:= T#60S, Q=> , ET=> );
IF TON_CheckOverflow12StopPump.Q THEN
	machine.state.overflowStopPumps12:= TRUE;	
END_IF
IF (NOT ETH_PackMLToFl1_OUTpackMLState.suspended) AND (NOT ETH_PackMLToFl1_OUTpackMLState.held) THEN
	machine.state.overflowStopPumps12:= FALSE;
END_IF

(* ############################################################################################################## *)
TON_CheckOverflow34StopPump (IN:= (ETH_PackMLToFl1_OUTpackMLState.suspended OR ETH_PackMLToFl1_OUTpackMLState.held), PT:= T#60S, Q=> , ET=> );
IF TON_CheckOverflow34StopPump.Q THEN
	machine.state.overflowStopPumps34:= TRUE;	
END_IF
IF (NOT ETH_PackMLToFl1_OUTpackMLState.suspended) AND (NOT ETH_PackMLToFl1_OUTpackMLState.held) THEN
	machine.state.overflowStopPumps34:= FALSE;
END_IF
*)

(* ############################################################################################################## *)
//praca gdy filler pracuje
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
//rotatorVacumPump ();
rotatorMachine.rotator12VacumPump.ster.enable			:= machine.state.emergencyDelayed;
//rotatorMachine.rotator12VacumPump.ster.dir				:= FALSE;
rotatorMachine.rotator12VacumPump.ster.can_check		:= TRUE;

//rotatorMachine.rotatorVacumPump.param.speed			:= ETH_OutfeedToFiller_rejectConvSpeed * 10;
rotatorMachine.rotator12VacumPump.param.speed			:= WORD_TO_REAL (wMB_RotatorPump12Speed)/10;

rotatorMachine.rotator12VacumPump.param.acc				:= 3.0;
rotatorMachine.rotator12VacumPump.param.dcc				:= 3.0;
rotatorMachine.rotator12VacumPump.param.ratio_Hz 		:= 0.6;//0.856021;
rotatorMachine.rotator12VacumPump.param.currentITH		:= 3.6;
rotatorMachine.rotator12VacumPump.param.config			:= machine.config.xATVrotatorVacumPump;
rotatorMachine.rotator12VacumPump.param.moveEnable		:= TRUE;


rotatorMachine.rotator12VacumPump.drive(
	i_sDriveName := '090A1 R12 VACUM PUMP',
	i_stParam := rotatorMachine.rotator12VacumPump.param, 
	i_stSter := rotatorMachine.rotator12VacumPump.ster,
	i_uiNodeID:= R12VacumPump_090A1.uiNodeId,
	i_uiNetworkID:= R12VacumPump_090A1.uiNetworkNo,
	i_uiCurrentRawValue := iuiR12_VacumPump_Motor_Current,
	i_iActualSpeed := iiR12_VacumPump_Output_Velocity, 
	i_ifAxis:= R12VacumPump_090A1, 
	i_iDynamicTextNumber := 10,
	//i_xAlarmNumber := ADR(xMBErr_Rotator12VacuumPumpFault),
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
//rotatorVacumPump ();
rotatorMachine.rotator34VacumPump.ster.enable			:= machine.state.emergencyDelayed;
//rotatorMachine.rotator34VacumPump.ster.dir				:= FALSE;
rotatorMachine.rotator34VacumPump.ster.can_check		:= TRUE;

rotatorMachine.rotator34VacumPump.param.speed			:= WORD_TO_REAL (wMB_RotatorPump34Speed)/10;

rotatorMachine.rotator34VacumPump.param.acc				:= 3.0;
rotatorMachine.rotator34VacumPump.param.dcc				:= 3.0;
rotatorMachine.rotator34VacumPump.param.ratio_Hz 		:= 0.6;//0.856021;
rotatorMachine.rotator34VacumPump.param.currentITH		:= 3.6;
rotatorMachine.rotator34VacumPump.param.config			:= machine.config.xATVrotatorVacumPump;
rotatorMachine.rotator34VacumPump.param.moveEnable		:= TRUE;

rotatorMachine.rotator34VacumPump.drive(
	i_sDriveName := '092A1 R34 VACUM PUMP',
	i_stParam := rotatorMachine.rotator34VacumPump.param, 
	i_stSter := rotatorMachine.rotator34VacumPump.ster,
	i_uiNodeID:= R34VacumPump_092A1.uiNodeId,
	i_uiNetworkID:= R34VacumPump_092A1.uiNetworkNo, 
	i_uiCurrentRawValue := iuiR34_VacumPump_Motor_Current,
	i_iActualSpeed := iiR34_VacumPump_Output_Velocity,
	i_ifAxis:= R34VacumPump_092A1, 
	i_iDynamicTextNumber := 32,
	//i_xAlarmNumber := ADR(xMBErr_Rotator34VacuumPumpFault),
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
(*
IF xTestRotators OR xTestR34 THEN
	rotatorMachine.rotator34VacumPump.drive.startFWD ();	
ELSE
	rotatorMachine.rotator34VacumPump.drive.stop ();
END_IF


IF  xTestRotators OR xTestR12 THEN
	rotatorMachine.rotator12VacumPump.drive.startFWD ();	
ELSE
	rotatorMachine.rotator12VacumPump.drive.stop ();
END_IF
*)
First_RUN ();
(* ############################################################################################################## *)
(* ############################################################################################################## *)
