__METADATA__
{
  "v3Meta": {
    "objectGuid": "4bd00c37-3017-4790-805c-ef7f7d8d5b47",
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
PROGRAM worker_pse_motors
(*
	Purpose     : Controls the three PSE centring adjustment motors (L/M/R) and the combined centring drive, positions and alarms.
	Called from : worker_station
*)
VAR
	R_TRIG_MoveExt		: R_TRIG;
	R_TRIG_MoveHomeExt	: R_TRIG;
	

END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
machine.param.centerPSE_SafetyPosition:= CENTR_SAFETY_POS;

IF (machine.pseCentrFiller.state.actualPos_mm < machine.param.centerPSE_SafetyPosition) THEN
	machine.state.centerPseSafetyPos:= TRUE;
ELSE
	machine.state.centerPseSafetyPos:= FALSE;
END_IF

(* ################################################################################################################################ *)
pseFillerCentrL ();
pseFillerCentrM ();
pseFillerCentrR ();
pseCentrFiller ();


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
