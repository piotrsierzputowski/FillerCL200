__METADATA__
{
  "v3Meta": {
    "objectGuid": "5e12be2d-2840-439c-8e6a-5ddb29f0e975",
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
PROGRAM MOTIONS_ROTATOR2
VAR
	xStartRotator	:BOOL;
	xTempRotator	:BOOL;
	xTestRotator	: BOOL;

	distepRot: DINT:= 0;
	TONRot: TON;
END_VAR

__IMPLEMENTATION__
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
rotatorMachine.rotator2Module.param.rotatorON			:= TRUE;
rotatorMachine.rotator2Module.param.maxTorque			:= 5000;
rotatorMachine.rotator2Module.param.wCTRL_I_max			:= 4500;
rotatorMachine.rotator2Module.param.wp_diff				:= 1000;
rotatorMachine.rotator2Module.param.maxMoveTime			:= 10.0;
rotatorMachine.rotator2Module.param.acc					:= wMB_RotatorAcc*360;// 80000.0;
rotatorMachine.rotator2Module.param.dcc					:= wMB_RotatorDcc*360;//80000.0;
rotatorMachine.rotator2Module.param.jerk				:= wMB_RotatorJerk*360;
rotatorMachine.rotator2Module.param.speed				:= wMB_RotatorSpeed;//5000;//wMB_RotatorSpeed/10;// 1000.0;
rotatorMachine.rotator2Module.param.rHomePos			:= 0.0;
rotatorMachine.rotator2Module.param.rTurnPos			:= 1800.0;
rotatorMachine.rotator2Module.param.delayRotate			:= WORD_TO_REAL (wMB_RotatorDelay)/100;
rotatorMachine.rotator2Module.param.vacumSetLevel	:= wMB_VacumLevRotator1;

(* ############################################################################################################################### *)
IF xTestRotator THEN//ETH_MCToRotator1_SDI_In.Start[0] AND NOT xTempRotator THEN
	xStartRotator:=TRUE;
END_IF
xTempRotator:=ETH_MCToRotator1_SDI_In.Start[0];

IF xStartRotator OR xStartRotator2 THEN //ETH_MCToRotator1_SDI_In.Start[0] THEN
	rotatorMachine.rotator2Module.drive.startRotate ();		
	xStartRotator:= FALSE;
	xStartRotator2:= FALSE;
END_IF

(* ############################################################################################################################### *)
rotatorMachine.rotator2Module.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY, 
	actTorque:= iTorqueRotoator2, 
	actCurrent:= iCurrentRotator2, 
	initState:= rotatorMachine.state.initializationStatus,
	activeState:= rotatorMachine.state.active OR rotatorMachine.state.stoping,
	vacumLevel:= ETH_MCToRotator1_VacumLev,
	releasingMode:= ETH_MCToRotatorReleasingMode,
	param:= rotatorMachine.rotator2Module.param, 
	ifAxisDevice:= Rotator2_Axis, 
	state=> rotatorMachine.rotator2Module.state);

(* ############################################################################################################################### *)
(*
IF machine.rotator2Module.state.done THEN
	ETH_Rotator1ToMC_SDI_Out.Done[0]:=TRUE;
	ETH_Rotator1ToMC_SDI_Out.Done[1]:=TRUE;
	ETH_Rotator1ToMC_SDI_Out.Done[2]:=TRUE;
	
	ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:=machine.rotator2Module.state.productOk;
END_IF

IF NOT ETH_MCToRotator1_SDI_In.Start[0] THEN
	ETH_Rotator1ToMC_SDI_Out.Done[0]:=FALSE;
	ETH_Rotator1ToMC_SDI_Out.Done[1]:=FALSE;
	ETH_Rotator1ToMC_SDI_Out.Done[2]:=FALSE;
	
	ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:=machine.rotator2Module.state.productOk;
END_IF
*)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
IF rotatorMachine.rotator2Module.state.error THEN
	IF 	rotatorMachine.rotator2Module.state.errAxis 	 	THEN xMBErr_Rotator2AxisError:= TRUE;		END_IF
	IF 	rotatorMachine.rotator2Module.state.errTimeOut 		THEN xMBErr_Rotator2TimeoutError:= TRUE;	END_IF
	IF 	rotatorMachine.rotator2Module.state.errMaxTorque	THEN xMBErr_Rotator2TorqueError:= TRUE;		END_IF
	IF 	rotatorMachine.rotator2Module.state.errVacumSensor	THEN xMBErr_Rotator2VacumSensor:= TRUE;		END_IF

	//xTempRotator:= FALSE;
	rotatorMachine.rotator2Module.drive.clrError ();
END_IF

(* ############################################################################################################################### *)
wAct_Pos_R2:= REAL_TO_WORD (rotatorMachine.rotator2Module.state.actPos);

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)




