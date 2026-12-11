__METADATA__
{
  "v3Meta": {
    "objectGuid": "ca0d1a65-df75-4110-9ec7-562cf0ec3d04",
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
FUNCTION_BLOCK FB_UTIL_SAFETY_1
VAR_INPUT
	xExMode			: BOOL;
	xUnlockStopMode	: BOOL;
	xReset			: BOOL;
	xEstopOK		: BOOL;
	xGuardOK		: BOOL;
	xSafetyExOK		: BOOL;
	xExternalEstop	: BOOL;
	xUnlock			: BOOL;
	xActive			: BOOL;
END_VAR
VAR_OUTPUT
	xOutReset		: BOOL;
	xOutResetEx		: BOOL;
	xOutLedRst		: BOOL;
	xOutSafetyDown	: BOOL;
	xOutUnlock		: BOOL;
	xOutStopPulse	: BOOL;
END_VAR
VAR
	BLINK_OUT				: BLINK;
	xBlinkEn				: BOOL;
	xBlinkOut				: BOOL;
	timBlinkLow				: TIME;
	timBlinkHigh			: TIME;
	
	distep_Check_ExtEstop	: DINT := 0;
	F_TRIG_ExtEstop			: F_TRIG;
	TON_ExtEtop				: TON;
	
	distep_Check_Guard		: DINT := 0;
	TON_WaitForGuard		: TON;
	xRstGuard				: BOOL;
	
	distep_StopUnlock		: DINT:= 0;
	TON_StopPulse			: TON;
	TON_LongStop			: TON;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################### *)
safetyUnlock ();

(* ############################################################################################################### *)
(* ############################################################################################################### *)
IF  ((NOT xSafetyExOK) AND xExMode) AND (NOT xEstopOK) AND (NOT xGuardOK) THEN
	timBlinkLow:= T#2S;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF (xSafetyExOK OR (NOT xExMode)) AND (NOT xEstopOK) AND (NOT xGuardOK) THEN
	timBlinkLow:= T#1S;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF (xSafetyExOK OR (NOT xExMode)) AND xEstopOK AND (NOT xGuardOK) THEN
	timBlinkLow:= T#200MS;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF  (xSafetyExOK OR (NOT xExMode)) AND xEstopOK AND xGuardOK THEN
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
xOutReset:= (xReset OR xRstGuard) AND (xSafetyExOK OR (NOT xExMode));

(* ############################################################################################################### *)
CASE distep_Check_Guard OF
	
0:
IF xEstopOK AND (NOT xGuardOK) AND  xReset THEN
	distep_Check_Guard:= 10;	
END_IF

10:
TON_WaitForGuard(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForGuard.Q) THEN
	distep_Check_Guard:= 20;	
END_IF

20:
TON_WaitForGuard(IN:= TRUE, PT:= T#400MS, Q=> , ET=> );
IF TON_WaitForGuard.Q THEN
	IF xEstopOK AND xGuardOK THEN
		distep_Check_Guard:= 0;
	ELSIF xEstopOK AND (NOT xGuardOK) THEN
	 	distep_Check_Guard:= 30;
	ELSIF (NOT xEstopOK) THEN
		distep_Check_Guard:= 0;
	END_IF
ELSIF (NOT xEstopOK) THEN
	distep_Check_Guard:= 0;
END_IF

30:
xOutUnlock:= TRUE;
TON_WaitForGuard(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForGuard.Q) THEN
	distep_Check_Guard:= 40;	
END_IF

40:
TON_WaitForGuard(IN:= TRUE, PT:= T#400MS, Q=> , ET=> );
IF TON_WaitForGuard.Q THEN
	distep_Check_Guard:= 50;
END_IF

50:
xOutUnlock:= FALSE;
TON_WaitForGuard(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForGuard.Q) THEN
	distep_Check_Guard:= 60;	
END_IF

60:
TON_WaitForGuard(IN:= TRUE, PT:= T#400MS, Q=> , ET=> );
IF TON_WaitForGuard.Q THEN
	distep_Check_Guard:= 70;
END_IF

70:
TON_WaitForGuard(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForGuard.Q) THEN
	xRstGuard:= TRUE;
	distep_Check_Guard:= 80;	
END_IF

80:
TON_WaitForGuard(IN:= TRUE, PT:= T#500MS, Q=> , ET=> );
IF TON_WaitForGuard.Q THEN
	xRstGuard:= FALSE;
	distep_Check_Guard:= 0;
END_IF

END_CASE



(* ############################################################################################################### *)
(* ############################################################################################################### *)
CASE distep_Check_ExtEstop OF
	
0:
IF xEstopOK THEN
	distep_Check_ExtEstop:= 10;	
END_IF

10:
F_TRIG_ExtEstop(CLK:= xExternalEstop, Q=> );

IF F_TRIG_ExtEstop.Q THEN
	distep_Check_ExtEstop:= 20;
ELSIF (NOT xEstopOK) THEN
	distep_Check_ExtEstop:= 0;	
END_IF


20:
xOutSafetyDown:= TRUE;
distep_Check_ExtEstop:= 30;

30:
IF xExternalEstop AND xEstopOK THEN
	distep_Check_ExtEstop:= 0;	
END_IF

END_CASE

TON_ExtEtop(IN:= xOutSafetyDown, PT:= T#2S, Q=> , ET=> );
IF TON_ExtEtop.Q THEN
	xOutSafetyDown:= FALSE;	
END_IF

(* ############################################################################################################### *)


