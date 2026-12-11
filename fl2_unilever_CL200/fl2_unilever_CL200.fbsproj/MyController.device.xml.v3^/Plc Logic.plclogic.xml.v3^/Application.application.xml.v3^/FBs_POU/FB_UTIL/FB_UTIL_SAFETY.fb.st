__METADATA__
{
  "v3Meta": {
    "objectGuid": "409dec68-fd8b-4271-939b-d34e37312e7b",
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
FUNCTION_BLOCK FB_UTIL_SAFETY
VAR_INPUT
	xExMode			: BOOL;
	xUnlockStopMode	: BOOL;
	xLockHighSignal	: BOOL;
	xReset			: BOOL;
	xEstopOK		: BOOL;
	xGuardOK		: BOOL;
	xSafetyExOK		: BOOL;
	xExternalEstop1	: BOOL;
	xExternalEstop2	: BOOL;
	xExternalEstop3	: BOOL;
	xExternalEstop4	: BOOL;
	xUnlock			: BOOL;
	xActive			: BOOL;
	xPressureOK		: BOOL;
END_VAR
VAR_OUTPUT
	xOutReset		: BOOL;
	xOutResetEx		: BOOL;
	xOutLedRst		: BOOL;
	xOutSafetyDown	: BOOL;
	xOutUnlock		: BOOL;
	xOutStopPulse	: BOOL;
	xOutStoping		: BOOL;		
	xOutRstValve	: BOOL;
END_VAR
VAR
	BLINK_OUT				: BLINK;
	xBlinkEn				: BOOL;
	xBlinkOut				: BOOL;
	timBlinkLow				: TIME;
	timBlinkHigh			: TIME;
	
	distep_Check_ExtEstop	: DINT := 0;
	F_TRIG_ExtEstop1		: F_TRIG;
	F_TRIG_ExtEstop2		: F_TRIG;
	F_TRIG_ExtEstop3		: F_TRIG;
	F_TRIG_ExtEstop4		: F_TRIG;
	TON_ExtEtop				: TON;
	
	distepUnlockDoor		: DINT:= 0;
	TON_PulseStop			: TON;
	
	R_TRIG_EstopOK			: R_TRIG;
	TOF_EstopOkBlink		: TOF;
	xResetValveNow			: BOOL;
	R_TRIG_SafetyOK			: R_TRIG;
	
	distep_StopUnlock		: DINT:= 0;
	TON_StopPulse			: TON;
	TON_LongStop			: TON;
	TON_DelayUnlock			: TON;
	TON_UnlockPulse			: TON;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################### *)
safetyUnlock ();

(* ############################################################################################################### *)
unlockDoor ();

(* ############################################################################################################### *)
IF  ((NOT xSafetyExOK) AND xExMode) AND (NOT xEstopOK) AND (NOT xGuardOK) AND (NOT xPressureOK) THEN
	timBlinkLow:= T#2S;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF (xSafetyExOK OR (NOT xExMode)) AND (NOT xEstopOK) AND (NOT xGuardOK) AND (NOT xPressureOK) THEN
	timBlinkLow:= T#1S;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF (xSafetyExOK OR (NOT xExMode)) AND xEstopOK AND (NOT xGuardOK) AND (NOT xPressureOK) THEN
	timBlinkLow:= T#200MS;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF (xSafetyExOK OR (NOT xExMode)) AND xEstopOK AND xGuardOK AND (NOT xPressureOK) THEN
	timBlinkLow:= T#200MS;
	timBlinkHigh:= T#100MS;
	xBlinkEn:= TRUE;
ELSIF  (xSafetyExOK OR (NOT xExMode)) AND xEstopOK AND xGuardOK AND xPressureOK THEN
	xBlinkEn:= FALSE;
END_IF


(* ############################################################################################################### *)
BLINK_OUT(ENABLE:= xBlinkEn, TIMELOW:= timBlinkLow, TIMEHIGH:= timBlinkHigh, OUT=> xBlinkOut);

(* ############################################################################################################### *)
IF xBlinkEn THEN
	xOutLedRst:= xBlinkOut;
ELSE
	xOutLedRst:= FALSE;
END_IF

(* ############################################################################################################### *)
xOutResetEx:=  (xReset) AND xExMode AND (NOT xSafetyExOK);

(* ############################################################################################################### *)
xOutReset:= (xReset) AND (xSafetyExOK OR (NOT xExMode));

(* ############################################################################################################### *)
R_TRIG_SafetyOK(CLK:=((NOT xPressureOK) AND  xEstopOK AND xGuardOK AND (xSafetyExOK OR (NOT xExMode))));


(* ############################################################################################################### *)
R_TRIG_EstopOK(CLK:=(xEstopOK AND xGuardOK AND (xSafetyExOK OR (NOT xExMode))) );
TOF_EstopOkBlink(in:= R_TRIG_EstopOK.Q OR xResetValveNow OR R_TRIG_SafetyOK.Q,pt:=T#200MS,Q=>xOutRstValve); //xOutSafetyOkTrig
xResetValveNow:= FALSE;


(* ############################################################################################################### *)
(* ############################################################################################################### *)
CASE distep_Check_ExtEstop OF
	
0:
IF xEstopOK THEN
	distep_Check_ExtEstop:= 10;	
END_IF

10:
F_TRIG_ExtEstop1(CLK:= xExternalEstop1, Q=> );
F_TRIG_ExtEstop2(CLK:= xExternalEstop2, Q=> );
F_TRIG_ExtEstop3(CLK:= xExternalEstop3, Q=> );
F_TRIG_ExtEstop4(CLK:= xExternalEstop4, Q=> );

IF F_TRIG_ExtEstop1.Q OR F_TRIG_ExtEstop2.Q OR F_TRIG_ExtEstop3.Q OR F_TRIG_ExtEstop4.Q THEN
	distep_Check_ExtEstop:= 20;
ELSIF (NOT xEstopOK) THEN
	distep_Check_ExtEstop:= 0;	
END_IF


20:
xOutSafetyDown:= TRUE;
distep_Check_ExtEstop:= 30;

30:
IF (*xExternalEstop AND*) xEstopOK THEN
	distep_Check_ExtEstop:= 0;	
END_IF

END_CASE

TON_ExtEtop(IN:= xOutSafetyDown, PT:= T#2S, Q=> , ET=> );
IF TON_ExtEtop.Q THEN
	xOutSafetyDown:= FALSE;	
END_IF

(* ############################################################################################################### *)


