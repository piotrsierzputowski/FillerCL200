__METADATA__
{
  "v3Meta": {
    "objectGuid": "fdb5ecdf-4120-440b-b9b3-8afff1fd50cd",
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
FUNCTION_BLOCK FB_Horn
VAR_INPUT
	trigger : BOOL;
	repeatNum : USINT;
END_VAR
VAR_OUTPUT
	out : BOOL;
END_VAR
VAR
	R_TRIG_Trigger : R_TRIG;
	timer : TON;
	step : DINT;
	repeatCnt : USINT;
END_VAR
__IMPLEMENTATION__
CASE step OF

	0:
		R_TRIG_Trigger(CLK:=trigger,Q=>);
		IF R_TRIG_Trigger.Q THEN
			repeatCnt := 0;
			step := 10;
		END_IF
		
	10:
		out := TRUE;
		timer(IN:=TRUE,PT:=T#2S);
		IF timer.Q THEN
			timer(IN:=FALSE,PT:=T#0S);
			repeatCnt := repeatCnt+1;
			step := 20;
		END_IF
		
	20:
		out := FALSE;
		timer(IN:=TRUE,PT:=T#1s);
		IF timer.Q THEN
			timer(IN:=FALSE,PT:=T#0S);
			step := 30;
		END_IF
		
	30:
		IF repeatCnt >= repeatNum THEN
			repeatCnt := 0;
			step := 0;
		ELSE
			step := 10;
		END_IF

END_CASE
