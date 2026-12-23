__METADATA__
{
  "v3Meta": {
    "objectGuid": "59b012da-d10b-4d64-8bb8-68c21a5b1e98",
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
PROGRAM worker_rotator_machine
(*
	Purpose     : Derives rotator machine state (emergency, alarm, ready, active/stopping) and sets fixed input conveyor speed.
	Called from : worker_station
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
rotatorMachine.state.emergencyDelayed		:= (machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY) OR machine.config.safetySim;
rotatorMachine.state.globalAlarm			:= xMBErr_RotatorGlobal;
rotatorMachine.state.alarmStopNextMachine	:= xMBErr_RotatorGlobal;
rotatorMachine.state.ready					:= rotatorMachine.state.initializationStatus;

(* ############################################################################################################## *)
rotatorMachine.conveyorSpeed		:= 130.0;	// input conveyor speed [m/min], fixed (no HMI register)
rotatorMachine.conveyorSpeed_m_s	:= machine.conveyorSpeed / 60.0;


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)

(* ############################################################################################################## *)
IF rotatorMachine.rotator_packML_u2.state.workState.execute THEN
	rotatorMachine.state.active:= TRUE;
END_IF

IF rotatorMachine.state.active THEN
	IF 	rotatorMachine.state.stoping AND 
		(worker_rotatorStation1.step <= 10) AND (worker_rotatorStation2.step <= 10) THEN
		rotatorMachine.state.stoping:= FALSE;	
	END_IF
END_IF
IF (NOT rotatorMachine.state.active) THEN
	rotatorMachine.state.stoping:= FALSE;	
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
