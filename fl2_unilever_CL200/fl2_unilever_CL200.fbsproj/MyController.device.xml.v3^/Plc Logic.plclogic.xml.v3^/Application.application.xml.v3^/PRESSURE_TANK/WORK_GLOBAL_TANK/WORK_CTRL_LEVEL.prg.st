__METADATA__
{
  "v3Meta": {
    "objectGuid": "ab8a52ae-84a8-43a0-90eb-e1ca675d1076",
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
PROGRAM WORK_CTRL_LEVEL
(*
	Purpose     : Monitors buffer tank high-high level/volume after startup delay; stops the tank, closes valves and raises tank-full alarm.
	Called from : POU_Tank_Manual
*)
VAR
	TON_WaitForPLCStart: TON;
	g_b_Flag_CTRL: BOOL:= FALSE;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
rHIGH_HIGH_Level_VolumeMeasureBuffertank:= 6500.0;
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
TON_WaitForPLCStart(IN:= TRUE, PT:= T#120S, Q=> , ET=> );
IF TON_WaitForPLCStart.Q THEN
	g_b_Flag_CTRL:= TRUE;	
END_IF


(* ###################################################################################################################### *)
machine.io.in.HIGH_MAX_LEVEL:= TRUE;

(* ###################################################################################################################### *)
CASE distep_Tank_WorkCtrlLEVEL OF
(* ################################################# *)
0:
IF (NOT machine.io.in.HIGH_MAX_LEVEL) OR ((rVolumeMeasureBuffertank_L > rHIGH_HIGH_Level_VolumeMeasureBuffertank) AND
		(rHIGH_HIGH_Level_VolumeMeasureBuffertank > 0))	 THEN
	IF g_b_Flag_CTRL THEN
		distep_Tank_WorkCtrlLEVEL:= 10;
	END_IF
END_IF

(* ################################################# *)
10:
xTank_MBErr_TankFull:= TRUE;
xTank_Flag_RUN:= FALSE;
VALVE_OFF ();
distep_Tank_WorkCtrlLEVEL:= 20;

(* ################################################# *)
20:
distep_Tank_WorkCtrlLEVEL:= 30;

(* ################################################# *)
30:
machine.io.out.AirpressureFeedingBuffertank:= FALSE;
machine.tankVolume.drive.closeInputValve ();
IF (NOT xTank_MBErr_FAULT) AND machine.io.in.HIGH_MAX_LEVEL THEN
	distep_Tank_WorkCtrlLEVEL:= 0;
END_IF


END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
