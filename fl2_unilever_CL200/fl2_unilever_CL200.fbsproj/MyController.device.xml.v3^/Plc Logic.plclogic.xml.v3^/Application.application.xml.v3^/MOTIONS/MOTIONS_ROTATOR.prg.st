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
PROGRAM MOTIONS_ROTATOR
VAR
	xStartRotator	:BOOL;
	xTempRotator	:BOOL;
	xTestRotator	: BOOL;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)

machine.rotatorModule.param.rotatorON			:= TRUE;
machine.rotatorModule.param.maxTorque			:= 200;
machine.rotatorModule.param.wCTRL_I_max			:= 500;
machine.rotatorModule.param.wp_diff				:= 1000;
machine.rotatorModule.param.maxMoveTime			:= 10.0;
machine.rotatorModule.param.acc					:= 5000.0;
machine.rotatorModule.param.dcc					:= 5000.0;
machine.rotatorModule.param.speed				:= wMB_RotatorSpeed/10;// 1000.0;
machine.rotatorModule.param.rHomePos			:= 0.0;
machine.rotatorModule.param.rTurnPos			:= 1800.0;
machine.rotatorModule.param.distance			:= machine.rotatorModule.param.distance;

(* ############################################################################################################################### *)

IF xTestRotator THEN//ETH_MCToRotator1_SDI_In.Start[0] AND NOT xTempRotator THEN
	xStartRotator:=TRUE;
END_IF
xTempRotator:=ETH_MCToRotator1_SDI_In.Start[0];

IF xStartRotator THEN //ETH_MCToRotator1_SDI_In.Start[0] THEN
	machine.rotatorModule.drive.startRotate ();		
	xStartRotator:= FALSE;
END_IF

(* ############################################################################################################################### *)
machine.rotatorModule.drive(
	enable:= machine.state.emergencyDelayed, 
	actTorque:= iTorqueRotoator, 
	actCurrent:= iCurrentRotator, 
	initState:= machine.state.initializationStatus, 
	param:= machine.rotatorModule.param, 
	ifAxisDevice:= NC_Rotator1_Axis, 
	state=> machine.rotatorModule.state);

(* ############################################################################################################################### *)

IF machine.rotatorModule.state.done THEN
	ETH_Rotator1ToMC_SDI_Out.Done[0]:=TRUE;
	ETH_Rotator1ToMC_SDI_Out.Done[1]:=TRUE;
	ETH_Rotator1ToMC_SDI_Out.Done[2]:=TRUE;
	
	ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:=machine.rotatorModule.state.productOk;
END_IF

IF NOT ETH_MCToRotator1_SDI_In.Start[0] THEN
	ETH_Rotator1ToMC_SDI_Out.Done[0]:=FALSE;
	ETH_Rotator1ToMC_SDI_Out.Done[1]:=FALSE;
	ETH_Rotator1ToMC_SDI_Out.Done[2]:=FALSE;
	
	ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:=machine.rotatorModule.state.productOk;
END_IF

(* ############################################################################################################################### *)

xMBErr_RotatorAxisError:=machine.rotatorModule.state.errAxis;
xMBErr_RotatorTimeoutError:=machine.rotatorModule.state.errTimeOut;
xMBErr_RotatorTorqueError:=machine.rotatorModule.state.errMaxTorque;
