__METADATA__
{
  "v3Meta": {
    "objectGuid": "8e356213-2487-48f4-a350-acd8bf85e986",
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
PROGRAM SR_Motion
(*
	Purpose     : Copies rotator current/torque limits and actuals, maps physical or E3D emulated I/O, then calls the main motion program.
	Called from : SR_Main
*)
VAR
	
	iActTrq: INT;
	iActErr: DINT;

	TON_NozzleOpen				: ARRAY[1..8] OF TON;
	TON_NozzleClo
				: ARRAY[1..8] OF TON;	
	ix							: INT;
	

	a: SEC_DIAG_DEVS.SEC_DIAG_ITF.ET_Criticality;
	TON_RstBottleSorter: TON;
	xTestAir: BOOL;
	xTestFeeding: BOOL;
	xTestDrain: BOOL;
	xTestTankDirect: BOOL;
	ETH_PDPToFiller_safetyStatus: BOOL;
	
	
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
stepVelXY1MAN	:= 100;

(* ############################################################################################################## *)
(* ############################################################################################################## *)

iuiDRV_R1_MaxCurrent:= rotatorMachine.rotator1Module.param.wCTRL_I_max;
iuiDRV_R1_FollowingErr:= rotatorMachine.rotator1Module.param.wp_diff;

iuiDRV_R2_MaxCurrent:= rotatorMachine.rotator2Module.param.wCTRL_I_max;
iuiDRV_R2_FollowingErr:= rotatorMachine.rotator2Module.param.wp_diff;

iuiDRV_R3_MaxCurrent:= rotatorMachine.rotator3Module.param.wCTRL_I_max;
iuiDRV_R3_FollowingErr:= rotatorMachine.rotator3Module.param.wp_diff;

iuiDRV_R4_MaxCurrent:= rotatorMachine.rotator4Module.param.wCTRL_I_max;
iuiDRV_R4_FollowingErr:= rotatorMachine.rotator4Module.param.wp_diff;

iTorqueRotoator1 	:= iuDRV_R1_ActTorque;
iCurrentRotator1	:= iuDRV_R1_ActCurrent;

iTorqueRotoator2 	:= iuDRV_R2_ActTorque;
iCurrentRotator2	:= iuDRV_R2_ActCurrent;

iTorqueRotoator3 	:= iuDRV_R3_ActTorque;
iCurrentRotator3	:= iuDRV_R3_ActCurrent;

iTorqueRotoator4 	:= iuDRV_R4_ActTorque;
iCurrentRotator4	:= iuDRV_R4_ActCurrent;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)

IF GVL_E3D.EmulationEnabled THEN
	E3D_InOut ();
ELSE
	InOut ();	
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
MOTIONS_MAIN ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


(* ############################################################################################################## *)
