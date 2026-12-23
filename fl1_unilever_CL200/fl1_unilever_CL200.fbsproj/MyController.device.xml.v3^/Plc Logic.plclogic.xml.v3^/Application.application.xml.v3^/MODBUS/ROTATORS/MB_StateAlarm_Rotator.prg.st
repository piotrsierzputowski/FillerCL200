__METADATA__
{
  "v3Meta": {
    "objectGuid": "b9057c09-7e41-4678-a97e-96321e8f643d",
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
PROGRAM MB_StateAlarm_Rotator
(*
	Purpose     : Packs rotator 1-4 error flags (axis, timeout, torque, vacuum, camera) into Modbus alarm words wMBErrRot0/1.
	Called from : worker_station
*)
VAR
	Refr_R45003: BIT_AS_WORD;
	Refr_R45004: BIT_AS_WORD;
END_VAR
__IMPLEMENTATION__
(* ######################################################################################### *)
(* ##################################################### *)	
(* wMBErrRot0 *)
Refr_R45003(
	B00:= xMBErr_RotatorGlobal, 
	B01:= xMBErr_Rotator1AxisError, 
	B02:= xMBErr_Rotator1TimeoutError, 
	B03:= xMBErr_Rotator1TorqueError, 
	B04:= xMBErr_Rotator2AxisError, 
	B05:= xMBErr_Rotator2TimeoutError, 
	B06:= xMBErr_Rotator2TorqueError, 
	B07:= xMBErr_Rotator3AxisError, 
	B08:= xMBErr_Rotator3TimeoutError, 
	B09:= xMBErr_Rotator3TorqueError, 
	B10:= xMBErr_Rotator4AxisError, 
	B11:= xMBErr_Rotator4TimeoutError, 
	B12:= xMBErr_Rotator4TorqueError, 
	B13:= xMBErr_Rotator12VacuumPumpFault, 
	B14:= xMBErr_Rotator34VacuumPumpFault, 
	B15:= FALSE, 
	W=> wMBErrRot0);
	
(* ##################################################### *)	
(* wMBErrRot1 *)
Refr_R45004(
	B00:= xMBErr_RotatorCameraMotorAdj, 
	B01:= xMBErr_RotatorCamMotorAdjMissPwr, 
	B02:= xMBErr_Rotator1VacumSensor, 
	B03:= xMBErr_Rotator2VacumSensor, 
	B04:= xMBErr_Rotator3VacumSensor, 
	B05:= xMBErr_Rotator4VacumSensor, 
	B06:= xMBErr_RotatorCameraErr, 
	B07:= xMBErr_RotatorNoProduct, 
	B08:= FALSE, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> wMBErrRot1);
	

(* ######################################################################################### *)
(* ######################################################################################### *)
