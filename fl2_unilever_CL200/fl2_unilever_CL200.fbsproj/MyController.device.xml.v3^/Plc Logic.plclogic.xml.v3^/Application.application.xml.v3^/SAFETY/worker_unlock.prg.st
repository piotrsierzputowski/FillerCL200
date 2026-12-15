__METADATA__
{
  "v3Meta": {
    "objectGuid": "01a417bc-51ff-4ae6-ac45-3870bec18231",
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
PROGRAM worker_unlock
(*
	Purpose     : Copies line PackML states and controls the filler door lock based on e-stop, reset and PackML states.
	Called from : worker_machine
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ################################################################################## *)
(* ################################################################################## *)
machine.PDPpackMLState	:= ETH_PackMLToFl_PDPpackMLState;
machine.MCpackMLState	:= ETH_PackMLToFl_MCpackMLState;
machine.FL1packMLState	:= ETH_PackMLToFl_FL1packMLState;
machine.CAP1packMLState	:= ETH_PackMLToFl_CAP1packMLState;
machine.CAP2packMLState	:= ETH_PackMLToFl_CAP2packMLState;
machine.CDPpackMLState	:= ETH_PackMLToFl_CDPpackMLState;
machine.OUTpackMLState	:= ETH_PackMLToFl_OUTpackMLState;


(* ################################################################################## *)
(* ################################################################################## *)
IF (NOT machine.safetyStatus.estopComplete) THEN
	machine.io.out.DoorLock:= TRUE;
END_IF
IF machine.safetyStatus.globalReset THEN
	machine.io.out.DoorLock:= FALSE;
END_IF

IF (machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted) AND 
	(machine.MCpackMLState.stopped OR machine.MCpackMLState.aborted) THEN
	machine.io.out.DoorLock:= TRUE;
END_IF

IF (machine.packML_u2.state.workState.idle OR machine.packML_u2.state.workState.starting OR machine.packML_u2.state.workState.execute) OR
	(machine.MCpackMLState.idle OR machine.MCpackMLState.starting OR machine.MCpackMLState.execute) THEN
	machine.io.out.DoorLock:= FALSE;
END_IF




(* ################################################################################## *)
