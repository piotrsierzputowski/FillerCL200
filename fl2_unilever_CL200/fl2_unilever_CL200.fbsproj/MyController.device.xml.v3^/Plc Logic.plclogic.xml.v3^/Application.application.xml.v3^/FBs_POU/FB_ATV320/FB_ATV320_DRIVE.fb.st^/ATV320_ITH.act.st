__METADATA__
{
  "v3Meta": {
    "objectGuid": "7dd83e7d-e830-48ea-90df-02b0a4464f11",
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

fbWriteSDO_ITH(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	ENABLE:= , 
	TIMEOUT:= , 
	CONFIRM=> , 
	ERROR=> , 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	CHANNEL:= , 
	INDEX:= , 
	SUBINDEX:= , 
	MODE:= , 
	DATA:= , 
	DATALENGTH:= , 
	ERRORINFO=> );
	
CASE distep_WriteIth OF

0:
IF i_stSter.enable AND q_stState.can_OK AND xWriteITH THEN
	distep_WriteIth:= 10;
END_IF

10:
fbTON_WaitForWr(IN:= FALSE, PT:= , Q=> , ET=> );
fbWriteSDO_ITH.INDEX:= 16#2042;
fbWriteSDO_ITH.SUBINDEX:= 16#17;
fbWriteSDO_ITH.DATALENGTH:= 2;
arrayWrite[0] := DINT_TO_BYTE(SHR(REAL_TO_DINT (i_stParam.currentITH * 10),0));
arrayWrite[1] := DINT_TO_BYTE(SHR(REAL_TO_DINT (i_stParam.currentITH * 10),8));
fbWriteSDO_ITH.DATA:= ADR(arrayWrite);
distep_WriteIth:= 20;

20:
fbTON_WaitForWr(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
fbWriteSDO_ITH.ENABLE:= TRUE;
IF fbWriteSDO_ITH.CONFIRM OR fbTON_WaitForWr.Q THEN
	distep_WriteIth:= 30;	
END_IF

30:
fbWriteSDO_ITH.ENABLE:= FALSE;
xWriteITH:= FALSE;
distep_WriteIth:= 0;

END_CASE



