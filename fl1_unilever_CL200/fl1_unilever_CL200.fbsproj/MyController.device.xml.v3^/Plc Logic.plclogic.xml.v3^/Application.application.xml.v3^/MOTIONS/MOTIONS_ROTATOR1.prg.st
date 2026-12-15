__METADATA__
{
  "v3Meta": {
    "objectGuid": "3b978446-1b0f-4d16-be5b-efab96c0fd6d",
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
PROGRAM MOTIONS_ROTATOR1
(*
	Purpose     : Sets rotator 1 motion parameters from HMI, calls its drive FB and latches axis/timeout/torque/vacuum alarms.
	Called from : MOTIONS_MAIN
*)
VAR
	xStartRotator	: BOOL;
	xTempRotator	: BOOL;
	xTestRotator	: BOOL;
	
	distepRot		: DINT:= 0;
	TONRot			: TON;

END_VAR

__IMPLEMENTATION__
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
rotatorMachine.rotator1Module.param.rotatorON		:= TRUE;
rotatorMachine.rotator1Module.param.maxTorque		:= 5000;
rotatorMachine.rotator1Module.param.wCTRL_I_max		:= 4500;
rotatorMachine.rotator1Module.param.wp_diff			:= 1000;
rotatorMachine.rotator1Module.param.maxMoveTime		:= 10.0;
rotatorMachine.rotator1Module.param.acc				:= wMB_RotatorAcc*360;
rotatorMachine.rotator1Module.param.dcc				:= wMB_RotatorDcc*360;
rotatorMachine.rotator1Module.param.jerk			:= wMB_RotatorJerk*360;
rotatorMachine.rotator1Module.param.speed			:= wMB_RotatorSpeed;
rotatorMachine.rotator1Module.param.rHomePos		:= 0.0;
rotatorMachine.rotator1Module.param.rTurnPos		:= 1800.0;
rotatorMachine.rotator1Module.param.delayRotate		:= WORD_TO_REAL (wMB_RotatorDelay)/100;
rotatorMachine.rotator1Module.param.vacumSetLevel	:= wMB_VacumLevRotator1;



(* ############################################################################################################################### *)
IF xTestRotator THEN//ETH_MCToRotator1_SDI_In.Start[0] AND NOT xTempRotator THEN
	xStartRotator:=TRUE;
END_IF
xTempRotator:= ETH_MCToRotator1_SDI_In.Start[0];

IF xStartRotator OR xStartRotator1 THEN 
	rotatorMachine.rotator1Module.drive.startRotate ();		
	xStartRotator:= FALSE;
	xStartRotator1:= FALSE;
END_IF

(* ############################################################################################################################### *)
rotatorMachine.rotator1Module.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY, 
	actTorque:= iTorqueRotoator1, 
	actCurrent:= iCurrentRotator1, 
	initState:= rotatorMachine.state.initializationStatus, 
	activeState:= rotatorMachine.state.active OR rotatorMachine.state.stoping,
	vacumLevel:= ETH_MCToRotator1_VacumLev,
	releasingMode:= ETH_MCToRotatorReleasingMode,
	param:= rotatorMachine.rotator1Module.param, 
	ifAxisDevice:= Rotator1_Axis, 
	state=> rotatorMachine.rotator1Module.state);

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
IF rotatorMachine.rotator1Module.state.error THEN
	IF 	rotatorMachine.rotator1Module.state.errAxis 	 	THEN xMBErr_Rotator1AxisError:= TRUE;		END_IF
	IF 	rotatorMachine.rotator1Module.state.errTimeOut 		THEN xMBErr_Rotator1TimeoutError:= TRUE;	END_IF
	IF 	rotatorMachine.rotator1Module.state.errMaxTorque	THEN xMBErr_Rotator1TorqueError:= TRUE;		END_IF
	IF 	rotatorMachine.rotator1Module.state.errVacumSensor	THEN xMBErr_Rotator1VacumSensor:= TRUE;		END_IF
	rotatorMachine.rotator1Module.drive.clrError ();
END_IF

(* ############################################################################################################################### *)
wAct_Pos_R1:= REAL_TO_WORD (rotatorMachine.rotator1Module.state.actPos);

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)




