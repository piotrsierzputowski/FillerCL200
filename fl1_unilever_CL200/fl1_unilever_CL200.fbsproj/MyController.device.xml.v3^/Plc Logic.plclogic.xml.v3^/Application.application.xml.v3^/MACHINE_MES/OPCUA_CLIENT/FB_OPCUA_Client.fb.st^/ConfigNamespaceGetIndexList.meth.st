__METADATA__
{
  "v3Meta": {
    "objectGuid": "aaa49ed9-21f6-43b1-b0fe-83b6b0340e5c",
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
METHOD ConfigNamespaceGetIndexList
__IMPLEMENTATION__
//Configure function block UA_NamespaceGetIndexList
//Namespaces are used by OPC UA to create unique identifiers across different naming authorities defining OPC UA information models

//Number of namespaces 
FB_UaNamespaceGetIndexList.NamespaceUrisCount	:= 3;

//Namespaces (NamespaceUris are different on LMC and M262)
IF serverPLC_Type=LMC22 THEN         
	FB_UaNamespaceGetIndexList.NamespaceUris[1] := 'urn:SchneiderElectric:PacDrive:Application';
	FB_UaNamespaceGetIndexList.NamespaceUris[2] := 'http://opcfoundation.org/UA/';
	FB_UaNamespaceGetIndexList.NamespaceUris[3] := Standard.CONCAT(Standard.CONCAT('urn:', serverPLC_IPAdr), ':UnifiedAutomation:UaServerCpp');
ELSIF serverPLC_Type=LMC23 THEN
	FB_UaNamespaceGetIndexList.NamespaceUris[1]		:= 'urn:Schneider:LMC:App';
	FB_UaNamespaceGetIndexList.NamespaceUris[2]		:= 'http://opcfoundation.org/UA/';
	FB_UaNamespaceGetIndexList.NamespaceUris[3] := Standard.CONCAT(Standard.CONCAT('urn:', serverPLC_IPAdr), ':UnifiedAutomation:UaServerCpp');
ELSIF serverPLC_Type=M262 THEN
	FB_UaNamespaceGetIndexList.NamespaceUris[1] := 'urn:Schneider:M262:customprovider';
	FB_UaNamespaceGetIndexList.NamespaceUris[2] := 'http://opcfoundation.org/UA/';
	FB_UaNamespaceGetIndexList.NamespaceUris[3] := 'urn:Schneider:M262:Application';
END_IF

