__METADATA__
{
  "v3Meta": {
    "objectGuid": "2f5fd0f1-8068-44d2-984c-ec0c62396e10",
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
PROGRAM First_RUN
(*
	Purpose     : Initializes rotator 1-2 and 3-4 vacuum pump drives once on the first PLC cycle.
	Called from : worker_RotatorPump
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
IF g_b_FirstRun THEN
	rotatorMachine.rotator12VacumPump.drive.init();
	rotatorMachine.rotator34VacumPump.drive.init();
	
	
	g_b_FirstRun:= FALSE;
END_IF

(* ###################################################################################################################### *)
