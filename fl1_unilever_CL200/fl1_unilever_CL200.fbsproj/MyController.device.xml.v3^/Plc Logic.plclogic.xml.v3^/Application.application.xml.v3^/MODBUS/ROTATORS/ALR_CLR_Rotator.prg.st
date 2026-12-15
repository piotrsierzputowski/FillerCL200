__METADATA__
{
  "v3Meta": {
    "objectGuid": "265f547f-9e95-4f58-8a71-168c8f5e70e6",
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
PROGRAM ALR_CLR_Rotator
(*
	Purpose     : Clears individual rotator alarm flags (axis, timeout, torque, vacuum, camera) per bit of the HMI clear words wErrRot0/1_CLR.
	Called from : ALARMS_Rotator
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (wErrRot0_CLR <>0) THEN
	IF (wErrRot0_CLR.1) THEN		xMBErr_Rotator1AxisError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErrRot0_CLR.2) THEN		xMBErr_Rotator1TimeoutError:= FALSE;			wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErrRot0_CLR.3) THEN		xMBErr_Rotator1TorqueError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErrRot0_CLR.4) THEN		xMBErr_Rotator2AxisError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErrRot0_CLR.5) THEN		xMBErr_Rotator2TimeoutError:= FALSE;			wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErrRot0_CLR.6) THEN		xMBErr_Rotator2TorqueError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErrRot0_CLR.7) THEN		xMBErr_Rotator3AxisError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErrRot0_CLR.8) THEN		xMBErr_Rotator3TimeoutError:= FALSE;			wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErrRot0_CLR.9) THEN		xMBErr_Rotator3TorqueError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErrRot0_CLR.10) THEN		xMBErr_Rotator4AxisError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErrRot0_CLR.11) THEN		xMBErr_Rotator4TimeoutError:= FALSE;			wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErrRot0_CLR.12) THEN		xMBErr_Rotator4TorqueError:= FALSE;				wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErrRot0_CLR.13) THEN		xMBErr_Rotator12VacuumPumpFault:= FALSE;		wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErrRot0_CLR.14) THEN		xMBErr_Rotator34VacuumPumpFault:= FALSE;		wErrRot0_CLR:= wErrRot0_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErrRot0_CLR.15) THEN														wErrRot0_CLR:= wErrRot0_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF

IF (wErrRot1_CLR <>0) THEN
	IF (wErrRot1_CLR.0) THEN		xMBErr_RotatorCameraMotorAdj:= FALSE;			wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_1111_1110);	END_IF
	IF (wErrRot1_CLR.1) THEN		xMBErr_RotatorCamMotorAdjMissPwr:= FALSE;		wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_1111_1101);	END_IF
	IF (wErrRot1_CLR.2) THEN		xMBErr_Rotator1VacumSensor:= FALSE;				wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_1111_1011);	END_IF
	IF (wErrRot1_CLR.3) THEN		xMBErr_Rotator2VacumSensor:= FALSE;				wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_1111_0111);	END_IF
	IF (wErrRot1_CLR.4) THEN		xMBErr_Rotator3VacumSensor:= FALSE;				wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_1110_1111);	END_IF
	IF (wErrRot1_CLR.5) THEN		xMBErr_Rotator4VacumSensor:= FALSE;				wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_1101_1111);	END_IF
	IF (wErrRot1_CLR.6) THEN		xMBErr_RotatorCameraErr:= FALSE;				wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_1011_1111);	END_IF
	IF (wErrRot1_CLR.7) THEN		xMBErr_RotatorNoProduct:= FALSE;												wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1111_0111_1111);	END_IF
	IF (wErrRot1_CLR.8) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1110_1111_1111);	END_IF
	IF (wErrRot1_CLR.9) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1101_1111_1111);	END_IF
	IF (wErrRot1_CLR.10) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_1011_1111_1111);	END_IF
	IF (wErrRot1_CLR.11) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1111_0111_1111_1111);	END_IF
	IF (wErrRot1_CLR.12) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1110_1111_1111_1111);	END_IF
	IF (wErrRot1_CLR.13) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1101_1111_1111_1111);	END_IF
	IF (wErrRot1_CLR.14) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#1011_1111_1111_1111);	END_IF
	IF (wErrRot1_CLR.15) THEN														wErrRot1_CLR:= wErrRot1_CLR AND ( 2#0111_1111_1111_1111);	END_IF
END_IF



(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)


