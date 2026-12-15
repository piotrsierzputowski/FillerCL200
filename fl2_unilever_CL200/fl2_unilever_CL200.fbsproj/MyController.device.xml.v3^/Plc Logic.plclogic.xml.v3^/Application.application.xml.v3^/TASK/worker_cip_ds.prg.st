__METADATA__
{
  "v3Meta": {
    "objectGuid": "1bf6e9b6-6c38-4d4d-b186-bc7684c4ab99",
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
PROGRAM worker_cip_ds
(*
	Purpose     : Controls the external product/CIP pump output from tank feeding demand, CIP cleaning and oil flush states.
	Called from : POU_Main
*)
VAR
	xCIPCleaningState: BOOL;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
xCIPCleaningState:= xMB_EmptyingTankAutoClean OR xMB_PressureTankAutoClean OR xMB_ConnectionTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoCleaning;

(* ############################################################################################################## *)
machine.io.out.ExternalPump			:= (machine.tankVolume.state.outProductFeeding AND machine.vA_MainInletValve.state.outOK) OR 
		 (xCIPCleaningState AND CIP_Outputs.CIP_supply) OR
			(CIP_Outputs.CIP_ready AND (machine.vA_MainInletValve.state.outOK OR machine.vD_inletDrainValve.state.outOK OR (machine.vT_CIPValve.state.outOK AND (machine.vH_sprayBollsValve.state.outOK OR machine.vI_sprayBollsValve.state.outOK)))) OR
			(CIP_Outputs.CIP_Ready_for_OilFlush AND (machine.vT_CIPValve.state.outOK AND (machine.vH_sprayBollsValve.state.outOK OR machine.vI_sprayBollsValve.state.outOK)));


(* ############################################################################################################## *)
(* ############################################################################################################## *)
