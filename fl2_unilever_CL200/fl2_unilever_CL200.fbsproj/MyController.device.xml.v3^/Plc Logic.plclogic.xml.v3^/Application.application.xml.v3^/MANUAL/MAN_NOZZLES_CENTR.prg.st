__METADATA__
{
  "v3Meta": {
    "objectGuid": "e0dedbbf-911e-4a02-a203-5a18b7b4e42b",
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
PROGRAM MAN_NOZZLES_CENTR
(*
	Purpose     : Handles HMI step jog commands for the nozzles up/down with tray-sensor collision check.
	Called from : MAN_WORK
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################# *)
(* Manual movement handling *)
(* ####################################################################################### *)
xMBRun_Go_Step_NozzlesUp		:= wMBRun_StepMove.10;
xMBRun_Go_Step_NozzlesDown		:= wMBRun_StepMove.11;
xMBStop_Go_Step_NozzlesUp		:= wMBStop_StepMove.10;
xMBStop_Go_Step_NozzlesDown		:= wMBStop_StepMove.11;

xMBRun_Go_Step_CentrUp			:= wMBRun_StepMove.12;
xMBRun_Go_Step_CentrDown		:= wMBRun_StepMove.13;
xMBStop_Go_Step_CentrUp			:= wMBStop_StepMove.12;
xMBStop_Go_Step_CentrDown		:= wMBStop_StepMove.13;

(* ###################################################################################################################### *)
IF xMBRun_Go_Step_NozzlesUp  THEN
	xMBRun_Go_Step_NozzlesUp:= FALSE;
	xMB_NozzleColision:= FALSE;
	xNozzle_Man_Cw:= TRUE;
	wMBRun_StepMove.10 := FALSE;
END_IF
IF xMBStop_Go_Step_NozzlesUp THEN
	xMBStop_Go_Step_NozzlesUp:= FALSE;
	xNozzle_Man_Cw:= FALSE;
	wMBStop_StepMove.10 := FALSE;
END_IF

IF xMBRun_Go_Step_NozzlesDown AND machine.io.in.TrayInSens THEN
	xMBRun_Go_Step_NozzlesDown:= FALSE;
	xMB_NozzleColision:= FALSE;
	xNozzle_Man_Ccw:= TRUE;
	wMBRun_StepMove.11 := FALSE;
ELSIF xMBRun_Go_Step_NozzlesDown AND (NOT machine.io.in.TrayInSens) AND (NOT xMB_NozzleColision) THEN
	xMBRun_Go_Step_NozzlesDown:= FALSE;
	xNozzle_Man_Ccw:= FALSE;
	xMB_NozzleColision:= TRUE;
	wMBRun_StepMove.11 := FALSE;
END_IF
IF xMBStop_Go_Step_NozzlesDown THEN
	xMBStop_Go_Step_NozzlesDown:= FALSE;
	xNozzle_Man_Ccw:= FALSE;
	wMBStop_StepMove.11 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
