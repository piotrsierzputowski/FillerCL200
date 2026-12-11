__METADATA__
{
  "v3Meta": {
    "objectGuid": "481deb08-7036-4bc8-9188-6ae087a88436",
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
METHOD ConfigWriteList
__IMPLEMENTATION__
IF (numVarToWrite>0) THEN
	FB_UaWriteList.NodeHdlCount := numVarToWrite;
ELSE
	FB_UaWriteList.NodeHdlCount := 0;
END_IF

IF (FB_UaWriteList.NodeHdlCount>0) THEN
	FOR i:=1 TO numVarToWrite DO
		FB_UAWriteList.NodeHdls[i] := adwNodeHdls[numVarToRead+i];
		IF varWrite[i].varType=VAR_BOOL THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeBoolean;
		ELSIF varWrite[i].varType=VAR_INT THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeInt16;
		ELSIF varWrite[i].varType=VAR_DINT THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeInt32;
		ELSIF varWrite[i].varType=VAR_REAL THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeFloat;
		ELSIF varWrite[i].varType=VAR_STRING THEN	
			astVariables[i].etNodeDataType := SE_Opc.ET_VarType.UATypeString;
		END_IF
		astVariables[i].pbyBuffer := varWrite[i].varAdr;
		astVariables[i].udiBufferSize := varWrite[i].varSize;
	END_FOR
END_IF
