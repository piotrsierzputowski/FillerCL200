__METADATA__
{
  "v3Meta": {
    "objectGuid": "33a3b33a-0db5-47f8-9c4d-2ee4e6a1b404",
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
FUNCTION_BLOCK FB_OVR
VAR_INPUT
	sensor 				: BOOL;
	rTimeOn				: REAL;
	rTimeOff			: REAL;
END_VAR
VAR_OUTPUT
	out					: BOOL;	
END_VAR
VAR
	TON_OVR_ON			: TON;
	TON_OVR_OFF			: TON;
	timOVR_ON			: TIME;
	timOVR_OFF			: TIME;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################### *)
(* ############################################################################################################### *)
timOVR_ON:= REAL_TO_TIME (rTimeOn * 1000);
timOVR_OFF:= REAL_TO_TIME (rTimeOff * 1000);

(* ############################################################################################################### *)
(* ############################################################################################################### *)
IF (rTimeOn = 0) AND (rTimeOff = 0) THEN
	out:= FALSE;	
ELSE
	TON_OVR_ON (IN:= sensor, PT:= timOVR_ON, Q=> , ET=> );
	IF TON_OVR_ON.Q THEN
		out:= TRUE;
	END_IF	
	TON_OVR_OFF (IN:= (NOT sensor), PT:= timOVR_OFF, Q=> , ET=> );
	IF TON_OVR_OFF.Q THEN
		out:= FALSE;
	END_IF	
END_IF
(* ############################################################################################################### *)
(* ############################################################################################################### *)


(* ############################################################################################################### *)
(* ############################################################################################################### *)
