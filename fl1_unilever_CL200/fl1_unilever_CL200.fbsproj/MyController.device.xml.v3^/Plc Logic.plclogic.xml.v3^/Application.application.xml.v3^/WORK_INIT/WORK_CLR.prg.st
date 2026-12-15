__METADATA__
{
  "v3Meta": {
    "objectGuid": "59344989-1caf-4bfe-8414-f02b6e4ce415",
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
PROGRAM WORK_CLR
(*
	Purpose     : Resets filler work outputs and active/manual state, stops the inlet valve and clears initialisation.
	Called from : MOTIONS_INIT, WORK_TANK_AUTO
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
machine.io.out.FlexStart			:= FALSE;
machine.io.out.FlexFastStart		:= FALSE;

machine.io.out.Work				:= FALSE;
machine.state.active	:= FALSE;


(* ############################################################################################################## *)
machine.inputValve.fastStop ();

(* ############################################################################################################## *)
CLR_INIT ();

(* ############################################################################################################## *)
(* ###############################################*)
distep_Work_MAN_INIT	:= E_ManInitStep.IDLE;

(* ############################################################################################################## *)
(* ###############################################*)
machine.state.manualMode:= FALSE;
(* ###############################################*)
(* ###############################################*)

(* ############################################################################################################## *)
