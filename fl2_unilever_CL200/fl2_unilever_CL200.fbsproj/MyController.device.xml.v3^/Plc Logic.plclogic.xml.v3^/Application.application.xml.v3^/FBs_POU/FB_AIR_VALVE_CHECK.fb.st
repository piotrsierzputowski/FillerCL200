__METADATA__
{
  "v3Meta": {
    "objectGuid": "9615d4e4-54da-4ddf-b3f2-840097e9f86d",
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
FUNCTION_BLOCK FB_AIR_VALVE_CHECK
VAR_INPUT
	safetyStatus	: BOOL;
	valveV1			: BOOL;
	valveV2			: BOOL;
	sensorS1		: BOOL;
	sensorS2		: BOOL;
END_VAR
VAR_OUTPUT
	mainValveOK		: BOOL;
	mainValveErr	: BOOL;
END_VAR
VAR
	distep_CheckMainValve	: DINT:= 0;
	TON_CheckSensor			: TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
CASE distep_CheckMainValve OF
		
0:
IF safetyStatus AND valveV1 AND valveV2 THEN
	mainValveErr:= FALSE;
	distep_CheckMainValve:= 100;	
ELSIF (NOT safetyStatus) THEN
	mainValveErr:= FALSE;
	distep_CheckMainValve:= 300;
END_IF

100:
TON_CheckSensor(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckSensor.Q) THEN
	distep_CheckMainValve:= 110;	
END_IF

110:
TON_CheckSensor(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF (NOT sensorS1) AND (NOT sensorS2) THEN
	distep_CheckMainValve:= 120;	
ELSIF TON_CheckSensor.Q THEN
	distep_CheckMainValve:= 500;
ELSIF (NOT safetyStatus) THEN
	distep_CheckMainValve:= 300;
END_IF

120:
mainValveErr:= FALSE;
mainValveOK:= TRUE;
distep_CheckMainValve:= 130;

130:
IF (NOT safetyStatus) THEN
	distep_CheckMainValve:= 300;		
ELSIF sensorS1 OR sensorS2 THEN
	distep_CheckMainValve:= 500;
END_IF


300:
TON_CheckSensor(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckSensor.Q) THEN
	distep_CheckMainValve:= 310;	
END_IF

310:
TON_CheckSensor(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF sensorS1 AND sensorS2 THEN
	distep_CheckMainValve:= 320;	
ELSIF TON_CheckSensor.Q THEN
	distep_CheckMainValve:= 500;
END_IF

320:
mainValveErr:= FALSE;
mainValveOK:= TRUE;
distep_CheckMainValve:= 330;

330:
IF safetyStatus THEN
	distep_CheckMainValve:= 100;		
(*ELSIF (NOT sensorS1)  OR (NOT sensorS2) THEN
	distep_CheckMainValve:= 500;*)
END_IF




500:
mainValveOK:= FALSE;
mainValveErr:= TRUE;
distep_CheckMainValve:= 510;

510:
IF (NOT mainValveErr) THEN
	distep_CheckMainValve:= 0;	
END_IF


END_CASE
(* ###################################################################################################################### *)
