__METADATA__
{
  "v3Meta": {
    "objectGuid": "f5309523-e9e3-4b41-abe6-e2f52db94158",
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
PROGRAM worker_opcua_client_JeffersonCity
VAR
	i : DINT;
	BottleSorter : FB_OPCUA_Client;
	CapSorter : FB_OPCUA_Client;
	Outfeed : FB_OPCUA_Client;
	Multicarrier : FB_OPCUA_Client;
END_VAR
__IMPLEMENTATION__
BottleSorter.enable := TRUE;
BottleSorter.serverPLC_IPAdr := machine.lineConfig.BottleSorter_serverPLC_IPAdr;
BottleSorter.serverPLC_Type := LMC;
BottleSorter.userIdentityTokenType := USERNAME;
BottleSorter.checkServerCertificate := FALSE;
BottleSorter.login := 'plc';
BottleSorter.password := 'unilogo';
BottleSorter.numVarToRead := 56;
BottleSorter.numVarToWrite := 27;
BottleSorter.readCyclicInterval := 500;
BottleSorter.writeCyclicInterval := 1000;
BottleSorter();
BottleSorter_ReadData();
BottleSorter_WriteData();

CapSorter.enable := TRUE;
CapSorter.serverPLC_IPAdr := machine.lineConfig.CapSorter_serverPLC_IPAdr;
CapSorter.serverPLC_Type := LMC;
CapSorter.userIdentityTokenType := USERNAME;
CapSorter.checkServerCertificate := FALSE;
CapSorter.login := 'plc';
CapSorter.password := 'unilogo';
CapSorter.numVarToRead := 56;
CapSorter.numVarToWrite := 27;
CapSorter.readCyclicInterval := 500;
CapSorter.writeCyclicInterval := 1000;
CapSorter();
CapSorter_ReadData();
CapSorter_WriteData();

//Outfeed.enable := FALSE;
//Outfeed.serverPLC_IPAdr := '172.16.111.239';
//Outfeed.serverPLC_Type := M262;
//Outfeed.userIdentityTokenType := USERNAME;
//Outfeed.checkServerCertificate := FALSE;
//Outfeed.login := 'plc';
//Outfeed.password := 'unilogo';
//Outfeed.numVarToRead := 56;
//Outfeed.numVarToWrite := 27;
//Outfeed.readCyclicInterval := 500;
//Outfeed.writeCyclicInterval := 1000;
//Outfeed();
//Outfeed_ReadData();
//Outfeed_WriteData();

Multicarrier.enable := TRUE;
Multicarrier.serverPLC_IPAdr := machine.lineConfig.Multicarrier_serverPLC_IPAdr;
Multicarrier.serverPLC_Type := LMC;
Multicarrier.userIdentityTokenType := USERNAME;
Multicarrier.checkServerCertificate := FALSE;
Multicarrier.login := 'plc';
Multicarrier.password := 'unilogo';
Multicarrier.numVarToRead := 56;
Multicarrier.numVarToWrite := 27;
Multicarrier.readCyclicInterval := 500;
Multicarrier.writeCyclicInterval := 1000;
Multicarrier();
Multicarrier_ReadData();
Multicarrier_WriteData();
