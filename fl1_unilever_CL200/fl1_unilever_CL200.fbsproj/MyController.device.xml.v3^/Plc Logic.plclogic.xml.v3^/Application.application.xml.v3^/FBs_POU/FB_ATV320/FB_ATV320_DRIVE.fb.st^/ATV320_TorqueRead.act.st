__METADATA__
{
  "v3Meta": {
    "objectGuid": "93a932c1-de86-4429-8503-6df8ad2770a8",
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

//############## Read OTR ##############

fbReadSDO_OTR(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	ENABLE:= q_stState.can_OK AND NOT fbReadSDO_OTR.CONFIRM, 
	TIMEOUT:= , 
	CONFIRM=> , 
	ERROR=> , 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	CHANNEL:= , 
	INDEX:= 16#2002, 
	SUBINDEX:= 16#6,
	DATA:= ADR(arrayReadOTR), 
	DATALENGTH:= uiDataSize, 
	ERRORINFO=> );

stConvOTR.abValue := arrayReadOTR ; 

IF q_stState.runing THEN 
	q_stState.motTorque := ABS(INT_TO_REAL(WORD_TO_INT(stConvOTR.rValue))/10.0);
ELSE
	q_stState.motTorque := 0.0;
END_IF
