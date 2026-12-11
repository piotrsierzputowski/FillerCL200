__METADATA__
{
  "v3Meta": {
    "objectGuid": "7aa7b040-e893-4b2a-9129-ba5efc0a1fb8",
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
FUNCTION_BLOCK FB_HOUR_METER
VAR_INPUT
	in : BOOL;
END_VAR
VAR_IN_OUT
	state	: HOUR_METER_STATE;
END_VAR
VAR
	t	: FB_TON_PAUSABLE;
	cnt : INT;
	sec : UINT;
END_VAR
__IMPLEMENTATION__
t(IN := TRUE, PT := T#1S);
IF t.Q THEN
	t(IN := FALSE, PT := T#0S);	
	sec := sec + 1;
	IF in THEN
		COUNTER_HOUR_METER := COUNTER_HOUR_METER + 1;
	END_IF
END_IF
state.actual := COUNTER_HOUR_METER/3600;
cnt := cnt + 1;
