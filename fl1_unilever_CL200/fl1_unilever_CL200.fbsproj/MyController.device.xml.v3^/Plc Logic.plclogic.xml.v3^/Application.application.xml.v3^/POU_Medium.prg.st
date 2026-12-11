__METADATA__
{
  "v3Meta": {
    "objectGuid": "27cfeef3-38ff-4608-a4b3-cdea42298d99",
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
PROGRAM POU_Medium
VAR
END_VAR
__IMPLEMENTATION__
worker_printf ();
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
worker_pse_motors ();
worker_pse_rotator ();

worker_rotatorCamera ();

(* ###################################################################################################################### *)
worker_OpcUA ();
worker_DosingOpcUA ();

worker_PackOS ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
//# PackTag
CASE machine.lineConfig.MES OF
	JEFFERSON_CITY:
		//worker_MES_JeffersonCity(); //Please comment all other 'worker_MES_City' and exclude from build
	MONTERREY:
		//worker_MES_Monterrey(); //Please comment all other 'worker_MES_City' 
	BYDGOSZCZ:
		//worker_MES_Bydgoszcz(); //Please comment all other 'worker_MES_City' 
	JONESBORO:
		//worker_MES_JB(); //Please comment all other 'worker_MES_City' 
	SIMULATION:
		worker_MES_Sim();
END_CASE

//visu_flowmeter();
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
