__METADATA__
{
  "v3Meta": {
    "objectGuid": "202b305f-95d2-4c69-8fe6-f5b9d9683a0e",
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
PROGRAM MAN_WORK
(*
	Purpose     : Calls the manual-mode programs for filler, nozzle centring, nozzle axis, push axis and filler test.
	Called from : POU_Main
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
MAN_WORK_MFILL ();

MAN_NOZZLES_CENTR ();
MAN_AX_NOZZLES ();
MAN_AX_PUSH_POS ();


MAN_TEST_FILLER ();
(* ###################################################################################################################### *)
