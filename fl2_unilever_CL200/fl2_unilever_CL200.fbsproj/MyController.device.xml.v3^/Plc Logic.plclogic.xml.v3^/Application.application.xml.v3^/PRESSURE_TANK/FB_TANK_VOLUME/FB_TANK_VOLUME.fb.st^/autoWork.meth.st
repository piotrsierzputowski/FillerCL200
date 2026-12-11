__METADATA__
{
  "v3Meta": {
    "objectGuid": "88b64082-317b-41dd-8632-85443b19c793",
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
METHOD autoWork
VAR_INPUT
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################################ *)
state.tankRunWork:= xTankRunAuto OR xTankRunClean OR xTankRunVenting OR xTankRunRinsing OR xTankRunRefillInLoop;
state.tankRunPause:= state.tankRunWork;
state.running:= state.tankRunWork OR state.tankRunPause;
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
(* ################################################# *)
CASE distep_FB_TankVolume OF

(* ################################################# *)
0:
currentStep:= distep_FB_TankVolume;
IF param.tankON AND (xTankRunAuto OR xTankRunClean OR xTankRunVenting OR xTankRunRinsing OR xTankRunRefillInLoop)  THEN
	distep_FB_TankVolume:= 30;//10;
END_IF

(* ################################################# *)
10:
currentStep:= distep_FB_TankVolume;
IF (volumeMeasureBuffertank > param.setPointMAX) AND xTankRunAuto THEN
	state.done:= TRUE;
END_IF

IF (volumeMeasureBuffertank < param.setPointMIN) AND (NOT xEndCycleMode) AND (NOT xTankRunClean) THEN
	//DONE:= FALSE;
	state.done:= FALSE;
	distep_FB_TankVolume:= 20;
ELSIF (volumeMeasureBuffertank < param.zeroLevel) AND (NOT xEndCycleMode) AND (NOT xTankRunClean) THEN
	state.done:= FALSE;
	distep_FB_TankVolume:= 20;
ELSIF xTankRunClean AND ((volumeMeasureBuffertank < param.setPointCLEAN) OR xFeedingBySprayball) THEN	
	state.done:= FALSE;
	distep_FB_TankVolume:= 20;
ELSIF xTankRunVenting AND (volumeMeasureBuffertank < param.setPointVENTING) THEN
	state.done:= FALSE;
	distep_FB_TankVolume:= 20;
ELSIF xTankRunVenting AND (volumeMeasureBuffertank >= param.setPointVENTING) THEN	
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;
ELSIF (volumeMeasureBuffertank > param.setPointHIGHHIGH) THEN
	state.errHighHigh:= TRUE;
	distep_FB_TankVolume:= 1000;
ELSIF (NOT xTankRunAuto) AND (NOT xTankRunClean) AND (NOT xTankRunVenting) AND (NOT xTankRunRinsing) AND (NOT xTankRunRefillInLoop) THEN
	distep_FB_TankVolume:= 1000;
ELSIF  xAlarm THEN
	distep_FB_TankVolume:= 1000;
END_IF

(* ################################################# *)
20:
currentStep:= distep_FB_TankVolume;
TON_DelayPumpOn(IN:= FALSE, PT:= , Q=> , ET=> );

IF xFeedingBySprayball THEN
	sprayball.fastStart ();
ELSE
	prodFeeding.fastStart ();
END_IF
IF (NOT TON_DelayPumpOn.Q) THEN
	distep_FB_TankVolume:= 30;	
END_IF


(* ################################################# *)
30:
currentStep:= distep_FB_TankVolume;
IF xFeedingBySprayball THEN
	sprayball.fastStart ();
ELSE
	prodFeeding.fastStart ();
END_IF

TON_DelayPumpOn(IN:= TRUE, PT:= timDelayPumpOn, Q=> , ET=> );
IF TON_DelayPumpOn.Q THEN
	state.externalRefillPump:= TRUE;	
END_IF

IF (volumeMeasureBuffertank > param.setPointMAX) AND xTankRunAuto THEN
	IF param.valveA_prod_mode THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
	END_IF
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;
ELSIF (volumeMeasureBuffertank > param.setPointCLEAN) AND xTankRunClean AND (NOT xFeedingBySprayball) THEN
	IF param.valveA_prod_mode THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
	END_IF
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;	
ELSIF (volumeMeasureBuffertank > param.setPointMAX) AND xTankRunClean AND xFeedingBySprayball THEN
	IF param.valveA_prod_mode THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
	END_IF
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;	
ELSIF (volumeMeasureBuffertank > param.setPointRefillInLoop) AND xTankRunRefillInLoop THEN
	IF param.valveA_prod_mode THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
	END_IF
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;	
ELSIF (volumeMeasureBuffertank > param.setPointVENTING) AND xTankRunVenting THEN
	IF param.valveA_prod_mode THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
	END_IF
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;	
ELSIF (volumeMeasureBuffertank > param.setPointRNSING) AND xTankRunRinsing THEN
	IF param.valveA_prod_mode THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
	END_IF
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;	
ELSIF xEndCycleMode THEN
	IF param.valveA_prod_mode THEN
		sprayball.fastStop ();
		prodFeeding.fastStop ();
	END_IF
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;
(*ELSIF xZn_MaxTime_Pump_STOP THEN
	state.outProductFeeding:= FALSE;
	state.done:= TRUE;
	distep_FB_TankVolume:= 40;*)
ELSIF (volumeMeasureBuffertank > param.setPointHIGHHIGH) THEN
	state.errHighHigh:= TRUE;
	distep_FB_TankVolume:= 1000;
ELSIF (NOT xTankRunAuto) AND (NOT xTankRunClean) AND (NOT xTankRunVenting) AND (NOT xTankRunRinsing) AND (NOT xTankRunRefillInLoop) THEN
	distep_FB_TankVolume:= 1000;
ELSIF xAlarm THEN
	distep_FB_TankVolume:= 1000;
END_IF

(* ################################################# *)
40:
currentStep:= distep_FB_TankVolume;
state.externalRefillPump:= FALSE;
TON_DelayValveOff(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayValveOff.Q) THEN
	distep_FB_TankVolume:= 50;	
END_IF

(* ################################################# *)
50:
currentStep:= distep_FB_TankVolume;
TON_DelayValveOff(IN:= TRUE, PT:= timDelayValveOff, Q=> , ET=> );
IF TON_DelayValveOff.Q THEN
	distep_FB_TankVolume:= 60;	
ELSIF (NOT xTankRunAuto) AND (NOT xTankRunClean) AND (NOT xTankRunVenting) AND (NOT xTankRunRinsing) AND (NOT xTankRunRefillInLoop) THEN
	distep_FB_TankVolume:= 1000;
ELSIF (volumeMeasureBuffertank > param.setPointHIGHHIGH) THEN
	state.errHighHigh:= TRUE;
	distep_FB_TankVolume:= 1000;
ELSIF xAlarm THEN
	distep_FB_TankVolume:= 1000;
END_IF

(* ################################################# *)
60:
currentStep:= distep_FB_TankVolume;
state.externalRefillPump:= FALSE;
sprayball.fastStop ();
prodFeeding.fastStop ();
distep_FB_TankVolume:= 10;


(* ################################################################################## *)
(* ################################################################################## *)
(* ################################################# *)
1000:
currentStep:= distep_FB_TankVolume;
state.externalRefillPump:= FALSE;
TON_DelayValveOff(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayValveOff.Q) THEN
	distep_FB_TankVolume:= 1010;	
END_IF

(* ################################################# *)
1010:
currentStep:= distep_FB_TankVolume;
state.externalRefillPump:= FALSE;
TON_DelayValveOff(IN:= TRUE, PT:= T#500MS, Q=> , ET=> );
IF TON_DelayValveOff.Q THEN
	distep_FB_TankVolume:= 1020;	
END_IF
	
(* ################################################# *)
1020:
currentStep:= distep_FB_TankVolume;
state.externalRefillPump:= FALSE;
sprayball.fastStop ();
prodFeeding.fastStop ();
state.done:= FALSE;
IF (NOT sprayball.state.out) AND (NOT prodFeeding.state.out) THEN
	distep_FB_TankVolume:= 1030;	
END_IF

(* ################################################# *)
1030:
currentStep:= distep_FB_TankVolume;
IF (NOT xTankRunAuto) AND (NOT xTankRunClean) AND (NOT xTankRunVenting) AND (NOT xTankRunRinsing) AND (NOT xTankRunRefillInLoop) AND (NOT xAlarm) THEN
	distep_FB_TankVolume:= 0;	
ELSIF (NOT xAlarm) THEN
	distep_FB_TankVolume:= 0;
END_IF


END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
