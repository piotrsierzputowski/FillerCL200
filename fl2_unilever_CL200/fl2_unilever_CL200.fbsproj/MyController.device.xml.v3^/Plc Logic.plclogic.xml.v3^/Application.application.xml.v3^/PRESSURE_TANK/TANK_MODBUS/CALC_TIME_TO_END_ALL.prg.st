__METADATA__
{
  "v3Meta": {
    "objectGuid": "62608fe9-18c1-45c9-bad8-372784a53a14",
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
PROGRAM CALC_TIME_TO_END_ALL
VAR
	g_REAL_CzasCykluInit: REAL;
	g_REAL_ActCzasCyklu: REAL;
	g_REAL_ActToEnd_CzasCyklu: REAL;
	g_TIME_ActToEnd_CzasCyklu: TIME;
	g_DINT_Act_CzasCyklu: DINT;
	TON_PomiarCzasCykluN: TON;
END_VAR
VAR_INPUT
	START: BOOL;
	g_TIME_CzasCyklu: TIME;
END_VAR	
VAR_IN_OUT
	g_TIME_CzasCyklu_Act: TIME;
END_VAR
__IMPLEMENTATION__
IF START THEN
	TON_PomiarCzasCykluN(IN:= START, PT:= T#10H, Q=> , ET=> g_TIME_CzasCyklu_Act);	

	g_REAL_CzasCykluInit:= TIME_TO_REAL (g_TIME_CzasCyklu);
	g_REAL_ActCzasCyklu:= TIME_TO_REAL (g_TIME_CzasCyklu_Act);
	g_REAL_ActToEnd_CzasCyklu:= g_REAL_CzasCykluInit - g_REAL_ActCzasCyklu;
	g_TIME_ActToEnd_CzasCyklu:= REAL_TO_TIME (g_REAL_ActToEnd_CzasCyklu);
	g_DINT_Act_CzasCyklu:= TIME_TO_DINT (g_TIME_ActToEnd_CzasCyklu);
	IF (g_DINT_Act_CzasCyklu>=0) THEN
		g_TIME_CzasCyklu_Act:= DINT_TO_TIME (g_DINT_Act_CzasCyklu);
	ELSE
		g_TIME_CzasCyklu_Act:= T#0S;
	END_IF
ELSE
	g_TIME_CzasCyklu_Act:= T#0S;
	TON_PomiarCzasCykluN(IN:= FALSE, PT:= T#10H, Q=> , ET=> g_TIME_CzasCyklu_Act);
END_IF

