__METADATA__
{
  "v3Meta": {
    "objectGuid": "06b5139e-b30c-493e-a37c-d51c53bbce7e",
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
PROGRAM worker_rotatorStation1
(*
	Purpose     : Runs rotators 1 and 2 on MC start signal and returns done and product OK status to the multicarrier.
	Called from : MOTIONS_ROTATORS, worker_rotator_machine
*)
VAR
	step : INT:=0;
	xRot1Started : BOOL;
	xRot2Started : BOOL;
	
	xVacumOk	: BOOL;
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
		IF ETH_MCToRotator1_SDI_In.Start[0] AND (NOT rotatorMachine.state.globalAlarm) AND
			(NOT rotatorMachine.state.stoping) AND rotatorMachine.state.active AND machine.state.vacumPump12Rdy AND
				(ETH_PackMLToFl_MCpackMLState.execute OR ETH_PackMLToFl_MCpackMLState.stopping OR ETH_PackMLToFl_MCpackMLState.completing)  THEN
			xRot1Started:=ETH_MCToRotator1_Path1;
			xRot2Started:=ETH_MCToRotator1_Path2;
			
				ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:=EN_ProductOk.NOT_OK;
				ETH_Rotator1ToMC_SDI_Out.ProductOk[2]:=EN_ProductOk.NOT_OK;
			IF xRot1Started THEN
				rotatorMachine.rotator1Module.drive.startRotate ();	
			END_IF
			IF xRot2Started THEN
				rotatorMachine.rotator2Module.drive.startRotate ();	
			END_IF
			step :=20;
		ELSIF (NOT ETH_PackMLToFl_MCpackMLState.execute) AND (NOT ETH_PackMLToFl_MCpackMLState.stopping) AND (NOT ETH_PackMLToFl_MCpackMLState.completing) THEN
			step :=0;
		END_IF
	20:
		IF (NOT xRot1Started OR rotatorMachine.rotator1Module.state.done) AND
			(NOT xRot2Started OR rotatorMachine.rotator2Module.state.done) THEN
				ETH_Rotator1ToMC_SDI_Out.Done[0]:=TRUE;
				ETH_Rotator1ToMC_SDI_Out.Done[1]:=TRUE;
				ETH_Rotator1ToMC_SDI_Out.Done[2]:=TRUE;
				ETH_Rotator1ToMC_SDI_Out.ProductOk[1]:= rotatorMachine.rotator1Module.state.productOk;
				ETH_Rotator1ToMC_SDI_Out.ProductOk[2]:= rotatorMachine.rotator2Module.state.productOk;
				step:=30;
		ELSIF rotatorMachine.state.globalAlarm THEN
				ETH_Rotator1ToMC_SDI_Out.Done[0]:=FALSE;
				ETH_Rotator1ToMC_SDI_Out.Done[1]:=False;
				ETH_Rotator1ToMC_SDI_Out.Done[2]:=FALSE;	
				step:= 0;
		END_IF
	30:
		IF NOT ETH_MCToRotator1_SDI_In.Start[0] AND NOT ETH_MCToRotator1_SDI_In.Start[1] AND NOT ETH_MCToRotator1_SDI_In.Start[2] THEN
				ETH_Rotator1ToMC_SDI_Out.Done[0]:=FALSE;
				ETH_Rotator1ToMC_SDI_Out.Done[1]:=False;
				ETH_Rotator1ToMC_SDI_Out.Done[2]:=FALSE;	
				step:=0;
			
		END_IF
	
END_CASE
