__METADATA__
{
  "v3Meta": {
    "objectGuid": "6e6244b6-147e-40f9-8627-fe33b5074546",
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
PROGRAM POU_Faster
(*
	Purpose     : Fast task body: updates the pax cycle count and calls the filler, actuator and nozzle-cleaning workers.
	Task        : Faster (cyclic)
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################### *)
g_W_PAX_CYCLE_COUNT:= wMB_NozzleCount;
(* ###################################################################################### *)
worker_filler ();
worker_actuators ();	// FIL-03: tray, centring device, input valve (were in MAST)

worker_nozzle_for_clean ();
(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################################### *)
