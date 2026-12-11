__METADATA__
{
  "v3Meta": {
    "objectGuid": "6c284e42-3020-4960-9487-9389342728cb",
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
PROGRAM worker_MES_Monterrey
VAR
	i : DINT;
	step_RW : DINT;
	parameter_P : DINT;
	parameter : ARRAY[1..100] OF ISATR880002_PMLdescriptor;
	r_Status_Read : TON;
	r_Cmd_Write : TON;
	xMulticarrierStoped	: BOOL;
END_VAR

__IMPLEMENTATION__
worker_opcua_client_Monterrey ();
worker_opcua_server();
FillerProcessComm_Signals_MRY();
FillerCIPComm_Signals_MRY();
packtagIn();
packtagOut();
readWriteParameter ();
blockedStarved();
