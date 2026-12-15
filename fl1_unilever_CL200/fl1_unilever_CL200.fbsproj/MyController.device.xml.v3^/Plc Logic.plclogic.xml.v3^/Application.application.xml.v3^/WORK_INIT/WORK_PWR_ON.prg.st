__METADATA__
{
  "v3Meta": {
    "objectGuid": "f3165ab7-7b2f-49cb-aef3-8596d764e7df",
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
PROGRAM WORK_PWR_ON
(*
	Purpose     : One-shot power-on initialisation: loads order parameters, sets pick&place MC interface mode and clears homed flags of Y/P axes.
	Called from : POU_Main
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ###############################################*)
IF xRunOnPwrOn THEN
	machine.actOrderParam:= actOrderParam;
	machine.state.pickPlaceMCSimulation:= FALSE;
	machine.state.pickPlaceMCInterface:= TRUE;
	machine.state.axisYhomed:= FALSE;
	machine.state.axisPhomed:= FALSE;
	xRunOnPwrOn:= FALSE;
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)











(* ############################################################################################################## *)
(* ############################################################################################################## *)

