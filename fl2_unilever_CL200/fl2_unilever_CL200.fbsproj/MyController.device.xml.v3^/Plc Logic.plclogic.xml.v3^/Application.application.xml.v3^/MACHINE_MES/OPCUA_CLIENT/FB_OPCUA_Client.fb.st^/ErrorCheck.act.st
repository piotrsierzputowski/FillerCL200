__METADATA__
{
  "v3Meta": {
    "objectGuid": "93aa246c-1604-4d6b-96f4-75c8f2af0d1f",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (error.xConnectFBError=TRUE) OR 
	(error.xConnectionGetStatusFBError=TRUE) OR
	(error.xDisconnectFBError=TRUE) OR
	(error.xMonitoredItemAddListError=TRUE) OR
	(error.xMonitoredItemAddListFBError=TRUE) OR
	(error.xMonitoredItemRemoveListError=TRUE) OR
	(error.xMonitoredItemRemoveListFBError=TRUE) OR
	(error.xNamespaceGetIndexError=TRUE) OR
	(error.xNamespaceGetIndexListFBError=TRUE) OR
	(error.xNodeGetHandleError=TRUE) OR
	(error.xNodeGetHandleListFBError=TRUE) OR
	(error.xNodeReleaseHandleListFBError=TRUE) OR
	(error.xOperateError=TRUE) OR
	(error.xOperateProcessedFBError=TRUE) OR
	(error.xReadListError=TRUE) OR
	(error.xReadListFBError=TRUE) OR
	(error.xSubscribeFBError=TRUE) OR
	(error.xUnsubscribeFBError=TRUE) OR
	(error.xWriteListError=TRUE) OR
	(error.xWriteListFBError=TRUE) THEN
	opcUaError := TRUE;
ELSE
	opcUaError := FALSE;	
END_IF
