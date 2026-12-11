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
VAR
	
	iActTrq: INT;
	iActErr: DINT;

	TON_NozzleOpen				: ARRAY[1..8] OF TON;
	TON_NozzleClose				: ARRAY[1..8] OF TON;	
	ix							: INT;
	
	xTest1: BOOL;
	xTest2: BOOL;
	xTest5: BOOL;
	xCTest1: BOOL;
	xCTest2: BOOL;
	xCTest5: BOOL;
	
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
//IF (NOT xLMC078BootOk) THEN RETURN; END_IF

//BC_TM5NS31.OutputsActiveSet:= TRUE;
IO_BC_Device.IOStatusControl.ConfiguredOutputsActive:= TRUE;
//IO_BC_Device
a:= Ethernet_2_Status.Status;


(* ############################################################################################################## *)
stepVelXY1MAN	:= 100;

(* ############################################################################################################## *)
(* ############################################################################################################## *)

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
InOut ();

MOTIONS_MAIN ();

FillerToCapper ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


IF xTest1 THEN	fillerMachine.nozzles[1].open:= TRUE;		xTest1:= FALSE;	END_IF
IF xTest2 THEN	fillerMachine.nozzles[2].open:= TRUE;		xTest2:= FALSE;	END_IF
IF xTest5 THEN	fillerMachine.nozzles[5].open:= TRUE;		xTest5:= FALSE;	END_IF

IF xCTest1 THEN	fillerMachine.nozzles[1].close:= TRUE;	xCTest1:= FALSE;	END_IF
IF xCTest2 THEN	fillerMachine.nozzles[2].close:= TRUE;	xCTest2:= FALSE;	END_IF
IF xCTest5 THEN	fillerMachine.nozzles[5].close:= TRUE;	xCTest5:= FALSE;	END_IF



(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


(* ############################################################################################################## *)
