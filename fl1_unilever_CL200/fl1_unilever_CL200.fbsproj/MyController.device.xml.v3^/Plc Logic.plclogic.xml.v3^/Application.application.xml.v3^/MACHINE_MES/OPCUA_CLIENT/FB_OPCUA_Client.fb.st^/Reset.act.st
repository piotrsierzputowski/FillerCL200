__METADATA__
{
  "v3Meta": {
    "objectGuid": "b45c397d-1e5a-4bd6-8774-4538f7b30040",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
//Reset internal flags
xTriggerRead := FALSE;
xTriggerWrite := FALSE;
xTriggerGetStatus := FALSE;
xTriggerSubscribe := FALSE;
xTriggerUnsubscribe := FALSE;
xTriggerOperate := FALSE;
xTriggerProcessed := FALSE;

error.xConnectFBError := FALSE;
error.xDisconnectFBError := FALSE;
error.xNamespaceGetIndexListFBError := FALSE;
error.xConnectionGetStatusFBError := FALSE;
error.xNodeGetHandleListFBError := FALSE;
error.xNodeReleaseHandleListFBError := FALSE;
error.xReadListFBError := FALSE;
error.xWriteListFBError := FALSE;
error.xSubscribeFBError := FALSE;
error.xUnsubscribeFBError := FALSE;
error.xMonitoredItemAddListFBError := FALSE;
error.xMonitoredItemRemoveListFBError := FALSE;
error.xOperateProcessedFBError := FALSE;

error.xNamespaceGetIndexError := FALSE;
error.xNodeGetHandleError := FALSE;
error.xReadListError := FALSE;
error.xWriteListError := FALSE;
error.xOperateError := FALSE;
error.xMonitoredItemAddListError := FALSE;
error.xMonitoredItemRemoveListError := FALSE;

FB_UaConnect.Execute := FALSE;
FB_UaDisconnect.Execute := FALSE;
FB_UaNamespaceGetIndexList.Execute := FALSE;
FB_UaNodeGetInformation.Execute := FALSE;
FB_UaConnectionGetStatus.Execute := FALSE;
FB_UaNodeGetHandleList.Execute := FALSE;
FB_UaNodeReleaseHandleList.Execute := FALSE;
FB_UaReadList.Execute := FALSE;
FB_UaWriteList.Execute := FALSE;
FB_UaSubscriptionCreate.Execute := FALSE;
FB_UaSubscriptionDelete.Execute := FALSE;
FB_UaMonitoredItemAddList.Execute := FALSE;
FB_UaMonitoredItemOperateList.Execute := FALSE;
FB_UaMonitoredItemRemoveList.Execute := FALSE;

etConnectDisconnectResult := SE_Opc.ET_Result.OpcUa_Good;	
etSubscribeResult := SE_Opc.ET_Result.OpcUa_Good;
etReadResult := SE_Opc.ET_Result.OpcUa_Good;
etWriteResult := SE_Opc.ET_Result.OpcUa_Good;
etGetStatusResult  := SE_Opc.ET_Result.OpcUa_Good;

stConnectionStatus := stConnectionStatusDefault;	
etServerState := etServerStateDefault;		
byServiceLevel := byServiceLevelDefault;	

xPublished := FALSE;
	
aetNamespaceErrorIds := aetNamespaceErrorIdsDefault;			
aetGetNodeHandleErrorIDs := aetGetNodeHandleErrorIDsDefault;	
aetReadErrorIDs := aetReadErrorIDsDefault;
aetWriteErrorIDs := aetWriteErrorIDsDefault;				
aetReleaseHandleErrorIDs := aetReleaseHandleErrorIDsDefault;	
aetOperateErrorIDs := aetOperateErrorIDsDefault;
aetMonitoredItemAddListErrorIDs	:= aetMonitoredItemAddListErrorIDsDefault;
aetMonitoredItemRemoveListErrorIDs := aetMonitoredItemRemoveListErrorIDsDefault;

xReadDone:= FALSE;
xWriteDone:= FALSE;
xGetStatusDone:= FALSE;
xSubscribeDone:= FALSE;
xUnsubscribeDone:= FALSE;
xMonitoredItemAddListDone:= FALSE;
xMonitoredItemRemoveListDone:= FALSE;
xOperateProcessedDone:= FALSE;
xSubscribeDone := FALSE;
xUnsubscribeDone := FALSE;
xMonitoredItemAddListDone := FALSE;
xMonitoredItemRemoveListDone := FALSE;
