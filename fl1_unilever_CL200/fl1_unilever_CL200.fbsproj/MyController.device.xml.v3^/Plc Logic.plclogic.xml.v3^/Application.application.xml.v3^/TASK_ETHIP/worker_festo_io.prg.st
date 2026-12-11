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
VAR
	RTRIG_cpx : R_TRIG;
	temp	: INT;
	(*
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
	*)
	(*
	CPX_AP_1						: CPXAP_EtherNetIP_Lib.CPXAP_Diag;
	FL1_Cpx1Diag_IPAdr				: TCP_ADDR;
	uiCpx1Diag_uiConnectionID		: UINT;
	Cpx1Diag_En						: BOOL;
	xCpx1Diag_En					: BOOL;
	xCpx1Diag_Err					: BOOL;
	xCpx1Diag_uiActiveMod 			: UINT;
	xCpx1Diag_uiActiveErr 			: UINT;
	xCpx1Diag_uiLatestDiagModule	: UINT;
	xCpx1Diag_udiLatestDiagCode 	: UDINT;
	xCpx1Diag_stGlobalDiagnosticData: CPXAP_EtherNetIP_Lib.stGlobalDiagnostic;
	*)
	(*
	CPX_AP_2						: CPXAP_EtherNetIP_Lib.CPXAP_Diag;
	FL1_Cpx2Diag_IPAdr				: TCP_ADDR;
	uiCpx2Diag_uiConnectionID		: UINT;
	Cpx2Diag_En						: BOOL;
	xCpx2Diag_En					: BOOL;
	xCpx2Diag_Err					: BOOL;
	xCpx2Diag_uiActiveMod 			: UINT;
	xCpx2Diag_uiActiveErr 			: UINT;
	xCpx2Diag_uiLatestDiagModule	: UINT;
	xCpx2Diag_udiLatestDiagCode 	: UDINT;
	xCpx2Diag_stGlobalDiagnosticData: CPXAP_EtherNetIP_Lib.stGlobalDiagnostic;
	*)
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
worker_festo_in ();
worker_festo_out ();

RTRIG_cpx(CLK:=CPX_AP_I_EP_status.Status = 4(*FL1_diagnostic.0*)); IF RTRIG_cpx.Q THEN temp(*xMBErr_FestoCPXCommError*):=temp+1; END_IF


(* ############################################################################################################## *)


(* ############################################################################################################## *)
(*
BeamDiag_IPAdr.A:= 172;
BeamDiag_IPAdr.B:= 16;
BeamDiag_IPAdr.C:= 121;
BeamDiag_IPAdr.D:= 93;
BeamDiag_IPAdr.port:= 0;

BeamDiag_En:= machine.safetyStatus.fillerRDY;
uiBeamDiag_uiConnectionID:= 264;


CPX_AP_BeamDiag(
	xEnable:= BeamDiag_En, 
	stTargetIP:= BeamDiag_IPAdr, 
	pDiagData:= ADR (FL_BeamDiag), 
	tUpdateTime:= T#1S, 
	uiConnectionID:= uiBeamDiag_uiConnectionID, 
	xEnabled=> xBeamDiag_En, 
	xError=> xBeamDiag_Err, 
	uiActiveModules=> xBeamDiag_uiActiveMod, 
	uiNumberOfActiveErrors=> xBeamDiag_uiActiveErr, 
	uiLatestDiagModule=> xBeamDiag_uiLatestDiagModule, 
	udiLatestDiagCode=> xBeamDiag_udiLatestDiagCode, 
	stGlobalDiagnosticData=> xBeamDiag_stGlobalDiagnosticData );
*)
(* ############################################################################################################## *)
(*
FL1_Cpx1Diag_IPAdr.A:= 172;
FL1_Cpx1Diag_IPAdr.B:= 16;
FL1_Cpx1Diag_IPAdr.C:= 121;
FL1_Cpx1Diag_IPAdr.D:= 81;
FL1_Cpx1Diag_IPAdr.port:= 0;

Cpx1Diag_En:= machine.safetyStatus.fillerRDY;
uiCpx1Diag_uiConnectionID:= 265;

CPX_AP_1(
	xEnable:= Cpx1Diag_En, 
	stTargetIP:= FL1_Cpx1Diag_IPAdr, 
	pDiagData:= ADR (FL1_CPX1_Diag), 
	tUpdateTime:= T#1S, 
	uiConnectionID:= uiCpx1Diag_uiConnectionID, 
	xEnabled=> xCpx1Diag_En, 
	xError=> xCpx1Diag_Err, 
	uiActiveModules=> xCpx1Diag_uiActiveMod, 
	uiNumberOfActiveErrors=> xCpx1Diag_uiActiveErr, 
	uiLatestDiagModule=> xCpx1Diag_uiLatestDiagModule, 
	udiLatestDiagCode=> xCpx1Diag_udiLatestDiagCode, 
	stGlobalDiagnosticData=> xCpx1Diag_stGlobalDiagnosticData );
*)
(* ############################################################################################################## *)
(*
FL1_Cpx2Diag_IPAdr.A:= 172;
FL1_Cpx2Diag_IPAdr.B:= 16;
FL1_Cpx2Diag_IPAdr.C:= 121;
FL1_Cpx2Diag_IPAdr.D:= 82;
FL1_Cpx2Diag_IPAdr.port:= 0;

Cpx2Diag_En:= machine.safetyStatus.fillerRDY;
uiCpx2Diag_uiConnectionID:= 266;

CPX_AP_2(
	xEnable:= Cpx2Diag_En, 
	stTargetIP:= FL1_Cpx2Diag_IPAdr, 
	pDiagData:= ADR (FL1_CPX2_Diag), 
	tUpdateTime:= T#1S, 
	uiConnectionID:= uiCpx2Diag_uiConnectionID, 
	xEnabled=> xCpx2Diag_En, 
	xError=> xCpx2Diag_Err, 
	uiActiveModules=> xCpx2Diag_uiActiveMod, 
	uiNumberOfActiveErrors=> xCpx2Diag_uiActiveErr, 
	uiLatestDiagModule=> xCpx2Diag_uiLatestDiagModule, 
	udiLatestDiagCode=> xCpx2Diag_udiLatestDiagCode, 
	stGlobalDiagnosticData=> xCpx2Diag_stGlobalDiagnosticData );
*)
(* ############################################################################################################## *)
