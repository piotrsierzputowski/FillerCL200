__METADATA__
{
  "v3Meta": {
    "objectGuid": "9cf701b6-f0cc-4513-b252-53914e00ac40",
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
PROGRAM POU_Fast
VAR
	BlinkEchange: BLINK;

	
	
	
END_VAR
__IMPLEMENTATION__
;
(* ################################################################################################################################ *)
//BlinkEchange(ENABLE:= TRUE, TIMELOW:= T#100MS, TIMEHIGH:= T#100MS, OUT=> ETH_FillerToCapper_Echange);

//ETH_FillerToCapper_Echange:= aaa;

(* ################################################################################################################################ *)
worker_mc_filler ();

//visu_flowmeter();
(* ################################################################################################################################ *)
