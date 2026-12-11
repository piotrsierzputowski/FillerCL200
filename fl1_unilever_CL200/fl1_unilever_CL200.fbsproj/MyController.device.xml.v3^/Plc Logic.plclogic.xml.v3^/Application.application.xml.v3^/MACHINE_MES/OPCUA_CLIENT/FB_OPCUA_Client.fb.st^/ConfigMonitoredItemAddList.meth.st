__METADATA__
{
  "v3Meta": {
    "objectGuid": "b8082b7e-875a-4d36-be50-b54d25dac48f",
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
METHOD ConfigMonitoredItemAddList
VAR
END_VAR
__IMPLEMENTATION__
//Configure function block UA_MonitoredItemAddList

//Number of nodes to subscribe
FB_UaMonitoredItemAddList.NodeHdlCount := 2;
FB_UaMonitoredItemAddList.SyncMode := etMonitoringSyncMode;


//Node description  
//fbUaMonitoredItemAddList.NodeHdls[1] 			:= adwNodeHdls[5];
//astSubVariables[1].Values[1].etNodeDataType		:= SE_Opc.ET_VarType.UATypeIECSymbol;
//astSubVariables[1].Values[1].pbyBuffer			:= ADR(sSymbolReadSetVelocity);
//astSubVariables[1].Values[1].udiBufferSize		:= SIZEOF(sSymbolReadSetVelocity);
//astMonitoringParameters[1].SamplingTime			:= T#1S;
	                                                								
//fbUaMonitoredItemAddList.NodeHdls[2] 			:= adwNodeHdls[3];	
//astSubVariables[2].Values[1].etNodeDataType		:= SE_Opc.ET_VarType.UATypeIECSymbol;
//astSubVariables[2].Values[1].pbyBuffer			:= ADR(sSymbolReadVelocity);
//astSubVariables[2].Values[1].udiBufferSize		:= SIZEOF(sSymbolReadVelocity);
//astMonitoringParameters[2].SamplingTime			:= T#1S;
                                                  								
