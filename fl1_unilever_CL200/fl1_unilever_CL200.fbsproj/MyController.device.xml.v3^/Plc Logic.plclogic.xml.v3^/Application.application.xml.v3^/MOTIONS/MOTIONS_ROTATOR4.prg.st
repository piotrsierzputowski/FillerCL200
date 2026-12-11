__METADATA__
{
  "v3Meta": {
    "objectGuid": "ab50f103-853b-4086-96d3-5aa2168d2ece",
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
PROGRAM MOTIONS_ROTATOR4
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
rotatorMachine.rotator4Module.param.rotatorON			:= TRUE;
rotatorMachine.rotator4Module.param.maxTorque			:= 5000;
rotatorMachine.rotator4Module.param.wCTRL_I_max			:= 4500;
rotatorMachine.rotator4Module.param.wp_diff				:= 1000;
rotatorMachine.rotator4Module.param.maxMoveTime			:= 10.0;
rotatorMachine.rotator4Module.param.acc					:= wMB_RotatorAcc*360;// 80000.0;
rotatorMachine.rotator4Module.param.dcc					:= wMB_RotatorDcc*360;//80000.0;
rotatorMachine.rotator4Module.param.jerk				:= wMB_RotatorJerk*360;
rotatorMachine.rotator4Module.param.speed				:= wMB_RotatorSpeed;//5000;//wMB_RotatorSpeed/10;// 1000.0;
rotatorMachine.rotator4Module.param.rHomePos			:= 0.0;
rotatorMachine.rotator4Module.param.rTurnPos			:= 1800.0;
rotatorMachine.rotator4Module.param.delayRotate			:= WORD_TO_REAL (wMB_RotatorDelay)/100;
rotatorMachine.rotator4Module.param.vacumSetLevel		:= wMB_VacumLevRotator2;

(* ############################################################################################################################### *)
IF xTestRotator THEN//ETH_MCToRotator1_SDI_In.Start[0] AND NOT xTempRotator THEN
	xStartRotator:=TRUE;
END_IF
xTempRotator:= ETH_MCToRotator1_SDI_In.Start[0];

IF xStartRotator OR xStartRotator4 THEN //ETH_MCToRotator1_SDI_In.Start[0] THEN
	rotatorMachine.rotator4Module.drive.startRotate ();		
	xStartRotator:= FALSE;
	xStartRotator4:= FALSE;
END_IF

(* ############################################################################################################################### *)
rotatorMachine.rotator4Module.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY, 
	actTorque:= iTorqueRotoator4, 
	actCurrent:= iCurrentRotator4, 
	initState:= rotatorMachine.state.initializationStatus, 
	activeState:= rotatorMachine.state.active OR rotatorMachine.state.stoping,
	vacumLevel:= ETH_MCToRotator2_VacumLev,
	releasingMode:= ETH_MCToRotatorReleasingMode,
	param:= rotatorMachine.rotator4Module.param, 
	ifAxisDevice:= Rotator4_Axis, 
	state=> rotatorMachine.rotator4Module.state);

(* ############################################################################################################################### *)
(*
IF machine.rotator4Module.state.done THEN
	ETH_Rotator1ToMC_SDI_Out.Done[0]:=TRUE;
	ETH_Rotator1ToMC_SDI_Out.Done[1]:=TRUE;
	ETH_Rotator1ToMC_SDI_Out.Done[2]:=TRUE;
	
	ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:=machine.rotator4Module.state.productOk;
END_IF

IF NOT ETH_MCToRotator1_SDI_In.Start[0] THEN
	ETH_Rotator1ToMC_SDI_Out.Done[0]:=FALSE;
	ETH_Rotator1ToMC_SDI_Out.Done[1]:=FALSE;
	ETH_Rotator1ToMC_SDI_Out.Done[2]:=FALSE;
	
	ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:=machine.rotator4Module.state.productOk;
END_IF
*)
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
IF rotatorMachine.rotator4Module.state.error THEN
	IF 	rotatorMachine.rotator4Module.state.errAxis 	 	THEN xMBErr_Rotator4AxisError:= TRUE;		END_IF
	IF 	rotatorMachine.rotator4Module.state.errTimeOut 		THEN xMBErr_Rotator4TimeoutError:= TRUE;	END_IF
	IF 	rotatorMachine.rotator4Module.state.errMaxTorque	THEN xMBErr_Rotator4TorqueError:= TRUE;		END_IF
	IF 	rotatorMachine.rotator4Module.state.errVacumSensor	THEN xMBErr_Rotator4VacumSensor:= TRUE;		END_IF
	//xTempRotator:= FALSE;
	rotatorMachine.rotator4Module.drive.clrError ();
END_IF


(* ############################################################################################################################### *)
wAct_Pos_R4:= REAL_TO_WORD (rotatorMachine.rotator4Module.state.actPos);

(* ############################################################################################################################### *)
(* ############################################################################################################################### *)




