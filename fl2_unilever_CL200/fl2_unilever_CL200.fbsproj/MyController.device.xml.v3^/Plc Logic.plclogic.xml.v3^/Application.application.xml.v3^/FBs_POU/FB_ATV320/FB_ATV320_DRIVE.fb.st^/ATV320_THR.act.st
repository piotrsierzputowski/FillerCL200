__METADATA__
{
  "v3Meta": {
    "objectGuid": "4913aa43-6c6c-4e16-a1ae-ff6de4f30dac",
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

//############## Read THR ##############

fbReadSDO_THR(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	ENABLE:= q_stState.can_OK AND fbTP_THR_Interval.Q, 
	TIMEOUT:= , 
	CONFIRM=> , 
	ERROR=> , 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	CHANNEL:= , 
	INDEX:= 16#2042, 
	SUBINDEX:= 16#1F,
	DATA:= ADR(arrayReadTHR), 
	DATALENGTH:= uiDataSize, 
	ERRORINFO=> );

stConvTHR.abValue := arrayReadTHR ;
q_stState.THR := INT_TO_REAL(stConvTHR.rValue); 

fbTP_THR_Interval(IN:= NOT fbTP_THR_Interval.Q , 
	PT:= T#1S,);
	
