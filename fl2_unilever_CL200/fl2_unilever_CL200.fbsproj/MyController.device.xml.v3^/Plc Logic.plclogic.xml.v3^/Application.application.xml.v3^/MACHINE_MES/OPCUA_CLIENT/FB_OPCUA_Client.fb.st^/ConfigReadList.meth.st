__METADATA__
{
  "v3Meta": {
    "objectGuid": "6cc3bd75-08f6-4a1f-a999-d3a2b682fc05",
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
METHOD ConfigReadList
__IMPLEMENTATION__
IF numVarToRead>0 THEN
	FB_UaReadList.NodeHdlCount := numVarToRead;  
ELSE
	FB_UaReadList.NodeHdlCount := 0;  
END_IF
  
IF (FB_UaReadList.NodeHdlCount>0) THEN
	FOR i:=1 TO numVarToRead DO
		FB_UAReadList.NodeHdls[i] := adwNodeHdls[i];
		IF varRead[i].varType=VAR_BOOL THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeBoolean;
		ELSIF varRead[i].varType=VAR_INT THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeInt16;
		ELSIF varRead[i].varType=VAR_DINT THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeInt32;
		ELSIF varRead[i].varType=VAR_REAL THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeFloat;
		ELSIF varRead[i].varType=VAR_STRING THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeString;
		END_IF
		astVariables[i].pbyBuffer := varRead[i].varAdr;
		astVariables[i].udiBufferSize := varRead[i].varSize;
	END_FOR
END_IF
