__METADATA__
{
  "v3Meta": {
    "objectGuid": "fd1b49c6-7054-40b6-84f3-b33040b782ea",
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
PROGRAM VALVE_OFF
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*xAdjValvePressureControlBuffertank_SteringEN:= FALSE;*)
(* ###################################################################################################################### *)
(* DM72F0 *)
(* ###################################################################################################################### *)
(* DM72F1 *)
xOut_AirpressureFeedingBuffertank:= FALSE;
machine.tankPressure.drive.manualPressureFeedOff();
(* ###################################################################################################################### *)
(* DO12TE *)
machine.tankVolume.drive.closeInputValve ();
machine.vF_TankDrainValve.fastStop ();
//machine.vF1_safetyPumpValve.fastStop ();
machine.vK_cleaningValve.fastStop ();
machine.vH_sprayBollsValve.fastStop ();
xOut_AirpressureFeedingWaterpump:= FALSE;

machine.vN_ManifoldValve.fastStop();
machine.vA_MainInletValve.fastStop();
machine.vD_inletDrainValve.fastStop();
machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
//machine.vJ1_colectorDrainValve.fastStop();
//machine.vJ2_colectorDrainValve.fastStop();
(* ###################################################################################################################### *)
(* TM5C12D8_1 *)

(* ###################################################################################################################### *)
(* TM5C12D8_2 *)

(* ###################################################################################################################### *)
(* TM5C12D8_3 *)


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
	
