__METADATA__
{
  "v3Meta": {
    "objectGuid": "6e515a0a-0f63-424a-9f3c-c11c34582e2b",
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
PROGRAM WORK_CTRL_ESTOP
(*
	Purpose     : Stops buffer tank pressure control, closes valves and releases tank pressure when filler safety is lost.
	Called from : POU_Tank_Manual
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
CASE distep_Tank_WorkCtrlPWR OF
(* ################################################# *)
0:
IF  machine.safetyStatus.fillerRDY THEN
	xAdjValvePressureControlBuffertank_ControlEN:= TRUE;
	distep_Tank_WorkCtrlPWR:= 10;
END_IF

(* ################################################# *)
10:
IF (NOT  machine.safetyStatus.fillerRDY) THEN
	distep_Tank_WorkCtrlPWR:= 20;
END_IF

(* ################################################# *)
20:
xTank_Flag_RUN:= FALSE;
VALVE_OFF ();
xMB_TankPressure_OFF:= TRUE;
machine.tankPressure.drive.stop ();
machine.tankPressure.drive.releasePressure();
distep_Tank_WorkCtrlPWR:= 30;

(* ################################################# *)
30:
IF (NOT xTank_MBErr_FAULT) AND  machine.safetyStatus.fillerRDY THEN
	distep_Tank_WorkCtrlPWR:= 0;
END_IF

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
