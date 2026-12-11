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
VAR
	g_b_Zn_EN_MAN_WORKS: BOOL;
	Obr_aa: INT;
	TON_CzasRuchuObr: TON;
	TON_CzasTrigCheckerMan: TON;
	TON_WaitForReadChecker: TON;
	TON_StartTrigCheckerMan: TON;

	TON_StartSzukZnacznik: TON;
	g_b_StartSzukZn_EN: BOOL;
	TON_WaitForNextMove: TON;
	TON_EzBezpOFFManual: TON;
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xTank_MBRun_MANUAL:= R403055.0;
(*xMBRun_PUMP_MAN_V1:= R40055.9;
xMBRun_PUMP_MAN_V2:= R40055.10;*)

(* ######################################################################################### *)
xTank_MBStop_MANUAL:= R403056.0;
(*xMBStop_PUMP_MAN_V1:= R40056.9;
xMBStop_PUMP_MAN_V2:= R40056.10;*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################### *)
//xTank_Zn_MANUAL:= machine.state.manualMode;
xTank_MB_MANUAL:= machine.state.manualMode;
IF xTank_Zn_MANUAL  THEN
	IF (NOT xMB_NozzlesAutoClean) AND (NOT xMB_TankPressure_OFF) AND (NOT xMB_PressureTankAutoClean) AND (NOT xMB_EmptyingTankAutoClean) THEN
		xAdjValvePressureControlBuffertank_SteringViaHMI:= TRUE;
		xAdjValvePressureControlBuffertank_SteringViaPLC:= FALSE;
	ELSIF xMB_AutoCleaning THEN
		xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
		xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
	END_IF
ELSE
	xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
END_IF
(*Ustawianie trybu MANUAL*)

IF xTank_MBRun_MANUAL THEN
	xTank_MB_MANUAL:= TRUE;
	xTank_Zn_MANUAL:= TRUE;
	xTank_MBRun_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaHMI:= TRUE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= FALSE;
	R403055:= R403055 AND ( 2#1111_1111_1111_1110);
END_IF;

(* ###################################### *)
(*Kasowanie trybu MANUAL*)
IF xTank_MBStop_MANUAL THEN
	xTank_MB_MANUAL:= FALSE;
	xTank_Zn_MANUAL:= FALSE;
	xTank_MBStop_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
	R403056:= R403056 AND ( 2#1111_1111_1111_1110);
//	R403056:= 0;
//	R403057:= 0;
//	R403058:= 0;
END_IF;


(* ###################################################################################################################### *)
(*g_b_Zn_EN_MAN_WORKS:= xTank_Zn_MANUAL  AND (NOT xTank_Zn_PRACA);*)
g_b_Zn_EN_MAN_WORKS:=  (NOT xTank_Zn_PRACA);

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
