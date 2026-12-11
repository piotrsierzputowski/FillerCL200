__METADATA__
{
  "v3Meta": {
    "objectGuid": "279104b4-6ba6-4b9f-9606-c47ccc140e5f",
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

//############## Read I2TM ##############

fbReadSDO_I2TM(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	ENABLE:= q_stState.can_OK AND fbTP_I2TM_Interval.Q, 
	TIMEOUT:= , 
	CONFIRM=> , 
	ERROR=> , 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	CHANNEL:= , 
	INDEX:= 16#2042, 
	SUBINDEX:= 16#23,
	DATA:= ADR(arrayReadI2tm), 
	DATALENGTH:= uiDataSize, 
	ERRORINFO=> );

stConvI2TM.abValue := arrayReadI2tm ;
q_stState.I2TM := INT_TO_REAL(stConvI2TM.rValue); 

fbTP_I2TM_Interval(IN:= NOT fbTP_I2TM_Interval.Q , 
	PT:= T#1S,);
	
