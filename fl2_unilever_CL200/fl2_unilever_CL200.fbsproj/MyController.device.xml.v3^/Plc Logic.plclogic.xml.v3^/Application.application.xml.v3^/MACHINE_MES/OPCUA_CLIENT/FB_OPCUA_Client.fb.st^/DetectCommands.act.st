__METADATA__
{
  "v3Meta": {
    "objectGuid": "7591b5f7-b702-4c86-9b30-f600f8c26d3f",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
//Detect commands to execute
IF FB_UaConnect.Done THEN
	IF numVarToRead > 0 THEN
		xCmdReadCyclically := TRUE;
	END_IF
	IF numVarToWrite > 0 THEN
		xCmdWriteCyclically := TRUE;
	END_IF
END_IF
IF FB_UaDisconnect.Done THEN
	xCmdReadCyclically := FALSE;
	xCmdWriteCyclically := FALSE;
END_IF


//SubscriptionOperate
IF fbCmdOperateOnce.Q  OR fbOperateCyclicTrigger.Q THEN
	xTriggerOperate := TRUE;
END_IF
//Subscribe
IF fbCmdSubscribeOnce.Q THEN
	xTriggerSubscribe := TRUE;
END_IF
//Unsubscribe
IF fbCmdUnsubscribeOnce.Q THEN
	xTriggerUnsubscribe := TRUE;
END_IF
//GetStatus
IF fbGetStatusCyclicTrigger.Q THEN
	xTriggerGetStatus := TRUE;
END_IF
//WriteList
IF fbCmdWriteOnce.Q  OR fbWriteCyclicTrigger.Q THEN
	xTriggerWrite := TRUE;
END_IF
//ReadList
IF fbCmdReadOnce.Q OR fbReadCyclicTrigger.Q THEN
	xTriggerRead := TRUE;
END_IF
//SubscriptionProcessed
IF fbProcessedCyclicTrigger.Q THEN
	xTriggerProcessed := TRUE;
END_IF
