__METADATA__
{
  "v3Meta": {
    "objectGuid": "79e67909-9cb2-4b0b-976e-a15ee146d411",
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
FUNCTION_BLOCK FB_AIR_CTRL
VAR_INPUT
	digitalMode				: BOOL;
	xAirSensor				: BOOL;
	wAirPressureAn			: INT;
	wPressureMin			: WORD;
	wPressuerMax			: WORD;
	xMainValve				: BOOL;
	xRun					: BOOL;
END_VAR
VAR_OUTPUT
	wAirPressure			: WORD;
	xAirPressureOK			: BOOL;
	xAirError				: BOOL;
END_VAR
VAR
	rAirPressureAn			: REAL;
	rAirPressureBar			: REAL;
	distep_CheckAir			: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// y = 0,0003x + 0,0129
rAirPressureAn:= INT_TO_REAL (wAirPressureAn);
rAirPressureBar:= ((0.058545454545455 * rAirPressureAn) - 141.59454545455);
IF (rAirPressureBar > 0) THEN
	wAirPressure:= REAL_TO_WORD (rAirPressureBar);	
ELSE
	wAirPressure:= 0;
END_IF

(* ###################################################################################################################### *)
IF digitalMode THEN
	xAirPressureOK:= xAirSensor;
ELSE
	IF (wAirPressure >= wPressureMin) AND (wAirPressure < wPressuerMax) THEN
		xAirPressureOK:= TRUE;	
	ELSE
		xAirPressureOK:= FALSE;
	END_IF
END_IF


(* ###################################################################################################################### *)
CASE distep_CheckAir OF
	
0:
IF  ((wAirPressure < wPressureMin) OR (wAirPressure > wPressuerMax)) AND xMainValve AND (NOT digitalMode) AND xRun THEN
	distep_CheckAir:= 10;	
ELSIF (NOT xAirSensor) AND xMainValve AND digitalMode AND xRun THEN
 	distep_CheckAir:= 10;
END_IF
	
10:
xAirError:= TRUE;
distep_CheckAir:= 20;

20:
IF (NOT xAirError) THEN
	distep_CheckAir:= 0;
ELSIF (wAirPressure > wPressureMin) AND (wAirPressure < wPressuerMax) AND (NOT digitalMode) THEN
	xAirError:= FALSE;
	distep_CheckAir:= 0;	
ELSIF xAirSensor AND digitalMode THEN
	xAirError:= FALSE;
	distep_CheckAir:= 0;	
END_IF


END_CASE
(* ###################################################################################################################### *)

