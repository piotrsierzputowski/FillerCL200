__METADATA__
{
  "v3Meta": {
    "objectGuid": "f3bc67d3-8a75-444d-9873-1b75b2babd14",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
CASE iState OF
	0:
		//Idle
		IF xCmdConnect THEN
			//Trigger prepare
			xCmdConnect := FALSE;
			xDisconnectDone := FALSE;	
			
			//Configure connect process
			ConfigConnect();
			
			//Trigger Connect
			FB_UaConnect.Execute:= TRUE; 
		
			iState := 10;
		END_IF

	10:
		//Connecting
		IF FB_UaConnect.Done THEN	   
			//Configure namespace get index list process		
			ConfigNamespaceGetIndexList();
		
			//Trigger get namespace index list
			FB_UaNamespaceGetIndexList.Execute:= TRUE; 
										
			iState := 20;	
		ELSIF FB_UaConnect.Error THEN
			iState := 999;		

			error.xConnectFBError := TRUE;
			etConnectDisconnectResult := FB_UaConnect.ErrorID;					
		END_IF
		
	20:
		//Wait for get namespace index done
		IF FB_UaNamespaceGetIndexList.Done THEN
			FOR uiIteration := 1 TO MIN(FB_UaNamespaceGetIndexList.NamespaceUrisCount, SE_OPC.GPL.MAX_ELEMENTS_NAMESPACES) DO
				auiNamespaceIndexes[uiIteration] := FB_UaNamespaceGetIndexList.NamespaceIndexes[uiIteration];
				aetNamespaceErrorIds[uiIteration] := FB_UaNamespaceGetIndexList.ErrorIDs[uiIteration];
				error.xNamespaceGetIndexError S= FB_UaNamespaceGetIndexList.ErrorIDs[uiIteration] <> SE_OPC.ET_Result.OpcUa_Good;
			END_FOR
									
			FB_UaNamespaceGetIndexList.Execute := FALSE;
			
			////Configure node get handle list process
			ConfigNodeGetHandleList();
					
			//Trigger node get handle list
			FB_UaNodeGetHandleList.Execute := TRUE;
											
			iState := 30;
		ELSIF FB_UaNamespaceGetIndexList.Error THEN
			iState := 999;			

			error.xNamespaceGetIndexListFBError := TRUE;
			etConnectDisconnectResult := FB_UaNamespaceGetIndexList.ErrorIDs[1];				
		END_IF
	
	30:	
		//Wait for get node get handle list done
		IF FB_UaNodeGetHandleList.Done THEN
			FOR uiIteration := 1 TO MIN(FB_UaNodeGetHandleList.NodeIDCount, SE_OPC.GPL.MAX_ELEMENTS_NODELIST) DO
				adwNodeHdls[uiIteration] := FB_UaNodeGetHandleList.NodeHdls[uiIteration];
				aetGetNodeHandleErrorIDs[uiIteration] := FB_UaNodeGetHandleList.NodeErrorIDs[uiIteration];
				error.xNodeGetHandleError S=  FB_UaNodeGetHandleList.NodeErrorIDs[uiIteration] <> SE_OPC.ET_Result.OpcUa_Good;
				
				//Configure Release handle list corresponding to Get handle list configuration
				FB_UaNodeReleaseHandleList.NodeHdls[uiIteration] := adwNodeHdls[uiIteration];
			END_FOR
	
			//Configure Release handle list corresponding to Get handle list configuration
			FB_UaNodeReleaseHandleList.NodeHdlCount 	:= FB_UaNodeGetHandleList.NodeIDCount;
			
			FB_UaNodeGetHandleList.Execute := FALSE;
			
			//Prepare process successfully completed
			xConnectDone := TRUE;	
			iState := 100;
		ELSIF FB_UaNodeGetHandleList.Error THEN
			iState := 999;	
			
			error.xNodeGetHandleListFBError := TRUE;
			etConnectDisconnectResult := FB_UaNodeGetHandleList.ErrorID;
		END_IF	
END_CASE
