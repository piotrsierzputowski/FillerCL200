__METADATA__
{
  "v3Meta": {
    "objectGuid": "a4f1277a-0096-4827-bd68-30875014d055",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (NOT i_stParam.config) THEN
	RETURN;	
END_IF

IF  (q_stState.motTorque > i_stParam.maxTorque) THEN
			xCheckMotTorque:= TRUE;
		ELSE
			xCheckMotTorque:= FALSE;
		END_IF

TON_CheckTorque(IN:= xCheckMotTorque, PT:= T#2000MS, Q=> , ET=> );

IF i_stParam.maxTorque > 0 THEN
	IF (q_stState.motTorque > i_stParam.maxTorque) AND TON_CheckTorque.Q THEN
		stop ();
		q_stState.errTorque:= TRUE;
	END_IF
END_IF

IF q_stState.errTorque AND xAuxReset AND NOT q_stState.runing THEN 
	q_stState.errTorque:= FALSE;
END_IF
