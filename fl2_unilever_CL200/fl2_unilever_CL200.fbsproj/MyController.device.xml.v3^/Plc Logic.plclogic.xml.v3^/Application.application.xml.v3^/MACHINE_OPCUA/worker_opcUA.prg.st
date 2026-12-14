__METADATA__
{
  "v3Meta": {
    "objectGuid": "965dbfb2-f579-401d-ac6b-9e000afd5f68",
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
PROGRAM worker_OpcUA
VAR
	wDoorsLSB: WORD;
	wDoorsHSB: WORD;
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################################### *)
opcUA_machine.PDP_PackMLState	:= ETH_PackMLToFl_PDPpackMLState;
opcUA_machine.MC_PackMLState	:= ETH_PackMLToFl_MCpackMLState;
opcUA_machine.FL1_PackMLState	:= ETH_PackMLToFl_FL1packMLState;
opcUA_machine.FL2_PackMLState	:= ETH_PackMLToFl_FL2packMLState;
opcUA_machine.CAP1_packMLState	:= ETH_PackMLToFl_CAP1packMLState;
opcUA_machine.CAP2_packMLState	:= ETH_PackMLToFl_CAP2packMLState;
opcUA_machine.CDPpackMLState	:= ETH_PackMLToFl_CDPpackMLState;
opcUA_machine.OUTpackMLState	:= ETH_PackMLToFl_OUTpackMLState;

opcUA_safety.safetyStatus:= machine.safetyStatus;

wDoorsLSB:= DWORD_TO_WORD (machine.safetyStatus.doorsStatus);
wDoorsHSB:= DWORD_TO_WORD (SHR(machine.safetyStatus.doorsStatus,16));


(*
opcUA_machine.pdpChangeOver		:= ETH_PackMLToFl2_pdpChangeOver;
opcUA_machine.mcChangeOver		:= ETH_PackMLToFl2_mcChangeOver;
opcUA_machine.flChangeOver		:= ETH_PackMLToFl2_flChangeOver;
opcUA_machine.capChangeOver		:= ETH_PackMLToFl2_capChangeOver;
opcUA_machine.cdpChangeOver		:= ETH_PackMLToFl2_cdpChangeOver;
opcUA_machine.outChangeOver		:= ETH_PackMLToFl2_outChangeOver;

opcUA_machine.completingState	:= ETH_PackMLToFl2_completingState;
opcUA_machine.completeState		:= ETH_PackMLToFl2_completeState;
*)

(*
opcUA_machine.changeOverRequest	:= ETH_PackMLToFl1_pdpChangeOver OR ETH_PackMLToFl1_mcChangeOver OR ETH_PackMLToFl1_flChangeOver OR
									ETH_PackMLToFl1_capChangeOver OR ETH_PackMLToFl1_cdpChangeOver OR ETH_PackMLToFl1_outChangeOver;
opcUA_machine.CIPRequest		:= ETH_PackMLToFl1_flChangeOver;
*)


opcUA_machine.PDP_PackMLMode	:= machine.packML_u2.state.workMode;
opcUA_machine.MC_PackMLMode		:= machine.packML_u2.state.workMode;
opcUA_machine.FL1_PackMLMode	:= machine.packML_u2.state.workMode;
opcUA_machine.FL2_PackMLMode	:= machine.packML_u2.state.workMode;
opcUA_machine.CAP1_packMLMode	:= machine.packML_u2.state.workMode;
opcUA_machine.CAP2_packMLMode	:= machine.packML_u2.state.workMode;
opcUA_machine.CDPpackMLMode		:= machine.packML_u2.state.workMode;
opcUA_machine.OUTpackMLMode		:= machine.packML_u2.state.workMode;


opcUA_test:= opcUA_test  + 1;
(* ######################################################################################################################### *)
