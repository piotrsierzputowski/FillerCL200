__METADATA__
{
  "v3Meta": {
    "objectGuid": "b3845305-f43f-40bf-b11f-b6f342b44249",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
//Execute detected commands in sequence by controlling state machine
//Read
IF iState < 110 AND xTriggerRead THEN
	iState := 110;
//Write
ELSIF iState < 120 AND xTriggerWrite THEN
	iState := 120;
//GetStatus
ELSIF iState < 130 AND xTriggerGetStatus THEN
	iState := 130;
//Unsubscribe
ELSIF iState < 140 AND xTriggerUnsubscribe  AND xSubscribeDone THEN
	iState := 140;
//Subscribe
ELSIF iState < 150 AND xTriggerSubscribe THEN
	iState := 150;
//Subscription Operate
ELSIF iState < 160 AND xTriggerOperate AND xSubscribeDone AND FB_UaMonitoredItemAddList.SyncMode = SE_OPC.UAMonitoringSyncMode.UAMS_ControllerSync THEN
	iState := 160;
//Subscription Processed
ELSIF iState < 170 AND xTriggerProcessed  AND xSubscribeDone AND FB_UaMonitoredItemAddList.SyncMode = SE_OPC.UAMonitoringSyncMode.UAMS_FwSync THEN
	iState := 170;
ELSE
	iState := 100;
END_IF
