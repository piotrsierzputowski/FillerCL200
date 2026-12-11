__METADATA__
{
  "v3Meta": {
    "objectGuid": "abcc0439-0193-4b03-81af-43539afd9378",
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
FUNCTION_BLOCK FB_Blink
VAR_INPUT
	white : BOOL;
	red : BOOL;
	green : BOOL;
	blue : BOOL;
	blink : BOOL;
END_VAR
VAR_OUTPUT
	out : COLOR_LIGHT;
END_VAR
VAR
	timerOn : TON;
	timerOff : TON;
END_VAR
__IMPLEMENTATION__
IF blink THEN
	timerOn(IN:=(NOT timerOff.Q),PT:=T#1S);
	timerOff(IN:=(timerOn.Q),PT:=T#1S);
	out.white:=white AND timerOn.Q;
	out.red:=red AND timerOn.Q;
	out.green:=green AND timerOn.Q;
	out.blue:=blue AND timerOn.Q;
ELSE
	timerOn(IN:=FALSE,PT:=T#0S);
	timerOff(IN:=FALSE,PT:=T#0S);
	out.white:=white;
	out.red:=red;
	out.green:=green;
	out.blue:=blue;
END_IF
