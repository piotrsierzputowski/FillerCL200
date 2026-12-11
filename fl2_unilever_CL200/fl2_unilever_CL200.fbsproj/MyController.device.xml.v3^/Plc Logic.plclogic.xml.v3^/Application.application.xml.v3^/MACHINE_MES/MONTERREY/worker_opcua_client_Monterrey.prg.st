__METADATA__
{
  "v3Meta": {
    "objectGuid": "62329e0c-d81c-4053-b2c9-9863021e0740",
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
PROGRAM worker_opcua_client_Monterrey
VAR
	BottleSorter : FB_OPCUA_Client;
	CapSorter : FB_OPCUA_Client;
	Outfeed : FB_OPCUA_Client;
	Multicarrier : FB_OPCUA_Client;
	result : SE_Opc.ET_Result;
END_VAR
__IMPLEMENTATION__
BottleSorter.enable := TRUE;
BottleSorter.serverPLC_IPAdr := machine.lineConfig.BottleSorter_serverPLC_IPAdr;
BottleSorter.serverPLC_Type := LMC22;
BottleSorter.userIdentityTokenType := USERNAME;
BottleSorter.checkServerCertificate := FALSE;
BottleSorter.login := 'plc';
BottleSorter.password := 'unilogo';
BottleSorter.numVarToRead := 85;
BottleSorter.numVarToWrite := 10;
BottleSorter.readCyclicInterval := 250;
BottleSorter.writeCyclicInterval := 250;
BottleSorter();
BottleSorter_ReadData();
BottleSorter_WriteData();
IF BottleSorter.etConnectDisconnectResult <> SE_OPC.ET_Result.OpcUa_Good THEN
	result := BottleSorter.etConnectDisconnectResult;
END_IF

CapSorter.enable := TRUE;
CapSorter.serverPLC_IPAdr := machine.lineConfig.CapSorter_serverPLC_IPAdr;
CapSorter.serverPLC_Type := LMC22;
CapSorter.userIdentityTokenType := USERNAME;
CapSorter.checkServerCertificate := FALSE;
CapSorter.login := 'plc';
CapSorter.password := 'unilogo';
CapSorter.numVarToRead := 82;
CapSorter.numVarToWrite := 10;
CapSorter.readCyclicInterval := 100;
CapSorter.writeCyclicInterval := 100;
CapSorter();
CapSorter_ReadData();
CapSorter_WriteData();

//Outfeed.enable := FALSE;
//Outfeed.serverPLC_IPAdr := machine.lineConfig.Outfeed_serverPLC_IPAdr;
//Outfeed.serverPLC_Type := M262;
//Outfeed.userIdentityTokenType := USERNAME;
//Outfeed.checkServerCertificate := FALSE;
//Outfeed.login := 'plc';
//Outfeed.password := 'unilogo';
//Outfeed.numVarToRead := 82;
//Outfeed.numVarToWrite := 10;
//Outfeed.readCyclicInterval := 100;
//Outfeed.writeCyclicInterval := 100;
//Outfeed();
//Outfeed_ReadData();
//Outfeed_WriteData();

Multicarrier.enable := TRUE;
Multicarrier.serverPLC_IPAdr := machine.lineConfig.Multicarrier_serverPLC_IPAdr;
Multicarrier.serverPLC_Type := LMC23;//LMC22;
Multicarrier.userIdentityTokenType := USERNAME;
Multicarrier.checkServerCertificate := FALSE;
Multicarrier.login := 'plc';
Multicarrier.password := 'unilogo';
Multicarrier.numVarToRead := 82;
Multicarrier.numVarToWrite := 10;
Multicarrier.readCyclicInterval := 100;
Multicarrier.writeCyclicInterval := 100;
Multicarrier();
Multicarrier_ReadData();
Multicarrier_WriteData();
