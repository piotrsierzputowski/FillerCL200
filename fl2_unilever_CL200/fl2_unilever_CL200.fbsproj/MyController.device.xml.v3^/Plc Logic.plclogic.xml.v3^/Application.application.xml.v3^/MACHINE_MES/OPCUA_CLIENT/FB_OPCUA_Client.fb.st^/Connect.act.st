__METADATA__
{
  "v3Meta": {
    "objectGuid": "c0cb3d1c-30d8-47de-a494-00d5a6d79662",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF opcUaError OR iState=999 THEN
	xCmdReset := TRUE;
ELSE
	xCmdReset := FALSE;
END_IF

CASE connectStep OF

	0:	
		IF (NOT xConnectDone AND NOT xCmdConnect AND NOT opcUaError AND NOT error.xConnectFBError) OR
			(iState = 0) THEN
			connectStep := 10;
		END_IF
		IF (error.xConnectFBError OR error.xConnectionGetStatusFBError) OR (iState = 999) THEN
			connectStep := 50;
		END_IF
		
	10:
		xCmdDisconnect := FALSE;
		TON_Connect(IN:=TRUE, PT:=T#5S);
		IF TON_Connect.Q THEN
			TON_Connect(IN:=FALSE, PT:=T#0S);
			connectStep := 20;
		END_IF
		
	20:
		xCmdConnect := TRUE;
		TON_Timeout(IN:=TRUE, PT:=T#5S);
		IF (xConnectDone AND FB_UaConnectionGetStatus.ServerState=SE_OPC.UAServerState.UASS_Running) OR error.xConnectFBError OR TON_Timeout.Q THEN
			TON_Timeout(IN:=FALSE, PT:=T#0S);
			xCmdConnect := FALSE;
			connectStep := 0;
		END_IF
		
	50:
		xCmdConnect := FALSE;
		TON_Disconnect(IN:=TRUE, PT:=T#5S);
		IF TON_Disconnect.Q THEN
			TON_Disconnect(IN:=FALSE, PT:=T#0S);
			connectStep := 60;
		END_IF
		
	60:
		xCmdDisconnect := TRUE;
		TON_Timeout(IN:=TRUE, PT:=T#5S);
		IF xDisconnectDone OR error.xDisconnectFBError OR TON_Timeout.Q THEN
			TON_Timeout(IN:=FALSE, PT:=T#0S);
			xCmdDisconnect := FALSE;
			connectStep := 0;
		END_IF

END_CASE
