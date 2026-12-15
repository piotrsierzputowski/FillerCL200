__METADATA__
{
  "v3Meta": {
    "objectGuid": "f6bbaea2-e5ac-40cb-b4dd-7335b54c64ef",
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
PROGRAM SR_Main
(*
	Purpose     : Calls Sercos motion handling and machine initialisation.
	Task        : TASK_SR_MainMachine (cyclic)
*)
VAR
	xMachineInitDone			: BOOL;

	diInitSercos3State			: DINT;		// 	Mode Control Prepare State machine index	
	xInitSercos3Error			: BOOL;
	xInitSercos3Done			: BOOL;
	etSercosPhaseSet			: S3M.ET_SercosPhase;
	xInitCAMsDone				: BOOL;

// S3 bus communication variables
	xSercosIII_Comm_OK			: BOOL	:= TRUE;		// 	Motion bus communication all axes OK
	xAxisCommunicationOK		: BOOL	:= TRUE;		// All bus communication OK

	xDeviceInitDone				: BOOL;
	xDeviceCANInitDone			: BOOL;
	xDeviceS3InitDone			: BOOL;
	
	distep_TestSeq				: UINT;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
SR_Motion ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

Init_Machine_active ();
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

