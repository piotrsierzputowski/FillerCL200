__METADATA__
{
  "v3Meta": {
    "objectGuid": "3cb8866a-5788-4b35-b56b-53c6f79f0c3f",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
fbCmdReadOnce(CLK:= xCmdRead);
fbCmdWriteOnce(CLK:= xCmdWrite);
fbCmdSubscribeOnce(CLK:= xCmdSubscribe);
fbCmdOperateOnce(CLK:= xCmdOperate);
fbCmdUnsubscribeOnce(CLK:= xCmdUnsubscribe);

fbReadCyclicTrigger(IN:= xCmdReadCyclically AND NOT xTriggerRead, PT:=tReadCyclicInterval);
fbWriteCyclicTrigger(IN:= xCmdWriteCyclically AND NOT xTriggerWrite, PT:= tWriteCyclicInterval);
fbGetStatusCyclicTrigger(IN:= NOT xTriggerGetStatus, PT:= tGetStatusCyclicInterval);
fbOperateCyclicTrigger(IN:= xCmdOperateCyclically AND NOT xTriggerOperate, PT:= tOperateCyclicInterval);
fbProcessedCyclicTrigger(IN:= NOT xTriggerProcessed, PT:= tPublishingInterval);

DetectCommands();

CASE iState OF
	0..99:
		//Process to prepare the OPC UA connection including connecting, getting namespace indexes, and getting node handles.
		Prepare();
	
	100:	
		//Connected to OPC UA server
		IF xCmdDisconnect THEN
			//Trigger process to cleanup and disconnect
			Cleanup();
		ELSE 
			HandleDataExchangeCommands();
		END_IF
	
	110:
		//Execute read list		
		xTriggerRead := FALSE;
		
		//Configure read list process
		ConfigReadList();
		
		//Trigger read list
		FB_UaReadList.Execute:= TRUE;
		
		xReadDone:=	error.xReadListError := FALSE;
		
		iState := 115;
		
	115:
		//Wait for read list done
		IF FB_UaReadList.Done THEN	
			FOR uiIteration := 1 TO MIN(FB_UaReadList.NodeHdlCount, SE_OPC.GPL.MAX_ELEMENTS_NODELIST) DO	
				aetReadErrorIDs[uiIteration] := FB_UaReadList.NodeErrorIDs[uiIteration];
				error.xReadListError S= FB_UaReadList.NodeErrorIDs[uiIteration] <> SE_OPC.ET_Result.OpcUa_Good;
			END_FOR
			FB_UaReadList.Execute := FALSE;
			xReadDone:= TRUE;
			
			HandleDataExchangeCommands();
			
		ELSIF FB_UaReadList.Error THEN	
			iState := 999;
			
			error.xReadListFBError := TRUE;
			etReadResult := FB_UaReadList.ErrorID;
		END_IF	
		
	120:
		//Execute write list
		xTriggerWrite := FALSE;
			
		//Configure write list process
		ConfigWriteList();
		
		//Trigger write list
		FB_UaWriteList.Execute:= TRUE;
				
		xWriteDone:= error.xWriteListError := FALSE;
		
		iState := 125;
		
	125:
		//Wait for write list done
		IF FB_UaWriteList.Done THEN		
			FOR uiIteration := 1 TO MIN(FB_UaWriteList.NodeHdlCount, SE_OPC.GPL.MAX_ELEMENTS_NODELIST) DO	
				aetWriteErrorIDs[uiIteration] := FB_UaWriteList.NodeErrorIDs[uiIteration];
				error.xWriteListError S= FB_UaWriteList.NodeErrorIDs[uiIteration] <> SE_OPC.ET_Result.OpcUa_Good;
			END_FOR
			FB_UaWriteList.Execute := FALSE;
			xWriteDone:= TRUE;
			
			HandleDataExchangeCommands();
			
		ELSIF FB_UaWriteList.Error THEN	
			iState := 999;
			
			error.xWriteListFBError := TRUE;
			etWriteResult := FB_UaWriteList.ErrorID;
		END_IF	
	
	130:
		//Execute get connection status
		xTriggerGetStatus := FALSE;
		
		//Trigger connection get status
		FB_UaConnectionGetStatus.Execute:= TRUE;	
	
		xGetStatusDone:= FALSE;
		
		iState := 135;
	
	135:
		//Wait for get connection status done
		IF FB_UaConnectionGetStatus.Done THEN
			stConnectionStatus := FB_UaConnectionGetStatus.ConnectionStatus;
			etServerState := FB_UaConnectionGetStatus.ServerState;
			byServiceLevel := FB_UaConnectionGetStatus.ServiceLevel;
			FB_UaConnectionGetStatus.Execute:= FALSE;	
			xGetStatusDone:= TRUE;
			
			HandleDataExchangeCommands();			

		ELSIF FB_UaConnectionGetStatus.Error THEN
			iState := 999;
			
			error.xConnectionGetStatusFBError := TRUE;
			etGetStatusResult := FB_UaConnectionGetStatus.ErrorID;
		END_IF	
	
	140:
		//Execute monitored item remove list		
		xTriggerUnsubscribe := FALSE;
		FB_UaMonitoredItemRemoveList.MonitoredItemHdlCount := FB_UaMonitoredItemAddList.NodeHdlCount;
		FB_UaMonitoredItemRemoveList.MonitoredItemHdls := FB_UaMonitoredItemAddList.MonitoredItemHdls;
		
		//Trigger monitored item remove list
		FB_UaMonitoredItemRemoveList.Execute:= TRUE;
		
		xMonitoredItemAddListDone:= xSubscribeDone:= xUnsubscribeDone:= xMonitoredItemRemoveListDone:= xOperateProcessedDone := error.xMonitoredItemAddListError := error.xOperateError := FALSE;
		
		iState := 142;
	
	142:
		//Wait for monitored item remove list done
		IF FB_UaMonitoredItemRemoveList.Done THEN
			FOR uiIteration := 1 TO MIN(FB_UaMonitoredItemRemoveList.MonitoredItemHdlCount, SE_OPC.GPL.MAX_ELEMENTS_MONITORLIST) DO	
				aetMonitoredItemRemoveListErrorIDs[uiIteration] := FB_UaMonitoredItemRemoveList.NodeErrorIDs[uiIteration];
				error.xMonitoredItemRemoveListError S= FB_UaMonitoredItemRemoveList.NodeErrorIDs[uiIteration] <> SE_OPC.ET_Result.OpcUa_Good;
			END_FOR
			FB_UaMonitoredItemRemoveList.Execute:= FB_UaMonitoredItemAddList.Execute := FALSE;	
			
			//Trigger write list
			FB_UaSubscriptionDelete.Execute := TRUE;
			xMonitoredItemRemoveListDone := TRUE;
						
			iState := 144;
		ELSIF FB_UaMonitoredItemRemoveList.Error THEN
			iState := 999;
			
			error.xMonitoredItemRemoveListFBError := TRUE;
			etSubscribeResult := FB_UaMonitoredItemRemoveList.ErrorID;
		END_IF	
	
	144:
		//Wait for get monitored item remove list done
		IF FB_UaSubscriptionDelete.Done THEN
			FB_UaSubscriptionDelete.Execute := FB_UaSubscriptionCreate.Execute := FALSE;
			xUnsubscribeDone:= TRUE;
			
			HandleDataExchangeCommands();
			
		ELSIF FB_UaSubscriptionDelete.Error THEN
			iState := 999;
			
			error.xUnsubscribeFBError := TRUE;
			etSubscribeResult := FB_UaSubscriptionDelete.ErrorID;
		END_IF
	
	150:
		//Execute subscribe		
		xTriggerSubscribe := FALSE;
		
		//Configure subscribe process
		ConfigSubscribe();
		
		//Trigger subscrition create
		FB_UaSubscriptionCreate.Execute:= TRUE;
		
		xMonitoredItemAddListDone:= xSubscribeDone:= xUnsubscribeDone:= xMonitoredItemRemoveListDone := error.xMonitoredItemRemoveListError := FALSE;
		
		iState := 152;
	
	152:
		//Wait for get subscription done
		IF FB_UaSubscriptionCreate.Done THEN
			
			//Configure write list process
			ConfigMonitoredItemAddList();
		
			//Trigger monitored item add list
			FB_UaMonitoredItemAddList.Execute:= TRUE;
			xSubscribeDone:= TRUE;
			
			iState := 154;
		ELSIF FB_UaSubscriptionCreate.Error THEN
			iState := 999;
			
			error.xSubscribeFBError := TRUE;
			etSubscribeResult := FB_UaSubscriptionCreate.ErrorID;
		END_IF	
	
	154:
		//Wait for monitored item add list done
		IF FB_UaMonitoredItemAddList.Done THEN
			FOR uiIteration := 1 TO MIN(FB_UaMonitoredItemAddList.NodeHdlCount, SE_OPC.GPL.MAX_ELEMENTS_MONITORLIST) DO	
				aetMonitoredItemAddListErrorIDs[uiIteration] := FB_UaMonitoredItemAddList.NodeErrorIDs[uiIteration];
				error.xMonitoredItemAddListError S= FB_UaMonitoredItemAddList.NodeErrorIDs[uiIteration] <> SE_OPC.ET_Result.OpcUa_Good;
			END_FOR
			
			xMonitoredItemAddListDone := TRUE;
			
			HandleDataExchangeCommands();
			
		ELSIF FB_UaMonitoredItemAddList.Error THEN
			iState := 999;
			
			error.xMonitoredItemAddListFBError := TRUE;
			etSubscribeResult := FB_UaMonitoredItemAddList.ErrorID;
		END_IF
		
	160:
		//Execute subscription operate
		xTriggerOperate:= FALSE;
		FB_UaMonitoredItemOperateList.MonitoredItemHdlCount := FB_UaMonitoredItemAddList.NodeHdlCount;
		FB_UaMonitoredItemOperateList.MonitoredItemHdls := FB_UaMonitoredItemAddList.MonitoredItemHdls;
		
		//Trigger monitored item operate list
		FB_UaMonitoredItemOperateList.Execute:= TRUE;	
		xOperateProcessedDone := error.xOperateError := FALSE;
		
		iState := 165;
	
	165:
		//Wait for subscription operate done
		IF FB_UaMonitoredItemOperateList.Done THEN
			FOR uiIteration := 1 TO MIN(FB_UaMonitoredItemOperateList.MonitoredItemHdlCount, SE_OPC.GPL.MAX_ELEMENTS_MONITORLIST) DO	
				aetOperateErrorIDs[uiIteration] := FB_UaMonitoredItemOperateList.NodeErrorIDs[uiIteration];
				error.xOperateError S= FB_UaMonitoredItemOperateList.NodeErrorIDs[uiIteration] <> SE_OPC.ET_Result.OpcUa_Good;
			END_FOR
			
			FB_UaMonitoredItemOperateList.Execute:= FALSE;	
			xOperateProcessedDone := TRUE;
			
			HandleDataExchangeCommands();
			
		ELSIF FB_UaMonitoredItemOperateList.Error THEN
			iState := 999;
			
			error.xOperateProcessedFBError := TRUE;
			etSubscribeResult := FB_UaMonitoredItemOperateList.ErrorID;
		END_IF	
		
	170:
		//Execute subscription processed
		xTriggerProcessed := FALSE;
		
		//Trigger connection get status
		FB_UaSubscriptionProcessed.Execute:= TRUE;
		xOperateProcessedDone := error.xOperateError := FALSE;
		xPublished := FALSE;
		
		iState := 175;
	
	175:
		//Wait for get connection status done
		IF FB_UaSubscriptionProcessed.Done THEN
			xPublished := FB_UaSubscriptionProcessed.Published;	
		
			FB_UaSubscriptionProcessed.Execute:= FALSE;	
			xOperateProcessedDone := TRUE;
			
			HandleDataExchangeCommands();			

		ELSIF FB_UaConnectionGetStatus.Error THEN
			iState := 999;
			
			error.xOperateProcessedFBError := TRUE;
			etGetStatusResult := FB_UaConnectionGetStatus.ErrorID;
		END_IF	
	
	
	200..299:
		//Process to cleanup the OPC UA client including releasing node handles, and disconnecting from server.
		Cleanup();
			
	999:
		//Error	detected
		IF xCmdReset THEN
			xCmdReset := FALSE;
			xProcessReset := TRUE;
			//Reset internal flags
			Reset();
			
			//Trigger process to cleanup and disconnect
			iState := 200;
		END_IF
END_CASE
