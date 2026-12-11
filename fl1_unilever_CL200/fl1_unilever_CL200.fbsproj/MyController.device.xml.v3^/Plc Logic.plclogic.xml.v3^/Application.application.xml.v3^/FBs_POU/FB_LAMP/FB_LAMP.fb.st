__METADATA__
{
  "v3Meta": {
    "objectGuid": "327b8a94-cc65-4ba1-9322-cf9141672e32",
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
FUNCTION_BLOCK FB_LAMP
VAR_INPUT
	blink: BOOL;
	const: BOOL;
	timOn: REAL;
	timOff: REAL;
END_VAR
VAR_OUTPUT
	out : BOOL;
END_VAR
VAR
	distep_Lamp: DINT := 0;
	blink_lamp: BLINK;
	xPulse: BOOL;
END_VAR
__IMPLEMENTATION__
// ###################################################################################
// ###################################################################################
// Lamp 
// ###################################################################################
CASE distep_Lamp OF

// ######################################
0:
IF (NOT blink) AND (NOT const) THEN
	distep_Lamp:= 100;
ELSIF blink AND (NOT const) THEN
	distep_Lamp:= 200;
ELSIF const AND (NOT blink) THEN
	distep_Lamp:= 300;
ELSIF const AND blink THEN
	distep_Lamp:= 200;
END_IF

// ######################################
100:
out:= FALSE;
distep_Lamp:= 0;

// ######################################
200:
blink_lamp(ENABLE:= TRUE, TIMELOW:= REAL_TO_TIME (timOn * 1000), TIMEHIGH:= REAL_TO_TIME (timOff * 1000), OUT=> xPulse);

out:= xPulse;
IF (NOT blink) AND (NOT const) THEN
	distep_Lamp:= 100;	
ELSIF (NOT blink) AND const THEN
	distep_Lamp:= 300;
END_IF


// ######################################
300:
out:= TRUE;
distep_Lamp:= 0;


END_CASE
// ###################################################################################
