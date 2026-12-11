__METADATA__
{
  "v3Meta": {
    "objectGuid": "26720b5c-cf37-4fd5-8a12-a2fa32966efc",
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
METHOD ConfigConnect
VAR

END_VAR
__IMPLEMENTATION__
FB_UaConnect.ServerEndpointUrl := Standard.CONCAT(Standard.CONCAT('opc.tcp://', serverPLC_IPAdr), ':4840');
FB_Uaconnect.SessionConnectInfo.UserIdentityToken.UserIdentityTokenType := userIdentityTokenType;
FB_UaConnect.SessionConnectInfo.CheckServerCertificate := checkServerCertificate;
FB_Uaconnect.SessionConnectInfo.UserIdentityToken.TokenParam1 := login;
FB_Uaconnect.SessionConnectInfo.UserIdentityToken.TokenParam2 := password;
FB_Uaconnect.SessionConnectInfo.SecurityMsgMode:= SE_OPC.UASecurityMsgMode.UASMM_None;
FB_Uaconnect.SessionConnectInfo.SecurityPolicy:= SE_OPC.UASecurityPolicy.UASP_None;


IF readCyclicInterval>10 THEN
	tReadCyclicInterval := DINT_TO_TIME(readCyclicInterval);
ELSE
	tReadCyclicInterval := T#1S;
END_IF
IF writeCyclicInterval>10 THEN
	tWriteCyclicInterval := DINT_TO_TIME(writeCyclicInterval);
ELSE
	tWriteCyclicInterval := T#1S;
END_IF
