__METADATA__
{
  "v3Meta": {
    "objectGuid": "75bc077f-bef4-4e9e-a569-9377e90d3f28",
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

IF q_stState.runing THEN 
	q_stState.motCurrent := UINT_TO_REAL(i_uiCurrentRawValue)/10.0;
ELSE
	q_stState.motCurrent := 0.0;
END_IF
