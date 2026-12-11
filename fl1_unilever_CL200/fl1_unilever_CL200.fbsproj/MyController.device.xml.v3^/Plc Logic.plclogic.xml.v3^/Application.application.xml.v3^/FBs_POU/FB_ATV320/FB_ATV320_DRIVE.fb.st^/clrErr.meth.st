__METADATA__
{
  "v3Meta": {
    "objectGuid": "0a1c9f17-d968-4b9d-8f5c-d43ac0c0a518",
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
METHOD clrErr
VAR_INPUT
END_VAR
__IMPLEMENTATION__
CASE diStep OF
	0:
		xAuxReset := TRUE; 
		//xCanNodeReset := NOT q_stState.can_OK; 
		q_stState.errTorque:= FALSE;
		q_stState.errAxis:= FALSE;
		q_xAlarm := FALSE;
		xAuxCanErrorPresent := FALSE;
		q_wErrorID := 0;
		diStep := 100;
	100:
		xAuxReset := FALSE;
		diStep := 0;
END_CASE

