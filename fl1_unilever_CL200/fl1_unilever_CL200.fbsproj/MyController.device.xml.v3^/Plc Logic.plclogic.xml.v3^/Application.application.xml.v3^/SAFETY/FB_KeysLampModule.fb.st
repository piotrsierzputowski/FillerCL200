__METADATA__
{
  "v3Meta": {
    "objectGuid": "29d28f00-0a3e-4cbe-8634-87275ac35fab",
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
 FUNCTION_BLOCK FB_KeysLampModule
VAR_INPUT
	es_Active		: BOOL;
	stoping			: BOOL;
	unlockReq		: BOOL;
	unlocked		: BOOL;
	active			: BOOL;
	xEstopOK		: BOOL;
	xGuardOK		: BOOL;
END_VAR
VAR_OUTPUT
	xOut_ResetLed	: BOOL;
	xOut_StopLed	: BOOL;
END_VAR
VAR
	BLINK_OUT				: PDL.FB_Blinker;
	xBlinkEn				: BOOL;
	xBlinkOut				: BOOL;
	timBlinkLow				: TIME;
	timBlinkHigh			: TIME;
	
	BLINK_STOP				: PDL.FB_Blinker;
	xBlinkStopEn			: BOOL;
	xBlinkStopOut			: BOOL;
	timBlinkStopLow			: TIME;
	timBlinkStopHigh		: TIME;
	xStopOut				: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################### *)
IF (NOT xEstopOK) (*AND (NOT xGuardOK)*) AND (NOT es_Active) THEN
	timBlinkLow:= T#1S;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF xEstopOK AND es_Active AND (NOT xGuardOK) THEN
	timBlinkLow:= T#200MS;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF (NOT xEstopOK) AND (NOT xGuardOK) THEN
	timBlinkLow:= T#1S;
	timBlinkHigh:= T#200MS;
	xBlinkEn:= TRUE;
ELSIF xEstopOK AND es_Active AND xGuardOK THEN
	timBlinkLow:= T#200MS;
	timBlinkHigh:= T#100MS;
	xBlinkEn:= FALSE;	
END_IF
(* ############################################################################################################### *)


(* ############################################################################################################### *)
//BLINK_OUT(ENABLE:= xBlinkEn, TIMELOW:= timBlinkLow, TIMEHIGH:= timBlinkHigh, OUT=> xBlinkOut);
BLINK_OUT (i_xEnable:= xBlinkEn,i_xStart:= TRUE,i_timLow:= timBlinkLow,	i_timHigh:= timBlinkHigh,	q_xActive=> ,q_xOutput=> xBlinkOut);
(* ############################################################################################################### *)
IF xBlinkEn THEN
	xOut_ResetLed:= xBlinkOut;
ELSE
	xOut_ResetLed:= FALSE;
END_IF
(* ############################################################################################################### *)



(* ############################################################################################################### *)
(* ############################################################################################################### *)
BLINK_STOP (i_xEnable:= xBlinkStopEn,i_xStart:= TRUE,i_timLow:= timBlinkStopLow,	i_timHigh:= timBlinkStopHigh,	q_xActive=> ,q_xOutput=> xBlinkStopOut);
IF xBlinkStopEn THEN
	xOut_StopLed:= 	xBlinkStopOut;
ELSE
	xOut_StopLed:= xStopOut;
END_IF

IF unlocked THEN
	xStopOut:= TRUE;	
	xBlinkStopEn:= FALSE;
ELSE
	IF stoping THEN
		xBlinkStopEn:= TRUE;		
	ELSE
		xStopOut:= FALSE;
		xBlinkStopEn:= FALSE;
	END_IF
END_IF

timBlinkStopLow:= T#200MS;
timBlinkStopHigh:= T#200MS;


(* ############################################################################################################### *)


