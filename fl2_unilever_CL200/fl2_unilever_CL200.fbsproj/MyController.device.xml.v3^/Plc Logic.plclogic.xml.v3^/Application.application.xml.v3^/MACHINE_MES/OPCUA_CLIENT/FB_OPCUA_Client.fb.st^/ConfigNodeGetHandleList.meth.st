__METADATA__
{
  "v3Meta": {
    "objectGuid": "0caee40a-d46b-4e4a-af5f-82a82bf26717",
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
METHOD ConfigNodeGetHandleList
VAR CONSTANT
	
END_VAR
__IMPLEMENTATION__
FB_UaNodeGetHandleList.NodeIDCount := numVarToRead+numVarToWrite;

IF numVarToRead>0 THEN
	FOR i:=1 TO numVarToRead DO
		FB_UaNodeGetHandleList.NodeIDs[i].NamespaceIndex := auiNamespaceIndexes[1]; 
		FB_UaNodeGetHandleList.NodeIDs[i].IdentifierType := SE_Opc.UAIdentifierType.UAIT_String;
		FB_UaNodeGetHandleList.NodeIDs[i].Identifier := varRead[i].varIdentifier;
	END_FOR
END_IF

IF numVarToWrite>0 THEN
	FOR i:=1 TO numVarToWrite DO
		FB_UaNodeGetHandleList.NodeIDs[numVarToRead+i].NamespaceIndex := auiNamespaceIndexes[1]; 
		FB_UaNodeGetHandleList.NodeIDs[numVarToRead+i].IdentifierType := SE_Opc.UAIdentifierType.UAIT_String;
		FB_UaNodeGetHandleList.NodeIDs[numVarToRead+i].Identifier := varWrite[i].varIdentifier;
	END_FOR
END_IF
