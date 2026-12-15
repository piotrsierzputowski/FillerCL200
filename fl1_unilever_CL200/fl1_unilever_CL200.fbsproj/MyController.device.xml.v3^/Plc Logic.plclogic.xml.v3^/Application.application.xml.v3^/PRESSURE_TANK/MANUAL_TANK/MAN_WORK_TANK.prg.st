__METADATA__
{
  "v3Meta": {
    "objectGuid": "e2d88229-81b7-45b8-8819-4fef5b505d44",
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
PROGRAM MAN_WORK_TANK
(*
	Purpose     : Switches buffer tank manual mode on/off from HMI and selects HMI or PLC control of the tank pressure control valve.
	Called from : POU_Tank_Manual
*)
VAR
	g_b_Flag_EN_MAN_WORKS: BOOL;
	Obr_aa: INT;
	TON_WaitForReadChecker: TON;
	TON_StartTrigCheckerMan: TON;

	TON_WaitForNextMove: TON;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xTank_MBRun_MANUAL:= wMBRun_TankManual.0;

(* ######################################################################################### *)
xTank_MBStop_MANUAL:= wMBStop_TankManual.0;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################### *)
xTank_MB_MANUAL:= machine.state.manualMode;
IF xTank_Flag_MANUAL  THEN
	IF (NOT xMB_NozzlesAutoClean) AND (NOT xMB_TankPressure_OFF) AND (NOT xMB_PressureTankAutoClean) AND (NOT xMB_EmptyingTankAutoClean) THEN
		xAdjValvePressureControlBuffertank_ControlViaHMI:= TRUE;
		xAdjValvePressureControlBuffertank_ControlViaPLC:= FALSE;
	ELSIF xMB_AutoCleaning THEN
		xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
		xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	END_IF
ELSE
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
END_IF
(*Set MANUAL mode*)

IF xTank_MBRun_MANUAL THEN
	xTank_MB_MANUAL:= TRUE;
	xTank_Flag_MANUAL:= TRUE;
	xTank_MBRun_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaHMI:= TRUE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= FALSE;
	wMBRun_TankManual.0 := FALSE;
END_IF;

(* ###################################### *)
(*Clear MANUAL mode*)
IF xTank_MBStop_MANUAL THEN
	xTank_MB_MANUAL:= FALSE;
	xTank_Flag_MANUAL:= FALSE;
	xTank_MBStop_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	wMBStop_TankManual.0 := FALSE;
END_IF;


(* ###################################################################################################################### *)
g_b_Flag_EN_MAN_WORKS:=  (NOT xTank_Flag_RUN);

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
