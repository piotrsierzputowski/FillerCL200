__METADATA__
{
  "v3Meta": {
    "objectGuid": "a4d64b9e-5341-4319-9d7f-9c902177f2ed",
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
	100, 200:	
		//Trigger cleanup
		xCmdDisconnect := FALSE;
		xConnectDone := FALSE;
			
		//Trigger node realease handle list
		FB_UaNodeReleaseHandleList.Execute := TRUE; 	

		iState := 210;					
	
	210:
		// Wait for node relese handle list done
		IF NOT FB_UaNodeReleaseHandleList.Busy THEN
			IF FB_UaNodeReleaseHandleList.Done OR xProcessReset THEN	
				FOR uiIteration := 1 TO MIN(FB_UaNodeReleaseHandleList.NodeHdlCount, SE_OPC.GPL.MAX_ELEMENTS_NODELIST) DO
					aetReleaseHandleErrorIDs[uiIteration] := FB_UaNodeReleaseHandleList.NodeErrorIDs[uiIteration];		
				END_FOR 
	
				FB_UaNodeReleaseHandleList.Execute := FALSE;
					
				//Trigger disconnect
				FB_UaDisconnect.Execute:= TRUE;
				
				iState := 230;
			ELSIF FB_UaNodeReleaseHandleList.Error THEN	
				iState := 999;	
				
				error.xNodeReleaseHandleListFBError := TRUE;
				etConnectDisconnectResult := FB_UaNodeReleaseHandleList.ErrorID;
			END_IF
		END_IF
	230:
		// Wait for disconnect done
		IF NOT FB_UaDisconnect.Busy THEN
			IF FB_UaDisconnect.Done OR xProcessReset  THEN
				FB_UaDisconnect.Execute:= FALSE;	
				FB_UaConnect.Execute := FALSE;	
				xProcessReset := FALSE;
				
				Reset();
				adwNodeHdls := adwNodeHdlsDefault;	
		
				//Cleanup process successfully completed
				xDisconnectDone := TRUE;						
				iState := 0;
			ELSIF FB_UaDisconnect.Error THEN
				iState := 999;	
				
				error.xDisconnectFBError := TRUE;
				etConnectDisconnectResult := FB_UaDisconnect.ErrorID;
			END_IF	
		END_IF	
END_CASE
