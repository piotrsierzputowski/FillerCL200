__METADATA__
{
  "v3Meta": {
    "objectGuid": "1b4582ee-bdec-4dbc-8403-bcc2f284fb6d",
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
PROGRAM worker_MES_JeffersonCity
VAR
	TON_Heartbeat : TON;
	TON_HeartbeatProcess : TON;
	CommOk : BOOL;
	CommProcessOk : BOOL;
	stepStage : DINT;
	TON_SimCleaning : TON;
	TON_SimCleaningDelay : TON;
END_VAR

__IMPLEMENTATION__
worker_opcua_client_JeffersonCity();
MES_TagIn();
Heartbeat();
CurrentState();
SignalHandshake();
MES_TagOut();

IF NOT machine.config.factorySim THEN
	FillerProcessCom_TagIn();
END_IF
FillerProcessCom_TagOut();
IF machine.config.factorySim THEN
	FillerProcessComSim_Signals();
ELSE
	FillerProcessCom_Signals();
END_IF

//worker_MES_HMI();
