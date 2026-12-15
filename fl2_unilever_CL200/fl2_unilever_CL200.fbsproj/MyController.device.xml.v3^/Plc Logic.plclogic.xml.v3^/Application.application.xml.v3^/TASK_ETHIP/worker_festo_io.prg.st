__METADATA__
{
  "v3Meta": {
    "objectGuid": "eb93d129-4528-4dcd-b272-32d66123d47b",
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
PROGRAM worker_festo_io
(*
	Purpose     : Calls Festo CPX input/output mapping and counts CPX EtherNet/IP status faults.
	Called from : worker_flowmeter
*)
VAR
	RTRIG_cpx : R_TRIG;
	
	CPX_AP_BeamDiag					: CPXAP_EtherNetIP_Lib.CPXAP_Diag;
	BeamDiag_IPAdr					: TCP_ADDR;
	uiBeamDiag_uiConnectionID		: UINT;
	BeamDiag_En						: BOOL;
	xBeamDiag_En					: BOOL;
	xBeamDiag_Err					: BOOL;
	xBeamDiag_uiActiveMod 			: UINT;
	xBeamDiag_uiActiveErr 			: UINT;
	xBeamDiag_uiLatestDiagModule	: UINT;
	xBeamDiag_udiLatestDiagCode 	: UDINT;
	xBeamDiag_stGlobalDiagnosticData: CPXAP_EtherNetIP_Lib.stGlobalDiagnostic;
	
	IpArray							: ARRAY [1..4] OF BYTE;
	
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
worker_festo_in ();
worker_festo_out ();


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
