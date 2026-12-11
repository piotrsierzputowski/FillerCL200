__METADATA__
{
  "v3Meta": {
    "objectGuid": "c442f712-99f4-494d-8e33-11e732e5c621",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD workPumpBlowing
VAR_INPUT
END_VAR

VAR
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_PumpBlowing OF

(* ################################################# *)
0:
IF xStartPumpBlowing  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	distep_FB_PumpBlowing:= 10;
END_IF

(* ################################################# *)
10:
TON_PumpBlowing(IN:= FALSE, PT:= , Q=> , ET=> );
TON_OverpresureBlowing(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_PumpBlowing.Q) AND NOT(TON_OverpresureBlowing.Q) THEN
	distep_FB_PumpBlowing:= 20;
END_IF

(* ################################################# *)
20:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_PumpBlowing:= 30;

(* ################################################# *)
30:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_PumpBlowing:= 40;
ELSIF (NOT xStartPumpBlowing) THEN
	distep_FB_PumpBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_PumpBlowing:= 5000;	
END_IF

(* ################################################# *)
40:
vF_TankDrainValve.fastStart();
distep_FB_PumpBlowing:= 50;

(* ################################################# *)
50:
TON_OverpresureBlowing(IN:=TRUE,PT:=timOverpresureBlowing);
IF TON_OverpresureBlowing.Q THEN
	TON_OverpresureBlowing(IN:=FALSE,PT:=timOverpresureBlowing);
	vF_TankDrainValve.fastStop();
	distep_FB_PumpBlowing:= 60;
ELSIF (NOT xStartPumpBlowing) THEN
	distep_FB_PumpBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_PumpBlowing:= 5000;
END_IF

(* ################################################# *)
60:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_PumpBlowing:= 70;
ELSIF (NOT xStartPumpBlowing) THEN
	distep_FB_PumpBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_PumpBlowing:= 5000;	
END_IF

(* ################################################# *)
70:
vD_tankDirectInput.fastStart();
//vF1_safetyPumpValve.fastStart();
distep_FB_PumpBlowing:= 80;

(* ################################################# *)
80:
TON_PumpBlowing(IN:=TRUE,PT:=timPumpBlowing);
IF TON_PumpBlowing.Q THEN
	TON_PumpBlowing(IN:=FALSE);
	distep_FB_PumpBlowing:= 90;
ELSIF (NOT xStartPumpBlowing) THEN
	distep_FB_PumpBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_PumpBlowing:= 5000;
END_IF

(* ################################################# *)
90:
vD_tankDirectInput.fastStop();
//vF1_safetyPumpValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
distep_FB_PumpBlowing:= 1000;

(* ####################################################################################### *)
(* ################################################# *)
1000:
state.done:= TRUE;
state.running:= FALSE;
xStartPumpBlowing := FALSE;
distep_FB_PumpBlowing:= 1010;

(* ################################################# *)
1010:
vA_MainInletValve.fastStop ();
vD_tankDirectInput.fastStop ();
vF_TankDrainValve.fastStop ();
//vF1_safetyPumpValve.fastStop ();
vH_sprayBolls.fastStop ();
vJ_colectorDrainValve.fastStop ();
vK_cleaningValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
distep_FB_PumpBlowing:= 1030;

(* ################################################# *)
1030:
distep_FB_PumpBlowing:= 0;

(* ####################################################################################### *)
(* ################################################# *)
5000:
state.done:= TRUE;
state.running:= FALSE;
xStartPumpBlowing := FALSE;
distep_FB_PumpBlowing:= 1010;

END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
