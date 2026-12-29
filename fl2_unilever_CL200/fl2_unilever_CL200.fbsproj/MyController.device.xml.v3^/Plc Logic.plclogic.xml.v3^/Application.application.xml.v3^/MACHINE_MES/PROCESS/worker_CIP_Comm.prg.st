__METADATA__
{
  "v3Meta": {
    "objectGuid": "a939bf0b-3ad7-4521-bb1a-81b3d995d008",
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
PROGRAM worker_CIP_Comm
(*
	Purpose     : FIL-50c: communication check with the CIP station (Filler_Integration.xlsx, signal Heartbeat).
	              Filler -> CIP: FillerProcessCom.Status.Heartbeat toggles every timHeartbeatOut; the other Status signals
	              are written here from CIP_Outputs and the machine state (FIL-55, also outside SIMULATION).
	              CIP -> filler: FillerProcessCom.Command is copied to CIP_Inputs (CIP_End, CIP_running = CIPInProgress,
	              CIP_Purge_ready, CIP_remaining_time, CIP_total_time) (FIL-55).
	              CIP -> filler: FillerProcessCom.Command.Heartbeat must change at least every timHeartbeatTimeout,
	              otherwise the communication is lost: CIP_CommOk = FALSE and all signals from the CIP station are zeroed
	              (FillerProcessCom.Command, CIP_Inputs, CIP_DrainValveOpen) - the cleaning waits (SELECT_STAGE) until
	              the communication returns or the operator stops it on HMI.
	              Runs after the source of the CIP signals: worker_MES_Sim in SIMULATION (filler is its own master),
	              the factory mapping worker with a CIP station (filler is a slave).
	Called from : POU_Medium
*)
VAR
	timHeartbeatTimeout		: TIME := T#5S;		// no change of the CIP heartbeat for this time -> communication lost
	timHeartbeatOut			: TIME := T#1S;		// toggle time of the filler heartbeat
	xHeartbeatInLast		: BOOL;
	TON_HeartbeatIn			: TON;
	TON_HeartbeatOut		: TON;
	stCommandZero			: FillerProcessComCommand;	// all zero, never written
	stCipInputsZero			: CIP_In;					// all zero, never written
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
// Filler -> CIP station
TON_HeartbeatOut(IN:= NOT TON_HeartbeatOut.Q, PT:= timHeartbeatOut);
IF TON_HeartbeatOut.Q THEN
	FillerProcessCom.Status.Heartbeat:= NOT FillerProcessCom.Status.Heartbeat;
END_IF
FillerProcessCom.Status.FillerReadyForCIP:= CIP_Outputs.CIP_ready;
FillerProcessCom.Status.FillerReadyForPig:= FillerProcessCom.Command.RequestToPig;
FillerProcessCom.Status.FillerReadyForProduct:= machine.tankVolume.state.outProductFeeding AND
												machine.vA_V1_MainInletValve.state.out AND machine.vA_V1_MainInletValve.state.outOK;
FillerProcessCom.Status.RunPermissive:= FillerProcessCom.Status.FillerReadyForProduct OR CIP_Outputs.CIP_ready;
FillerProcessCom.Status.RequestToPurgeToTote:= CIP_Outputs.CIP_purge_request;

(* ###################################################################################################################### *)
// CIP station -> filler
TON_HeartbeatIn(IN:= (FillerProcessCom.Command.Heartbeat = xHeartbeatInLast), PT:= timHeartbeatTimeout);
xHeartbeatInLast:= FillerProcessCom.Command.Heartbeat;
CIP_CommOk:= NOT TON_HeartbeatIn.Q;

IF NOT CIP_CommOk THEN
	FillerProcessCom.Command:= stCommandZero;
	CIP_Inputs:= stCipInputsZero;
	CIP_DrainValveOpen:= FALSE;
	xHeartbeatInLast:= FALSE;		// zeroed heartbeat is not a change
END_IF

// CIP_Inputs from the CIP station signals
CIP_Inputs.CIP_End:= FillerProcessCom.Command.CIP_End;
CIP_Inputs.CIP_running:= FillerProcessCom.Command.CIPInProgress;
CIP_Inputs.CIP_Purge_ready:= FillerProcessCom.Command.PurgeToToteFillerRequestAcknowledged;
CIP_Inputs.CIP_remaining_time:= FillerProcessCom.Command.TimeRemainingInCIP;
CIP_Inputs.CIP_total_time:= FillerProcessCom.Command.TotalCIPStageTime;

(* ###################################################################################################################### *)
