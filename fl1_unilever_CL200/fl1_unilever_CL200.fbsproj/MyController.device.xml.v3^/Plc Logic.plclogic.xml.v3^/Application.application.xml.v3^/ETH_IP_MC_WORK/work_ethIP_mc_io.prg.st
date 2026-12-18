__METADATA__
{
  "v3Meta": {
    "objectGuid": "4bb38430-b737-45cb-9d15-e5690b21f1cd",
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
PROGRAM work_ethIP_mc_io
(*
	Purpose     : Calls the EtherNet/IP input and output mapping programs for the multicarrier (MC) interface.
	Called from : POU_Main
*)
VAR
	bTempPackMLState	: BYTE;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
work_ethIP_mc_in ();
worker_twinMC ();	// digital twin: Multicarrier model (replaces the MC inputs while twin_xSimMC)
work_ethIP_mc_out ();
(* ###################################################################################################################### *)


