__METADATA__
{
  "v3Meta": {
    "objectGuid": "62126c65-7183-4468-8fcd-4321e9a5cd9c",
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
FUNCTION_BLOCK FB_LAMPS_PACKML
VAR_INPUT
	blink: BOOL;
	const: BOOL;
	timOn: REAL;
	timOff: REAL;
	
	PackML_State 		: ETH_PACKML_STATE; 
	param				: LAMPS_PACKML_PARAM;
END_VAR
VAR_OUTPUT
	state				: LAMPS_PACKML_STATE;
END_VAR
VAR
	distep_Lamp: DINT := 0;
	blink_lamp: BLINK;
	xPulse: BOOL;
	
	//timBlinkOn		: TIME;
	
	
	lamp_green		: FB_LAMP;
	lamp_red		: FB_LAMP;		
	lamp_white		: FB_LAMP;
	lamp_blue		: FB_LAMP;
	lamp_amber		: FB_LAMP;
	buzzer			: FB_LAMP;
	
END_VAR
__IMPLEMENTATION__
// ###################################################################################


// ###################################################################################
// ###################################################################################
lamp_green(
	blink:= , 
	const:= FALSE, 
	timOn:= param.timeBlinkOn, 
	timOff:= param.timeBlinkOff, 
	out=> );

state.green:= lamp_green.out;


// ###################################################################################
lamp_red(
	blink:= , 
	const:= FALSE, 
	timOn:= param.timeBlinkOn, 
	timOff:= param.timeBlinkOff, 
	out=> );

state.red:= lamp_red.out;

// ###################################################################################
lamp_white(
	blink:= , 
	const:= FALSE, 
	timOn:= param.timeBlinkOn, 
	timOff:= param.timeBlinkOff, 
	out=> );
	
state.white:= lamp_white.out;

// ###################################################################################
lamp_blue(
	blink:= , 
	const:= FALSE, 
	timOn:= param.timeBlinkOn, 
	timOff:= param.timeBlinkOff, 
	out=> );
	
state.blue:= lamp_blue.out;

// ###################################################################################
lamp_amber(
	blink:= , 
	const:= FALSE, 
	timOn:= param.timeBlinkOn, 
	timOff:= param.timeBlinkOff, 
	out=> );
	
state.amber:= lamp_amber.out;

// ###################################################################################
// ###################################################################################
IF PackML_State.workState.aborting OR PackML_State.workState.aborted OR PackML_State.workState.clearing THEN
	lamp_green.blink:= FALSE;
	lamp_green.const:= FALSE;
	lamp_white.blink:= FALSE;
	lamp_white.const:= FALSE;
	lamp_blue.blink:= FALSE;
	lamp_blue.const:= FALSE;
	lamp_amber.blink:= FALSE;
	lamp_amber.const:= FALSE;
	lamp_red.blink:= TRUE;
	lamp_red.const:= FALSE;
END_IF

IF PackML_State.workState.aborting 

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
