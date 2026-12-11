__METADATA__
{
  "v3Meta": {
    "objectGuid": "0c5a16e7-00db-420e-823b-2a6e0aeaaa5a",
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
FUNCTION_BLOCK FB_StartBtn
VAR_INPUT
	trigger : BOOL;
	timeOn : DINT;
	timeOff : DINT;
END_VAR
VAR_OUTPUT
	out : BOOL;
END_VAR
VAR
	timerOn : TON;
	timerOff : TON;
END_VAR
__IMPLEMENTATION__
IF trigger THEN
	timerOn(IN:=(NOT timerOff.Q),PT:=T#1S);
	timerOff(IN:=(timerOn.Q),PT:=T#1S);
	out := trigger AND timerOn.Q;
ELSE
	timerOn(IN:=FALSE,PT:=T#0S);
	timerOff(IN:=FALSE,PT:=T#0S);
	out := FALSE;
END_IF
