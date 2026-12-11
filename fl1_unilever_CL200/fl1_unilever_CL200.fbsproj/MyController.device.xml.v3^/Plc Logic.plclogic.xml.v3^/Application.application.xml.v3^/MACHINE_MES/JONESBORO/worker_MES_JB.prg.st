__METADATA__
{
  "v3Meta": {
    "objectGuid": "44965189-fb7b-4c72-bb43-400c286ac0de",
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
PROGRAM worker_MES_JB
VAR
	idx		: INT;
	TON_Heartbeat : TON;
	TON_HeartbeatProcess : TON;
	CommOk : BOOL;
	CommProcessOk : BOOL;
	stepStage : DINT;
	TON_SimCleaning : TON;
	TON_SimCleaningDelay : TON;
	xMulticarrierStoped : BOOL;
	
	CIP_End_trg		: R_TRIG;
	CIP_END_TON		: TON;
	CIP_Flush_started : BOOL;
	CIP_or_Flush		: BOOL; // 1 - CIP started, 0 - Flash started
	TON_HeartbeatProcess_v2: TON;
	prevHandshakeConuter: DINT;
	CommProcessOk_v2: BOOL;
END_VAR

__IMPLEMENTATION__
MES_TagIn_JB();
Heartbeat_JB();
CurrentState_JB();
SignalHandshake_JB();
MES_TagOut_JB();

IF NOT machine.config.factorySim THEN
	FillerProcessCom_TagIn_JB();
END_IF
FillerProcessCom_TagOut_JB();
FillerProcessCom_Signals_JB();

worker_MES_HMI_JB();
xMulticarrierStoped:= ETH_PackMLToFl_MCpackMLState.aborted OR ETH_PackMLToFl_MCpackMLState.complete OR 
						ETH_PackMLToFl_MCpackMLState.idle OR ETH_PackMLToFl_MCpackMLState.stopped;
						
