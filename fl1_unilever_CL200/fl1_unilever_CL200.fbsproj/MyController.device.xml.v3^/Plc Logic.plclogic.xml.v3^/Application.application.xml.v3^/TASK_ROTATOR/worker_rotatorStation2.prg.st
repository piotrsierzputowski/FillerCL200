__METADATA__
{
  "v3Meta": {
    "objectGuid": "3c987062-ce7d-4d0d-9f84-15ccd1e0d5c0",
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
PROGRAM worker_rotatorStation2
(*
	Purpose     : Sequences rotator station 2 (rotators 3 and 4) on main controller start signals and returns done/product OK.
	Called from : MOTIONS_ROTATORS, worker_rotator_machine
*)
VAR
	step : INT:=0;
	xRot3Started : BOOL;
	xRot4Started : BOOL;
END_VAR
__IMPLEMENTATION__
CASE step OF
	0:
		IF machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY AND 
			(NOT rotatorMachine.rotator1Module.state.error) AND (NOT rotatorMachine.rotator2Module.state.error) AND 
				rotatorMachine.rotator_packML_u2.state.workState.execute AND
					(ETH_PackMLToFl_MCpackMLState.execute OR ETH_PackMLToFl_MCpackMLState.stopping OR ETH_PackMLToFl_MCpackMLState.completing) THEN
			step:=10;
		END_IF
	10:
		IF ETH_MCToRotator2_SDI_In.Start[0] AND (NOT rotatorMachine.state.globalAlarm) AND
			(NOT rotatorMachine.state.stoping) AND rotatorMachine.state.active AND machine.state.vacumPump34Rdy AND
				(ETH_PackMLToFl_MCpackMLState.execute OR ETH_PackMLToFl_MCpackMLState.stopping OR ETH_PackMLToFl_MCpackMLState.completing)  THEN
			xRot3Started:=ETH_MCToRotator2_Path1;
			xRot4Started:=ETH_MCToRotator2_Path2;
			ETH_Rotator2ToMC_SDI_Out.ProductOk[1]:=EN_ProductOk.NOT_OK;
			ETH_Rotator2ToMC_SDI_Out.ProductOk[2]:=EN_ProductOk.NOT_OK;
			IF xRot3Started THEN
				rotatorMachine.rotator3Module.drive.startRotate ();	
			END_IF
			IF xRot4Started THEN
				rotatorMachine.rotator4Module.drive.startRotate ();	
			END_IF
			step :=20;
		ELSIF (NOT ETH_PackMLToFl_MCpackMLState.execute) AND (NOT ETH_PackMLToFl_MCpackMLState.stopping) AND (NOT ETH_PackMLToFl_MCpackMLState.completing) THEN
			step :=0;
		END_IF
	20:
		IF (NOT xRot3Started OR rotatorMachine.rotator3Module.state.done) AND
			(NOT xRot4Started OR rotatorMachine.rotator4Module.state.done) THEN
				ETH_Rotator2ToMC_SDI_Out.Done[0]:=TRUE;
				ETH_Rotator2ToMC_SDI_Out.Done[1]:=TRUE;
				ETH_Rotator2ToMC_SDI_Out.Done[2]:=TRUE;
				ETH_Rotator2ToMC_SDI_Out.ProductOk[1]:=rotatorMachine.rotator3Module.state.productOk;
				ETH_Rotator2ToMC_SDI_Out.ProductOk[2]:=rotatorMachine.rotator4Module.state.productOk;
				step:=30;
		ELSIF rotatorMachine.state.globalAlarm THEN
				ETH_Rotator1ToMC_SDI_Out.Done[0]:=FALSE;
				ETH_Rotator1ToMC_SDI_Out.Done[1]:=False;
				ETH_Rotator1ToMC_SDI_Out.Done[2]:=FALSE;	
				step:= 0;
		END_IF
	30:
		IF NOT ETH_MCToRotator2_SDI_In.Start[0] AND NOT ETH_MCToRotator2_SDI_In.Start[1] AND NOT ETH_MCToRotator2_SDI_In.Start[2] THEN
				ETH_Rotator2ToMC_SDI_Out.Done[0]:=FALSE;
				ETH_Rotator2ToMC_SDI_Out.Done[1]:=False;
				ETH_Rotator2ToMC_SDI_Out.Done[2]:=FALSE;	
				step:=0;
		END_IF
	
END_CASE
