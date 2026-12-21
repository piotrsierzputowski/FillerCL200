__METADATA__
{
  "v3Meta": {
    "objectGuid": "6b91f206-7b58-4fbe-af1a-e15b597a70e3",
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
FUNCTION_BLOCK FB_PLC_DOSING
VAR_INPUT
	enable						: BOOL;
	
	dryState					: BOOL;
	trayInSensor				: BOOL;
	extError					: BOOL;
	initStatus					: BOOL;
	param						: PLC_DOSING_PARAM;
END_VAR
VAR_IN_OUT
	tray						: FB_ACTUATOR;
	TankBuffer					: TANK;
	xSpillwayPressureDownTrig	: BOOL;
	plcNozzleDosing				: ARRAY [1..MAX_NR_NOZZLES] OF PLC_NOZZLE_DOSING;
	fl_ProductOk 				: ARRAY [ 1 .. 32 ] OF BOOL;
END_VAR
VAR_OUTPUT
	flowWork					: BOOL;
	flowDosing					: BOOL;
	state						: PLC_DOSING_STATE;
END_VAR
VAR
	xRunModule					: BOOL;
	xStartDosing				: BOOL;
	xStopDosing					: BOOL;
		
	distep_FB_Dosing			: DINT:= 0;
	timMaxTimeCycle				: TIME;
	TON_CycleTimeout			: TON;
	TON_StopNozzles				: TON;		// FIL-52: wait for the nozzles stopped after a cycle timeout
	xNozzlesStopped				: BOOL;		// FIL-52
	TON_CycleTimeMesurment		: TON;
	timDosingTime				: TIME;	
	
	xPaxDosing 					: BOOL;
	xInternalFlowNC				: BOOL;
	xInternalFlowWC				: BOOL;
	timSimDosingTime			: TIME;
	timSimFirstDose				: TIME;
	timSimTotalDose				: TIME;
	timSimEndDose				: TIME;
	TON_CycleTimeSimulate		: TON;
	TON_WaitForModule			: TON;
	aw: INT;
	
	flow_Rdy					: BOOL;
	flow_End					: BOOL;
	flow_NC						: BOOL;
	flow_WC						: BOOL;
	flow_All_WC					: BOOL;
	flow_All_Count_WC			: BOOL;
	flow_CycleON				: BOOL;

	distep_pulseCtrl			: DINT:= 0;
	TON_WaitForRstCnt			: TON;
	xRstPulseCnt				: BOOL;

	idxNozzle					: INT;
	
	dosingDone					: ARRAY [1..MAX_NR_NOZZLES] OF BOOL;
	idx							: INT;
	
	iNozzleWC_Count				: INT;
END_VAR


__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
work_state ();
work_pulse ();
(* ################################################################################################################# *)
(* ################################################################################################################# *)
flow_Rdy := TRUE;
flow_End := TRUE;
flow_CycleON := TRUE;
flow_WC := FALSE;
flow_NC := FALSE;
flow_All_Count_WC:= FALSE;
flow_All_WC := TRUE;
iNozzleWC_Count:= 0;

FOR idxNozzle:= 1 TO param.numberOfNozzles DO
	flow_Rdy := flow_Rdy AND (plcNozzleDosing[idxNozzle].state.flow_Rdy OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON));
	flow_End:= flow_End AND	(plcNozzleDosing[idxNozzle].state.done OR plcNozzleDosing[idxNozzle].state.doneNotOk OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON));
	flow_CycleON:= flow_CycleON AND (plcNozzleDosing[idxNozzle].state.inCycle OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON));
	flow_WC := flow_WC OR (plcNozzleDosing[idxNozzle].state.flowWC AND plcNozzleDosing[idxNozzle].param.nozzleON);
	flow_NC := flow_NC OR (plcNozzleDosing[idxNozzle].state.flowNC OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON));
	flow_All_WC := flow_All_WC AND (plcNozzleDosing[idxNozzle].state.flowWC OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON));
	IF (plcNozzleDosing[idxNozzle].state.flowWC OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON)) THEN
		iNozzleWC_Count:= iNozzleWC_Count + 1;	
	END_IF
END_FOR
	
FOR idx:= 1 TO param.numberOfNozzles DO
	IF plcNozzleDosing[idx].state.done THEN
		dosingDone[idx]:= 	TRUE;
	END_IF
END_FOR	
	
(* ################################################################################################################# *)
(* ################################################################################################################# *)
IF (iNozzleWC_Count > (param.numberOfNozzles/2)) THEN
	flow_All_Count_WC:= TRUE;
END_IF
IF param.dosingON THEN
	state.flowNC:= flow_NC;
	state.flowWC:= flow_All_WC OR flow_All_Count_WC;
ELSE
	state.flowNC:= xInternalFlowNC;
	state.flowWC:= xInternalFlowWC;
END_IF

(* ################################################################################################################# *)
state.flowLatchWC := TRUE;
FOR idxNozzle:= 1 TO param.numberOfNozzles DO
	state.flowLatchWC := state.flowLatchWC AND (plcNozzleDosing[idxNozzle].state.flowWC OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON));
END_FOR
// FIL-07: all active valves closed - valid only after the nozzles were started in this cycle (steps 230..1020)
state.allValvesClosed := param.dosingON AND (distep_FB_Dosing >= 230) AND (distep_FB_Dosing < 2000);
FOR idxNozzle:= 1 TO param.numberOfNozzles DO
	state.allValvesClosed := state.allValvesClosed AND (plcNozzleDosing[idxNozzle].state.valveClosed OR plcNozzleDosing[idxNozzle].state.doneNotOk OR NOT(plcNozzleDosing[idxNozzle].param.nozzleON));
END_FOR

state.distep_FB_Dosing:= distep_FB_Dosing;
(* ################################################################################################################# *)
(* ################################################################################################################# *)
IF xRunModule AND param.dosingON THEN
	flowWork:= TRUE;	
ELSE
	flowWork:= FALSE;
END_IF

(* ################################################################################################################# *)
timMaxTimeCycle:= REAL_TO_TIME (param.maxTimeCycle * 1000);

timSimDosingTime:= REAL_TO_TIME (param.simulateTimeCycle * 1000);
timSimFirstDose:= REAL_TO_TIME (param.simulateTimeCycle * 1000 * param.firstDose);
timSimTotalDose:= REAL_TO_TIME (param.simulateTimeCycle * 1000 * param.totalDose) - timSimFirstDose;
timSimEndDose:= timSimDosingTime - timSimFirstDose - timSimTotalDose;

(* ################################################################################################################# *)
TON_CycleTimeMesurment(IN:= state.inCycle, PT:= T#100S, Q=> , ET=> );

(* ################################################################################################################# *)
(* ################################################################################################################# *)
(* ################################################# *)
(* ################################################# *)
CASE distep_FB_Dosing OF

(* ################################################# *)
0: // Idle: on start request reset state, enable dosing module, go to 10
IF enable AND (NOT extError) AND xStartDosing THEN
	state.done:= FALSE;
	state.doneCycle:= FALSE;
	state.inCycle:= FALSE;
	state.runing:= TRUE;
	state.flowLatchWC:= FALSE;
	xInternalFlowNC:= FALSE;
	xInternalFlowWC:= FALSE;

	IF param.dosingON THEN
		FOR idx:= 1 TO param.numberOfNozzles DO
			fl_ProductOk[idx]:= FALSE;
		END_FOR
		xRunModule:= TRUE;
	ELSE
		FOR idx:= 1 TO param.numberOfNozzles DO
			fl_ProductOk[idx]:= TRUE;
		END_FOR
	END_IF
	distep_FB_Dosing:= 10;
ELSIF (NOT enable) THEN
	xRunModule:= FALSE;
END_IF

(* ################################################# *)
10: // Check product not dry (if dosing on), else dry error and go to 5000
IF (NOT dryState) OR (NOT param.dosingON) THEN
	distep_FB_Dosing:= 20;
ELSE
	state.err_DryState:= TRUE;
	distep_FB_Dosing:= 5000;
END_IF

(* ################################################# *)
20: // Enable module, reset module wait timer, go to 30
IF param.dosingON THEN
	xRunModule:= TRUE;
END_IF

TON_WaitForModule(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForModule.Q) THEN
	distep_FB_Dosing:= 30;	
END_IF

(* ################################################# *)
30: // Go to 40 (input valve removed, FIL-58)
distep_FB_Dosing:= 40;

(* ################################################# *)
40: // Wait up to 2 s for all flowmeters ready, else module error -> 5000
TON_WaitForModule(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF flow_Rdy OR (NOT param.dosingON) THEN
	distep_FB_Dosing:= 60;	
ELSIF TON_WaitForModule.Q THEN
	state.err_DosingModule:= TRUE;
	distep_FB_Dosing:= 5000;	
END_IF

(* ################################################# *)
60: // Reset dosing cycle timeout timer, go to 100
TON_CycleTimeout(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CycleTimeout.Q) THEN
	distep_FB_Dosing:= 100;	
END_IF

(* ################################################# *)
100: // Check tray present, else tray error and go to 5000
IF tray.state.inOK OR trayInSensor THEN
	distep_FB_Dosing:= 200;
ELSE
	state.err_Tray:= TRUE;
	distep_FB_Dosing:= 5000;	
END_IF


(* ################################################# *)
(* ################################################# *)
200: // Check all flowmeters ready, else module error and go to 5000
IF flow_Rdy OR (NOT param.dosingON) THEN
	distep_FB_Dosing:= 210;	
ELSE 
	state.err_DosingModule:= TRUE;
	distep_FB_Dosing:= 5000;	
END_IF

(* ################################################# *)
210: // Set in-cycle, start dosing on active nozzles; sim mode -> 2000
state.inCycle:= TRUE;
xPaxDosing:= FALSE;
IF param.dosingON THEN
	FOR idx:= 1 TO param.numberOfNozzles DO
		IF plcNozzleDosing[idx].param.nozzleON THEN
			plcNozzleDosing[idx].drive.start();
		END_IF
	END_FOR
	distep_FB_Dosing:= 220;
ELSE
	distep_FB_Dosing:= 2000;
END_IF

(* ################################################# *)
220: // Clear per-nozzle dosing done flags, go to 230
	FOR idx:= 1 TO param.numberOfNozzles DO
		dosingDone[idx]:= 	FALSE;
	END_FOR	

distep_FB_Dosing:= 230;

(* ################################################# *)
230: // Wait for fast/main flow or end of dosing; stop->500, timeout->5000
TON_CycleTimeout(IN:= TRUE, PT:= timMaxTimeCycle, Q=> , ET=> );

IF flow_All_WC OR state.flowLatchWC OR flow_End THEN	
	distep_FB_Dosing:= 240;
ELSIF xStopDosing THEN
	distep_FB_Dosing:= 500;				
ELSIF TON_CycleTimeout.Q THEN
	// FIL-52: cycle timeout is a warning - stop the unfinished nozzles (NOT_OK), end the cycle normally
	state.warn_DosingCycle:= TRUE;
	distep_FB_Dosing:= 260;
ELSIF (NOT xStartDosing) THEN
	distep_FB_Dosing:= 500;
ELSIF (NOT enable) THEN
	distep_FB_Dosing:= 500;	
END_IF

(* ########
######################################### *)
240: // Reset dosing cycle timeout timer, go to 250
TON_CycleTimeout(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CycleTimeout.Q) THEN
	distep_FB_Dosing:= 250;	
END_IF

(* ################################################# *)
250: // Wait for all nozzles done; stop->500, timeout error->5000
TON_CycleTimeout(IN:= TRUE, PT:= timMaxTimeCycle, Q=> , ET=> );

IF flow_End THEN
	xPaxDosing:= TRUE;	
END_IF

IF flow_End OR xPaxDosing THEN
	distep_FB_Dosing:= 300;	
ELSIF xStopDosing THEN
	distep_FB_Dosing:= 500;				
ELSIF TON_CycleTimeout.Q THEN
	// FIL-52: cycle timeout is a warning - stop the unfinished nozzles (NOT_OK), end the cycle normally
	state.warn_DosingCycle:= TRUE;
	distep_FB_Dosing:= 260;
ELSIF (NOT xStartDosing) THEN
	distep_FB_Dosing:= 500;
ELSIF (NOT enable) THEN
	distep_FB_Dosing:= 500;	
END_IF


(* #################################################################################### *)
(* ################################################# *)
260: // FIL-52: cycle timeout - stop the unfinished nozzles, go to 270
FOR idx:= 1 TO param.numberOfNozzles DO
	IF plcNozzleDosing[idx].param.nozzleON AND (NOT plcNozzleDosing[idx].state.done) AND (NOT plcNozzleDosing[idx].state.doneNotOk) THEN
		plcNozzleDosing[idx].drive.stop ();
	END_IF
END_FOR
TON_StopNozzles(IN:= FALSE, PT:= T#2S, Q=> , ET=> );
distep_FB_Dosing:= 270;

(* ################################################# *)
270: // FIL-52: wait (max 2 s) until the stopped nozzles are idle, then 300 (products of unfinished nozzles NOT_OK in 1000)
TON_StopNozzles(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
xNozzlesStopped:= TRUE;
FOR idx:= 1 TO param.numberOfNozzles DO
	xNozzlesStopped:= xNozzlesStopped AND ((NOT plcNozzleDosing[idx].state.runing) OR NOT(plcNozzleDosing[idx].param.nozzleON));
END_FOR
IF xNozzlesStopped OR TON_StopNozzles.Q THEN
	distep_FB_Dosing:= 300;
END_IF

(* ################################################# *)
300: // Dosing finished: store dosing time, clear in-cycle, go to 310
IF flow_End THEN
	xPaxDosing:= TRUE;	
END_IF
flowDosing:= FALSE;
timDosingTime:= TON_CycleTimeMesurment.ET;
state.actDosingTime:= TIME_TO_REAL (timDosingTime)/ 1000;
state.inCycle:= FALSE;
distep_FB_Dosing:= 310;

(* ################################################# *)
310: // Pass-through to dosing end step 1000
distep_FB_Dosing:= 1000;

(* #################################################################################### *)
(* ################################################# *)
500: // Dosing aborted: clear dosing state flags, go to 5000
flowDosing:= FALSE;
state.inCycle:= FALSE;
state.done:= FALSE;
state.doneCycle:= FALSE;
state.runing:= FALSE;
state.flowLatchWC:= FALSE;
xInternalFlowWC:= FALSE;
xInternalFlowNC:= FALSE;
distep_FB_Dosing:= 5000;

(* #################################################################################### *)
(* ################################################# *)
1000: // Dosing end: set done, evaluate per-nozzle product OK (min/max), 1020
// dosing end
flowDosing:= FALSE;
state.inCycle:= FALSE;
state.runing:= FALSE;
state.flowLatchWC:= FALSE;
state.done:= TRUE;

FOR idx:= 1 TO param.numberOfNozzles DO
	IF (plcNozzleDosing[idx].state.done OR NOT(plcNozzleDosing[idx].param.nozzleON)) THEN
		fl_ProductOk[idx]:=TRUE;	
	END_IF
	// FIL-52: nozzle stopped with an error (warning) -> product NOT_OK
	IF plcNozzleDosing[idx].state.doneNotOk AND plcNozzleDosing[idx].param.nozzleON THEN
		fl_ProductOk[idx]:= FALSE;
	END_IF
	IF param.checkMinMax AND param.dosingON THEN
		IF (plcNozzleDosing[idx].state.rDosingEndValue < param.totalDoseMin) OR 
			(plcNozzleDosing[idx].state.rDosingEndValue > param.totalDoseMax) THEN
			fl_ProductOk[idx]:= FALSE;	
 		END_IF
	END_IF
END_FOR
distep_FB_Dosing:= 1020;

(* ################################################# *)
1020: // Clear start/stop requests, return to 0
xStartDosing:= FALSE;
xStopDosing:= FALSE;
distep_FB_Dosing:= 0;

(* #################################################################################### *)
(* ################################################# *)
2000: // Simulation: reset simulation timer, go to 2010
TON_CycleTimeSimulate(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CycleTimeSimulate.Q) THEN
	distep_FB_Dosing:= 2010;	
END_IF

(* ################################################# *)
2010: // Simulation: set internal slow flow (NC), go to 2020
xInternalFlowWC:= FALSE;
xInternalFlowNC:= TRUE;
distep_FB_Dosing:= 2020;

(* ################################################# *)
2020: // Simulation: wait first-dose time; stop/start lost/disable -> 500
TON_CycleTimeSimulate(IN:= TRUE, PT:= timSimFirstDose, Q=> , ET=> );
IF TON_CycleTimeSimulate.Q THEN
	distep_FB_Dosing:= 2030;
ELSIF xStopDosing THEN
	distep_FB_Dosing:= 500;				
ELSIF (NOT xStartDosing) THEN
	distep_FB_Dosing:= 500;
ELSIF (NOT enable) THEN
	distep_FB_Dosing:= 500;	
END_IF

(* ################################################# *)
2030: // Simulation: reset simulation timer, go to 2040
TON_CycleTimeSimulate(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CycleTimeSimulate.Q) THEN
	distep_FB_Dosing:= 2040;	
END_IF

(* ################################################# *)
2040: // Simulation: set internal fast flow (WC), go to 2050
xInternalFlowWC:= TRUE;
xInternalFlowNC:= FALSE;
distep_FB_Dosing:= 2050;

(* ################################################# *)
2050: // Simulation: wait main-dose time; stop/start lost/disable -> 500
TON_CycleTimeSimulate(IN:= TRUE, PT:= timSimTotalDose, Q=> , ET=> );
IF TON_CycleTimeSimulate.Q THEN
	distep_FB_Dosing:= 2060;
ELSIF xStopDosing THEN
	distep_FB_Dosing:= 500;				
ELSIF (NOT xStartDosing) THEN
	distep_FB_Dosing:= 500;
ELSIF (NOT enable) THEN
	distep_FB_Dosing:= 500;	
END_IF

(* ################################################# *)
2060: // Simulation: reset simulation timer, go to 2070
TON_CycleTimeSimulate(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CycleTimeSimulate.Q) THEN
	distep_FB_Dosing:= 2070;	
END_IF

(* ################################################# *)
2070: // Simulation: set internal slow flow (NC) again, go to 2080
xInternalFlowNC:= TRUE;
xInternalFlowWC:= FALSE;
distep_FB_Dosing:= 2080;

(* ################################################# *)
2080: // Simulation: wait end-dose time; stop/start lost/disable -> 500
TON_CycleTimeSimulate(IN:= TRUE, PT:= timSimEndDose, Q=> , ET=> );
IF TON_CycleTimeSimulate.Q THEN
	distep_FB_Dosing:= 2090;
ELSIF xStopDosing THEN
	distep_FB_Dosing:= 500;				
ELSIF (NOT xStartDosing) THEN
	distep_FB_Dosing:= 500;
ELSIF (NOT enable) THEN
	distep_FB_Dosing:= 500;	
END_IF

(* ################################################# *)
2090: // Simulation: clear internal flow signals, go to 2100
xInternalFlowNC:= FALSE;
xInternalFlowWC:= FALSE;
distep_FB_Dosing:= 2100;

(* ################################################# *)
2100: // Simulation end: evaluate product OK per nozzle, set done, go to 2110
FOR idx:= 1 TO param.numberOfNozzles DO
	IF (plcNozzleDosing[idx].state.done OR NOT(plcNozzleDosing[idx].param.nozzleON)) THEN
		fl_ProductOk[idx]:=TRUE;	
	END_IF
	IF param.checkMinMax AND param.dosingON THEN
		IF (plcNozzleDosing[idx].state.rDosingEndValue < param.totalDoseMin) OR 
			(plcNozzleDosing[idx].state.rDosingEndValue > param.totalDoseMax) THEN
			fl_ProductOk[idx]:= FALSE;	
 		END_IF
	END_IF
END_FOR

// dosing end
state.inCycle:= FALSE;
state.runing:= FALSE;
state.flowLatchWC:= FALSE;
flowDosing:= FALSE;
state.done:= TRUE;
distep_FB_Dosing:= 2110;

(* ################################################# *)
2110: // Clear start/stop requests, return to 0
xStartDosing:= FALSE;
xStopDosing:= FALSE;
distep_FB_Dosing:= 0;



(* #################################################################################### *)
(* ################################################# *)
5000: // Error/abort: disable module, clear flags, 5010
state.inCycle:= FALSE;
state.runing:= FALSE;
xRunModule:= FALSE;
flowDosing:= FALSE;
state.runing:= FALSE;
xInternalFlowWC:= FALSE;
xInternalFlowNC:= FALSE;
state.flowLatchWC:= FALSE;
distep_FB_Dosing:= 5010;

(* ################################################# *)
5010: // Clear start/stop requests, return to 0
xStartDosing:= FALSE;
xStopDosing:= FALSE;
distep_FB_Dosing:= 0;



END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)

