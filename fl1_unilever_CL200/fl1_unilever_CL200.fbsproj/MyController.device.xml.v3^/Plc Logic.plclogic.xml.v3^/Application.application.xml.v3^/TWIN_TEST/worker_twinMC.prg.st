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
// Start[0] -> filler Done[0] -> Start[1] -> Done[1] -> Start[2] -> Done[2] -> starts cleared, batch transport
// (twin_tMcTransport), next batch. Runs only with the MC interface on (machine.state.pickPlaceMCInterface) and the
// machine active. Called from work_ethIP_mc_io after work_ethIP_mc_in.
PROGRAM worker_twinMC
VAR
	iStep			: INT;
	tonWd			: TON;
	tonTransport	: TON;
	xWd				: BOOL;
END_VAR
__IMPLEMENTATION__
IF NOT twin_xSimMC THEN
	iStep:= 0;
	RETURN;
END_IF

// watchdog: toggles every 100 ms (FB_WATCHDOG checks for a change)
tonWd(IN:= NOT tonWd.Q, PT:= T#100MS);
IF tonWd.Q THEN
	xWd:= NOT xWd;
END_IF
ETH_MCToFl.watchdog:= xWd;
ETH_MCToFl.transparentMode:= FALSE;

IF (NOT machine.state.pickPlaceMCInterface) OR (NOT machine.state.active) THEN
	iStep:= 0;
END_IF

CASE iStep OF
0:	// idle: no starts; the next batch comes when the filler is active with the MC interface on
	ETH_MCToFl_SDI_In.Start[0]:= FALSE;
	ETH_MCToFl_SDI_In.Start[1]:= FALSE;
	ETH_MCToFl_SDI_In.Start[2]:= FALSE;
	tonTransport(IN:= FALSE);
	IF machine.state.pickPlaceMCInterface AND machine.state.active THEN
		iStep:= 5;
	END_IF

5:	// batch transport into the station
	tonTransport(IN:= TRUE, PT:= twin_tMcTransport);
	IF tonTransport.Q AND (NOT machine.filler_data_station.StationOut.Done[0]) THEN
		tonTransport(IN:= FALSE);
		ETH_MCToFl_SDI_In.Start[0]:= TRUE;
		iStep:= 10;
	END_IF

10:	IF machine.filler_data_station.StationOut.Done[0] THEN
		ETH_MCToFl_SDI_In.Start[0]:= FALSE;
		ETH_MCToFl_SDI_In.Start[1]:= TRUE;
		iStep:= 20;
	END_IF

20:	IF machine.filler_data_station.StationOut.Done[1] THEN
		ETH_MCToFl_SDI_In.Start[1]:= FALSE;
		ETH_MCToFl_SDI_In.Start[2]:= TRUE;
		iStep:= 30;
	END_IF

30:	IF machine.filler_data_station.StationOut.Done[2] THEN
		ETH_MCToFl_SDI_In.Start[2]:= FALSE;
		iStep:= 5;		// batch leaves, the next one comes in
	END_IF
END_CASE
twin_iMcStep:= iStep;
