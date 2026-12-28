__METADATA__
{
  "v3Meta": {
    "objectGuid": "8a3e28cc-1b86-4a14-82b8-8f919e161ae5",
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
// Digital twin: Multicarrier model. The simulator has no MC, so with twin_xSimMC the MC inputs read from EtherNet/IP
// (work_ethIP_mc_in) are replaced here: watchdog toggles, and the station handshake runs as the MC would do it -
// Start[0] -> filler Done[0] -> +Start[1] -> Done[1] -> +Start[2] -> Done[2] -> all starts cleared, batch transport
// (twin_tMcTransport, only after xSafeToMoveCarriers from the filler), next batch. Each time Start[0] drops, the next carriers come: ETH_PackMLToFl_FirstCarrierNr /
// LastCarrierNr move on by twin_iMcBatch carriers (numbers 1..twin_iMcCarriers, wrapping) - MOTIONS_DOSING starts the
// filler only when both numbers changed. Runs only with the MC interface on (machine.state.pickPlaceMCInterface) and the
// machine active. PackML state of the MC: Execute while the model runs, so the filler is not Suspended
// (machine.state.suspendCondition). Called from work_ethIP_mc_io after work_ethIP_mc_in.
PROGRAM worker_twinMC
VAR
	iStep			: INT;
	tonWd			: TON;
	tonTransport	: TON;
	xWd				: BOOL;
	xStart0Old		: BOOL;
	iFirst			: INT;
	iLast			: INT;
END_VAR
__IMPLEMENTATION__
IF NOT twin_xSimMC THEN
	iStep:= 0;
	xStart0Old:= FALSE;
	RETURN;
END_IF

// watchdog: toggles every 100 ms (FB_WATCHDOG checks for a change)
tonWd(IN:= NOT tonWd.Q, PT:= T#100MS);
IF tonWd.Q THEN
	xWd:= NOT xWd;
END_IF
ETH_MCToFl.watchdog:= xWd;
ETH_MCToFl.transparentMode:= FALSE;
// PackML state of the MC (work_ethIP_mc_in does not write it while twin_xSimMC)
ETH_PackMLToFl_MCpackMLState.execute:= machine.state.pickPlaceMCInterface AND machine.state.active;

IF (NOT machine.state.pickPlaceMCInterface) OR (NOT machine.state.active) THEN
	iStep:= 0;
END_IF

CASE iStep OF
0:	// idle; the next batch comes when the filler is active with the MC interface on
	tonTransport(IN:= FALSE);
	IF machine.state.pickPlaceMCInterface AND machine.state.active THEN
		iStep:= 4;
	END_IF

4:	// the MC moves the carriers only with xSafeToMoveCarriers from the filler (centring open, nozzles up)
	tonTransport(IN:= FALSE);
	IF ETH_FLToMC_SDI_Out.xSafeToMoveCarriers THEN
		iStep:= 5;
	END_IF

5:	// batch transport: the filled batch leaves, the next one comes into the station
	tonTransport(IN:= TRUE, PT:= twin_tMcTransport);
	IF tonTransport.Q AND (NOT machine.filler_data_station.StationOut.Done[0]) THEN
		tonTransport(IN:= FALSE);
		iStep:= 10;
	END_IF

10:	IF machine.filler_data_station.StationOut.Done[0] THEN
		iStep:= 20;
	END_IF

20:	IF machine.filler_data_station.StationOut.Done[1] THEN
		iStep:= 30;
	END_IF

30:	IF machine.filler_data_station.StationOut.Done[2] THEN
		iStep:= 4;		// starts drop; the batch leaves once the filler gives xSafeToMoveCarriers
	END_IF
END_CASE

// starts written every cycle from the step; they add up (Start[0] stays on with Start[1], both with Start[2])
// and all drop together after Done[2], when the batch leaves
ETH_MCToFl_SDI_In.Start[0]:= (iStep >= 10);
ETH_MCToFl_SDI_In.Start[1]:= (iStep >= 20);
ETH_MCToFl_SDI_In.Start[2]:= (iStep >= 30);
// carrier numbers: next batch on each falling edge of Start[0] (also set once if still 0)
IF (xStart0Old AND NOT ETH_MCToFl_SDI_In.Start[0]) OR (iFirst <= 0) OR (iLast <= 0) THEN
	IF (iLast <= 0) OR (iLast >= twin_iMcCarriers) THEN
		iFirst:= 1;
	ELSE
		iFirst:= iLast + 1;
	END_IF
	iLast:= iFirst + MAX(twin_iMcBatch, 1) - 1;
	IF iLast > twin_iMcCarriers THEN
		iLast:= iLast - twin_iMcCarriers;
	END_IF
END_IF
xStart0Old:= ETH_MCToFl_SDI_In.Start[0];
ETH_PackMLToFl_FirstCarrierNr:= INT_TO_WORD(iFirst);
ETH_PackMLToFl_LastCarrierNr:= INT_TO_WORD(iLast);
twin_iMcStep:= iStep;
