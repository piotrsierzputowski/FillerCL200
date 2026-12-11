__METADATA__
{
  "v3Meta": {
    "objectGuid": "660ccc3f-e63b-401d-872e-5ca147be5747",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION_BLOCK FB_OPCUA_Client
VAR_INPUT
	//Inputs
	enable : BOOL;
	serverPLC_IPAdr : STRING(15);
	serverPLC_Type : USINT;
	userIdentityTokenType : USINT;
	checkServerCertificate : BOOL;
	login : STRING(15);
	password : STRING(15);
	varRead : ARRAY[1..101] OF Config;
	varWrite : ARRAY[1..101] OF Config;
	numVarToRead : UINT;
	numVarToWrite : UINT;
	readCyclicInterval: DINT;
	writeCyclicInterval: DINT;
END_VAR
VAR_IN_OUT
	
END_VAR
VAR_OUTPUT
	//Outputs
	opcUaError : BOOL;
	xConnectDone: BOOL;
	xDisconnectDone: BOOL;
	xReadDone: BOOL;
	xWriteDone: BOOL;
	xGetStatusDone: BOOL;
	xSubscribeDone: BOOL;
	xUnsubscribeDone: BOOL;
	xMonitoredItemAddListDone: BOOL;
	xMonitoredItemRemoveListDone: BOOL;
	xOperateProcessedDone: BOOL;
	
	etMonitoringSyncMode : SE_Opc.UAMonitoringSyncMode;
	
	stConnectionStatus : SE_Opc.UAConnectionStatus;
	etServerState : SE_Opc.UAServerState;
	byServiceLevel : BYTE; 
	
	xPublished : BOOL;
	
	auiNamespaceIndexes	: ARRAY [1..3] OF UINT;
	adwNodeHdls : ARRAY [1..202] OF DWORD;
	
	etConnectDisconnectResult : SE_Opc.ET_Result;
	etGetStatusResult : SE_Opc.ET_Result;
	etReadResult : SE_Opc.ET_Result;
	etWriteResult : SE_Opc.ET_Result;
	etSubscribeResult : SE_Opc.ET_Result;
END_VAR
VAR
	connectStep : DINT;
	TON_Connect : TON;
	TON_Disconnect : TON;
	TON_Timeout : TON;
	tReadCyclicInterval: TIME;
	tWriteCyclicInterval: TIME;
	error : Errors;
	i : UINT;
	tGetStatusCyclicInterval: TIME:=T#100MS;
	tOperateCyclicInterval: TIME:=T#100MS;
	//Process diagnostic
	aetNamespaceErrorIds : ARRAY [1..3] OF SE_Opc.ET_Result;
	aetGetNodeHandleErrorIDs : ARRAY [1..202] OF SE_Opc.ET_Result;
	aetReadErrorIDs	: ARRAY [1..101] OF SE_Opc.ET_Result;
	aetWriteErrorIDs : ARRAY [1..101] OF SE_Opc.ET_Result;
	aetReleaseHandleErrorIDs : ARRAY [1..202] OF SE_Opc.ET_Result;
	aetOperateErrorIDs	: ARRAY [1..2] OF SE_Opc.ET_Result;
	aetMonitoredItemAddListErrorIDs	: ARRAY [1..2] OF SE_Opc.ET_Result;
	aetMonitoredItemRemoveListErrorIDs	: ARRAY [1..2] OF SE_Opc.ET_Result;
	
	//Function block in-outputs
	astVariables : ARRAY [1..SE_OPC.GPL.MAX_ELEMENTS_NODELIST] OF SE_OPC.ST_Variable;
	tPublishingInterval: TIME;
	astSubVariables : ARRAY[1..SE_OPC.GPL.MAX_ELEMENTS_MONITORLIST] OF SE_OPC.UAMonitoredVariables;
	astMonitoringParameters : ARRAY[1..SE_OPC.GPL.MAX_ELEMENTS_MONITORLIST] OF SE_OPC.UAMonitoringParameter;
	axValuesChanged : ARRAY[1..SE_OPC.GPL.MAX_ELEMENTS_MONITORLIST] OF BOOL;
	auiMinLostValueCount : ARRAY[1..SE_OPC.GPL.MAX_ELEMENTS_MONITORLIST] OF UINT;
	
	//Function block instances
	FB_UaConnect: SE_OPC.UA_Connect;
	FB_UaDisconnect: SE_OPC.UA_Disconnect;
	FB_UaNamespaceGetIndexList: SE_OPC.UA_NamespaceGetIndexList;
	FB_UaNodeGetHandleList: SE_OPC.UA_NodeGetHandleList;
	FB_UaNodeReleaseHandleList: SE_OPC.UA_NodeReleaseHandleList;
	FB_UaNodeGetInformation: SE_OPC.UA_NodeGetInformation;
	FB_UaReadList: SE_OPC.UA_ReadList;
	FB_UaWriteList: SE_OPC.UA_WriteList;
	FB_UaConnectionGetStatus: SE_OPC.UA_ConnectionGetStatus;
	
	FB_UaSubscriptionCreate : SE_OPC.UA_SubscriptionCreate;
	FB_UaSubscriptionDelete : SE_OPC.UA_SubscriptionDelete;
	FB_UaMonitoredItemAddList : SE_OPC.UA_MonitoredItemAddList;
	FB_UaMonitoredItemRemoveList : SE_OPC.UA_MonitoredItemRemoveList;
	FB_UaSubscriptionProcessed : SE_OPC.UA_SubscriptionProcessed;
	FB_UaMonitoredItemOperateList : SE_OPC.UA_MonitoredItemOperateList;
	
	//Commands
	xCmdConnect: BOOL;
	xCmdDisconnect: BOOL;
	xCmdRead: BOOL;
	xCmdReadCyclically: BOOL;
	xCmdWrite: BOOL;
	xCmdWriteCyclically: BOOL;
	xCmdReset: BOOL;
	xProcessReset: BOOL;
	xCmdSubscribe : BOOL;
	xCmdUnsubscribe : BOOL;
	xCmdOperate : BOOL;
	xCmdOperateCyclically : BOOL;
	
	//Internal variables
	iState: INT;
	uiIteration : UINT;

	fbCmdReadOnce: R_TRIG;
	fbCmdWriteOnce: R_TRIG;
	fbCmdSubscribeOnce: R_TRIG;
	fbCmdUnsubscribeOnce: R_TRIG;
	fbCmdOperateOnce: R_TRIG;
	
	fbReadCyclicTrigger: TON;
	fbWriteCyclicTrigger: TON;
	fbGetStatusCyclicTrigger: TON;
	fbOperateCyclicTrigger: TON;
	fbProcessedCyclicTrigger: TON;
	
	xTriggerRead: BOOL;
	xTriggerWrite: BOOL;
	xTriggerGetStatus: BOOL;	
	xTriggerOperate: BOOL;
	xTriggerSubscribe: BOOL;
	xTriggerUnsubscribe: BOOL;
	xTriggerProcessed : BOOL;
	
	stConnectionStatusDefault : SE_Opc.UAConnectionStatus;
	etServerStateDefault : SE_Opc.UAServerState;
	byServiceLevelDefault : BYTE;     	
	aetNamespaceErrorIdsDefault	: ARRAY [1..3] OF SE_Opc.ET_Result;
	aetGetNodeHandleErrorIDsDefault: ARRAY [1..202] OF SE_Opc.ET_Result;
	aetReadErrorIDsDefault : ARRAY [1..101] OF SE_Opc.ET_Result;
	aetWriteErrorIDsDefault : ARRAY [1..101] OF SE_Opc.ET_Result;
	aetReleaseHandleErrorIDsDefault: ARRAY [1..202] OF SE_Opc.ET_Result;
	aetOperateErrorIDsDefault	: ARRAY [1..2] OF SE_Opc.ET_Result;
	aetMonitoredItemAddListErrorIDsDefault	: ARRAY [1..2] OF SE_Opc.ET_Result;
	aetMonitoredItemRemoveListErrorIDsDefault	: ARRAY [1..2] OF SE_Opc.ET_Result;
	auiNamespaceIndexesDefault : ARRAY [1..3] OF UINT;   
	adwNodeHdlsDefault: ARRAY [1..202] OF DWORD;

	UA_TranslatePathList_0: SE_OPC.UA_TranslatePathList;
	xExecute: BOOL;
	BrowsePath: ARRAY [1..SE_OPC.GPL.MAX_ELEMENTS_RELATIVEPATH] OF SE_OPC.UABrowsePath;
	BrowsePathCount: UINT;
END_VAR
__IMPLEMENTATION__
IF enable THEN
	ErrorCheck();
	StateMachine();
	FB_UaConnect();
	FB_UaDisconnect(ConnectionHdl := FB_UaConnect.ConnectionHdl);
	FB_UaNamespaceGetIndexList(ConnectionHdl := FB_UaConnect.ConnectionHdl);
	FB_UaNodeGetInformation(ConnectionHdl := FB_UaConnect.ConnectionHdl);
	FB_UaConnectionGetStatus(ConnectionHdl := FB_UaConnect.ConnectionHdl);
	FB_UaNodeGetHandleList(ConnectionHdl := FB_UaConnect.ConnectionHdl);
	FB_UaNodeReleaseHandleList(ConnectionHdl := FB_UaConnect.ConnectionHdl);
	FB_UaSubscriptionCreate(ConnectionHdl := FB_UaConnect.ConnectionHdl, PublishingInterval := tPublishingInterval);
	FB_UaReadList(ConnectionHdl := FB_UaConnect.ConnectionHdl, Variables := astVariables);
	FB_UaWriteList(ConnectionHdl := FB_UaConnect.ConnectionHdl, Variables := astVariables);
	FB_UaSubscriptionDelete(SubscriptionHdl := FB_UaSubscriptionCreate.SubscriptionHdl);
	FB_UaMonitoredItemAddList(SubscriptionHdl := FB_UaSubscriptionCreate.SubscriptionHdl, 
							Variables := astSubVariables, 
							MonitoringParameters := astMonitoringParameters,
							ValuesChanged := axValuesChanged,
							MinLostValueCount := auiMinLostValueCount);
	FB_UaMonitoredItemRemoveList(SubscriptionHdl := FB_UaSubscriptionCreate.SubscriptionHdl);
	FB_UaSubscriptionProcessed(SubscriptionHdl := FB_UaSubscriptionCreate.SubscriptionHdl);
	FB_UaMonitoredItemOperateList(SubscriptionHdl := FB_UaSubscriptionCreate.SubscriptionHdl);
	UA_TranslatePathList_0(Execute := xExecute,
						BrowsePathsCount := BrowsePathCount,
						BrowsePaths := BrowsePath);
	Connect();
ELSE
	FB_UaConnect(Execute := FALSE);
	FB_UaDisconnect(Execute := FALSE, ConnectionHdl := 0);
	FB_UaNamespaceGetIndexList(Execute := FALSE, ConnectionHdl := 0);
	FB_UaNodeGetInformation(Execute := FALSE, ConnectionHdl := 0);
	FB_UaConnectionGetStatus(Execute := FALSE, ConnectionHdl := 0);
	FB_UaNodeGetHandleList(Execute := FALSE, ConnectionHdl := 0);
	FB_UaNodeReleaseHandleList(Execute := FALSE, ConnectionHdl := 0);
	FB_UaSubscriptionCreate(Execute := FALSE, ConnectionHdl := 0, PublishingInterval := tPublishingInterval);
	FB_UaReadList(Execute := FALSE, ConnectionHdl := 0, Variables := astVariables);
	FB_UaWriteList(Execute := FALSE, ConnectionHdl := 0, Variables := astVariables);
	FB_UaSubscriptionDelete(Execute := FALSE, SubscriptionHdl := 0);
	FB_UaMonitoredItemAddList(Execute := FALSE, 
							SubscriptionHdl := 0, 
							Variables := astSubVariables, 
							MonitoringParameters := astMonitoringParameters,
							ValuesChanged := axValuesChanged,
							MinLostValueCount := auiMinLostValueCount);
	FB_UaMonitoredItemRemoveList(Execute := FALSE, SubscriptionHdl := 0);
	FB_UaSubscriptionProcessed(Execute := FALSE, SubscriptionHdl := 0);
	FB_UaMonitoredItemOperateList(Execute := FALSE, SubscriptionHdl := 0);
	UA_TranslatePathList_0(Execute := FALSE,
						BrowsePathsCount := BrowsePathCount,
						BrowsePaths := BrowsePath);
END_IF
