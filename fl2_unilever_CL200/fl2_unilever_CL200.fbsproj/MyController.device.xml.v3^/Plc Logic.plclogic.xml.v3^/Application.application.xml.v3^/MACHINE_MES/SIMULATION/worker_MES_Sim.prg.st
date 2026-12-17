__METADATA__
{
  "v3Meta": {
    "objectGuid": "77928055-af92-415f-bf8e-9b9480584c24",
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
PROGRAM worker_MES_Sim
(*
	Purpose     : Simulates MES/process communication signals (tank level, speed, pigging, product ready, CIP destinations and valve settings).
	Called from : POU_Medium, worker_line_config
*)
VAR
	stepStage :INT;
	TON_SimCleaning :TON;
	TON_SimCleaningDelay :TON;

	// CIP station simulator (ProcessComSimulation_Signals), settings changed online
	tSimCipStageTimeMin	: TIME := T#3M;	// minimum time of one CIP stage
	rSimNozzleReserve	: REAL := 1.25;	// reserve for the nozzles cleaning: level waits, valve movement
	tSimCipStageTime	: TIME;			// time of one CIP stage, set at the stage start (filler splits it: connection / tank / nozzles)
	rSimNozzleCleanTime	: REAL;			// [s] whole nozzles cleaning from HMI: manifold sections + nozzles
	rSimNozzleShare		: REAL;			// [%] nozzles share of the CIP stage (100 - bypass - tank)
	iSimCipStages		: INT := 2;		// number of CIP stages (1..4)
	tSimCipStageGap		: TIME := T#5S;	// pause between CIP stages
	iSimCipStageAct		: INT;			// current CIP stage
	xSimHeartbeatLost	: BOOL;			// test: TRUE = the CIP station heartbeat stops (communication loss, worker_CIP_Comm)
	TON_SimHeartbeat	: TON;
	xSimHeartbeat		: BOOL;
	// CIP station state, written to FillerProcessCom.Command / CIP_Inputs every cycle (zeroed by worker_CIP_Comm on communication loss)
	xSimCipInProgress	: BOOL;
	diSimCipState		: DINT;
	diSimCipStage		: DINT;
	diSimStageTotal		: DINT;			// [s]
	diSimTimeRemaining	: DINT;			// [s]
	xSimCipEnd			: BOOL;
END_VAR
__IMPLEMENTATION__
ProcessComSimulation_Signals();
