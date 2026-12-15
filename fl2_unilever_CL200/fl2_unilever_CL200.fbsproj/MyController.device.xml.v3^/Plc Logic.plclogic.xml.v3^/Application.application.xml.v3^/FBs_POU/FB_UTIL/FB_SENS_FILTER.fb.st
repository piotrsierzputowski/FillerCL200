__METADATA__
{
  "v3Meta": {
    "objectGuid": "e5b85f08-0f1d-43c3-a652-bcf13493a653",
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
FUNCTION_BLOCK FB_SENS_FILTER
VAR_INPUT
	xSens: BOOL;
	xWtimOn: WORD;
	xWtimOff: WORD;
	xWFactor: WORD;
END_VAR
VAR_OUTPUT
	out: BOOL;
END_VAR
VAR
	g_R_Factor: REAL;
	TON_QUE_ON: TON;
	TON_QUE_OFF: TON;
	g_R_timOn: REAL;
	g_R_timOff: REAL;
	xTIME_ON: TIME;
	xTIME_OFF: TIME;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################### *)
g_R_Factor:= WORD_TO_REAL (xWFactor);
(* ############################################################################################################### *)
g_R_timOn:= WORD_TO_REAL (xWtimOn) * g_R_Factor;
g_R_timOff:= WORD_TO_REAL (xWtimOff) * g_R_Factor;

xTIME_ON:= REAL_TO_TIME (g_R_timOn);
xTIME_OFF:= REAL_TO_TIME (g_R_timOff);

(* ############################################################################################################### *)
(* ############################################################################################################### *)
TON_QUE_ON (IN:= xSens, PT:= xTIME_ON, Q=> , ET=> );
IF TON_QUE_ON.Q THEN
	out:= TRUE;
END_IF	
TON_QUE_OFF (IN:= (NOT xSens), PT:= xTIME_OFF, Q=> , ET=> );
IF TON_QUE_OFF.Q THEN
	out:= FALSE;
END_IF	
(* ############################################################################################################### *)
(* ############################################################################################################### *)
(* ############################################################################################################### *)
(* ############################################################################################################### *)
