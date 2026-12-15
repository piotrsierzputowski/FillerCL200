__METADATA__
{
  "v3Meta": {
    "objectGuid": "aad13feb-078c-4108-9bdd-a06e36bc4bc4",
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
PROGRAM MOTIONS_ROTATORS
(*
	Purpose     : Runs rotator station workers, homes all four rotators on PackML resetting and provides a rotator test sequence.
	Called from : MOTIONS_MAIN
*)
VAR
	distepRot: DINT:= 0;
	TONRot: TON;
	xStartTest : BOOL;

END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)
worker_rotatorStation1 ();
worker_rotatorStation2 ();

IF machine.MCpackMLState.resetting THEN
	rotatorMachine.rotator1Module.drive.moveHome ();
	rotatorMachine.rotator2Module.drive.moveHome ();
	rotatorMachine.rotator3Module.drive.moveHome ();
	rotatorMachine.rotator4Module.drive.moveHome ();
END_IF


(* ############################################################################################################################### *)
CASE distepRot OF
	
0:
IF xStartTest THEN
	xStartRotator1:= TRUE;
	xStartRotator2:= TRUE;
	xStartRotator3:= TRUE;
	xStartRotator4:= TRUE;
	xStartTest:= FALSE;
	distepRot:= 10;
	
END_IF

10:
TONRot(IN:= FALSE, PT:= , Q=> , ET=> );
IF rotatorMachine.rotator1Module.state.done AND rotatorMachine.rotator2Module.state.done AND
	rotatorMachine.rotator3Module.state.done AND rotatorMachine.rotator4Module.state.done THEN
	distepRot:= 20;	
ELSIF rotatorMachine.rotator1Module.state.error THEN
	distepRot:= 30;
ELSIF rotatorMachine.rotator2Module.state.error THEN
	distepRot:= 30;
ELSIF rotatorMachine.rotator3Module.state.error THEN
	distepRot:= 30;
ELSIF rotatorMachine.rotator4Module.state.error THEN
	distepRot:= 30;
END_IF

20:
xStartRotator1:= FALSE;
xStartRotator2:= FALSE;
xStartRotator3:= FALSE;
xStartRotator4:= FALSE;

TONRot(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TONRot.Q THEN
	distepRot:= 30;		
END_IF

30:
xStartRotator1:= FALSE;
xStartRotator2:= FALSE;
xStartRotator3:= FALSE;
xStartRotator4:= FALSE;
distepRot:= 0;	

END_CASE
(* ############################################################################################################################### *)
(* ############################################################################################################################### *)
