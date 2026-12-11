__METADATA__
{
  "v3Meta": {
    "objectGuid": "0a468c69-06ce-4594-860e-f6f6917d9763",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD TimerActingStateAutoComplete : BOOL
VAR_INPUT
	i_xStartTimer : BOOL;
END_VAR
VAR_OUTPUT
	q_xTimerDone : BOOL;	
END_VAR
__IMPLEMENTATION__
IF i_xStartTimer THEN
	fbTimerActingStateAutoComplete (IN := FALSE);
END_IF
fbTimerActingStateAutoComplete (IN := TRUE, PT := T#5S);
IF fbTimerActingStateAutoComplete.Q THEN
	q_xTimerDone := TRUE;
END_IF
