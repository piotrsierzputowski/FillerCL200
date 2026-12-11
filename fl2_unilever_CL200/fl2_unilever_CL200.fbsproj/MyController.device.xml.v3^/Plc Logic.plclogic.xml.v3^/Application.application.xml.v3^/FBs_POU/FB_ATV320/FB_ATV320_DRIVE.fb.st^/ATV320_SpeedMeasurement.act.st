__METADATA__
{
  "v3Meta": {
    "objectGuid": "be95e0c1-6d99-4482-8283-c02eac992570",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF q_stState.can_OK AND stConvNomMotSpeed.rValue <> 0  THEN
	iAuxSpeedHz := WORD_TO_INT(i_iActualSpeed) * 50 / WORD_TO_INT(stConvNomMotSpeed.rValue);
	q_stState.actualSpeed := INT_TO_REAL(iAuxSpeedHz);
ELSE
	q_stState.actualSpeed := 0.0;
END_IF;
