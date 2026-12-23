__METADATA__
{
  "v3Meta": {
    "objectGuid": "b4a557d4-8784-4710-92d8-eeccd2e1bc25",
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
PROGRAM worker_Rotator_packTagStCtrl
(*
	Purpose     : Coordinates rotator PackML station commands (abort, reset, start, stop, complete) with line PackTags.
	Called from : worker_Rotator_PackML_U2
*)
VAR
	xResetFromAborted : BOOL;
	packTag : PACKTAG_STATION_STRUCT;
	timeout : TON;
	distep_packTagCtrlLine : DINT := 0;
	i : USINT;
	stationStatusClear : BOOL;
	changeStateFinished : BOOL;
	
	R_TRIG_resetGlobal: R_TRIG;
	R_TRIG_startGlobal: R_TRIG;
	R_TRIG_stopGlobal: R_TRIG;
	R_TRIG_abortGlobal: R_TRIG;
	R_TRIG_finishProd: R_TRIG;
	
	R_TRIG_resetCmd: R_TRIG;
	R_TRIG_stopCmd: R_TRIG;
	R_TRIG_startCmd: R_TRIG;
	R_TRIG_abortCmd: R_TRIG;
	
	xAbortTrig		: BOOL;
	
	iCheckReset		: INT;
	iCntAbort1		: INT;
	F_TRIG_stopTL	: F_TRIG;
	
	TP_resetCmd	: TP;
	TP_stopCmd	: TP;
	TP_startCmd	: TP;
	TP_abortCmd	: TP;
	
	tpTrig_resetCmd	: BOOL;
	tpTrig_stopCmd	: BOOL;
	tpTrig_startCmd	: BOOL;
	tpTrig_abortCmd	: BOOL;

	diStep_MCComplete: DINT := 0;	
	xTestComplete : BOOL;
	
END_VAR
__IMPLEMENTATION__
abort();
reset();
start();
stop();
complete ();
stationPackTagIn();
stationPackTagOut();
checkStationStatus();

FOR i:=0 TO NBR_STATIONS_1 DO
	machine.packTagStCtrl[i].drive(
		enable := TRUE,
		cmd := ,
		packtag := packTag.stations[i],
		state => machine.packTagStCtrl[i].state
	);
END_FOR

CASE distep_packTagCtrlLine OF
	
	0:
		clearPackTagCmd();
		
		R_TRIG_resetGlobal(CLK:= xResetGlobal, Q=> );
		IF R_TRIG_resetGlobal.Q THEN
			xResetGlobal := FALSE;
			IF stationStatusClear THEN
				distep_packTagCtrlLine := 1000;
			END_IF
		END_IF
		
		R_TRIG_startGlobal(CLK:= xStartGlobal, Q=> );
		IF R_TRIG_startGlobal.Q THEN
			xStartGlobal := FALSE;
			IF stationStatusClear THEN
				distep_packTagCtrlLine := 2000;
			END_IF
		END_IF
		
		R_TRIG_stopGlobal(CLK:= xStopGlobal, Q=> );
		IF R_TRIG_stopGlobal.Q THEN
			xStopGlobal := FALSE;
			IF stationStatusClear THEN
				distep_packTagCtrlLine := 3000;
			END_IF
		END_IF
		
		R_TRIG_abortGlobal(CLK:= xAbortGlobal, Q=> );
		IF R_TRIG_abortGlobal.Q THEN
			xAbortGlobal := FALSE;
			IF stationStatusClear THEN
				distep_packTagCtrlLine := 4000;
			END_IF
		END_IF
		
		R_TRIG_finishProd(CLK:= xFinishProd, Q=> );
		IF R_TRIG_finishProd.Q THEN
			xFinishProd := FALSE;
			IF stationStatusClear THEN
				distep_packTagCtrlLine := 5000;
			END_IF
		END_IF
		
	1000:
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF (machine.packTagStCtrl[i].state.packMLState.stopped OR machine.packTagStCtrl[i].state.packMLState.aborted) AND
				machine.packTagStCtrl[i].state.packMLMode.auto THEN
				machine.packTagStCtrl[i].drive.cmd.reset := TRUE;
			END_IF
		END_FOR
		distep_packTagCtrlLine := 1100;
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.reset := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.reset := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	1100:
		changeStateFinished := TRUE;
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF machine.packTagStCtrl[i].drive.cmd.reset THEN
				IF NOT machine.packTagStCtrl[i].state.done AND NOT machine.packTagStCtrl[i].state.error THEN 
					changeStateFinished := FALSE;
				ELSIF machine.packTagStCtrl[i].state.error THEN
					machine.packTagStCtrl[i].drive.cmd.reset := FALSE;
				ELSIF machine.packTagStCtrl[i].state.done THEN
					machine.packTagStCtrl[i].drive.cmd.reset := FALSE;
				END_IF
			END_IF
		END_FOR
		IF changeStateFinished THEN
			distep_packTagCtrlLine := 1200;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.reset := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.reset := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	1200:
		IF (rotatorMachine.rotator_packML_u2.state.workState.aborted OR rotatorMachine.rotator_packML_u2.state.workState.stopped) AND
			rotatorMachine.rotator_packML_u2.state.workMode.auto THEN
			packtag.stationMaster.cmd.reset := TRUE;
			distep_packTagCtrlLine := 1300;
		ELSE
			distep_packTagCtrlLine := 0;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.reset := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.reset := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	1300:
		timeout(IN:=TRUE,PT:=T#40S);
		IF rotatorMachine.rotator_packML_u2.state.workState.idle OR rotatorMachine.rotator_packML_u2.state.workState.clearing THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.reset := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF timeout.Q THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.reset := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.reset := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.reset := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
			
	2000:
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF machine.packTagStCtrl[i].state.packMLState.idle AND
				machine.packTagStCtrl[i].state.packMLMode.auto THEN
				machine.packTagStCtrl[i].drive.cmd.start := TRUE;
			END_IF
		END_FOR
		distep_packTagCtrlLine := 2100;
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.start := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.start := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	2100:
		changeStateFinished := TRUE;
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF machine.packTagStCtrl[i].drive.cmd.start THEN
				IF NOT machine.packTagStCtrl[i].state.done AND NOT machine.packTagStCtrl[i].state.error THEN 
					changeStateFinished := FALSE;
				ELSIF machine.packTagStCtrl[i].state.error THEN
					machine.packTagStCtrl[i].drive.cmd.start := FALSE;
				ELSIF machine.packTagStCtrl[i].state.done THEN
					machine.packTagStCtrl[i].drive.cmd.start := FALSE;
				END_IF
			END_IF
		END_FOR
		IF changeStateFinished THEN
			distep_packTagCtrlLine := 2200;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.start := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.start := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	2200:
		IF rotatorMachine.rotator_packML_u2.state.workState.idle THEN
			packtag.stationMaster.cmd.start := TRUE;
			distep_packTagCtrlLine := 2300;
		ELSE
			distep_packTagCtrlLine := 0;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.start := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.start := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF	
		
	2300:
		timeout(IN:=TRUE,PT:=T#40S);
		IF rotatorMachine.rotator_packML_u2.state.workState.execute THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.start := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF timeout.Q THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.start := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.start := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.start := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	3000:
		IF (NOT rotatorMachine.rotator_packML_u2.state.workState.stopped AND NOT rotatorMachine.rotator_packML_u2.state.workState.aborted) THEN
			packtag.stationMaster.cmd.stop := TRUE;
			distep_packTagCtrlLine := 3100;
		ELSE
			distep_packTagCtrlLine := 3200;
		END_IF
		IF xAbortGlobal THEN
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	3100:
		timeout(IN:=TRUE,PT:=T#40S);
		IF rotatorMachine.rotator_packML_u2.state.workState.stopped OR rotatorMachine.rotator_packML_u2.state.workState.aborted THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			distep_packTagCtrlLine := 3200;
		END_IF
		IF timeout.Q THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF xAbortGlobal THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	3200:
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF (NOT machine.packTagStCtrl[i].state.packMLState.stopped AND NOT machine.packTagStCtrl[i].state.packMLState.aborted) AND
				machine.packTagStCtrl[i].state.packMLMode.auto THEN
				machine.packTagStCtrl[i].drive.cmd.stop := TRUE;
			END_IF
		END_FOR
		distep_packTagCtrlLine := 3300;
		IF xAbortGlobal THEN
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	3300:
		changeStateFinished := TRUE;
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF machine.packTagStCtrl[i].drive.cmd.stop THEN
				IF NOT machine.packTagStCtrl[i].state.done AND NOT machine.packTagStCtrl[i].state.error THEN 
					changeStateFinished := FALSE;
				ELSIF machine.packTagStCtrl[i].state.error THEN
					machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
				ELSIF machine.packTagStCtrl[i].state.done THEN
					machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
				END_IF
			END_IF
		END_FOR	
		IF changeStateFinished THEN
			distep_packTagCtrlLine := 0;
		END_IF
		IF xAbortGlobal THEN
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
	
	4000:
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF NOT machine.packTagStCtrl[i].state.packMLState.aborted AND machine.packTagStCtrl[i].state.packMLMode.auto THEN
				machine.packTagStCtrl[i].drive.cmd.abort := TRUE;
			END_IF
		END_FOR
		IF NOT rotatorMachine.rotator_packML_u2.state.workState.aborted THEN
			packtag.stationMaster.cmd.abort := TRUE;
			distep_packTagCtrlLine := 4100;
		ELSE
			distep_packTagCtrlLine := 4200;
		END_IF
	
	4100:
		timeout(IN:=TRUE,PT:=T#40S);
		IF rotatorMachine.rotator_packML_u2.state.workState.aborted THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.abort := FALSE;
			distep_packTagCtrlLine := 4200;
		END_IF
		IF timeout.Q THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.abort := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF	
		
	4200:
		changeStateFinished := TRUE;
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF machine.packTagStCtrl[i].drive.cmd.abort THEN
				IF NOT machine.packTagStCtrl[i].state.done AND NOT machine.packTagStCtrl[i].state.error THEN 
					changeStateFinished := FALSE;
				ELSIF machine.packTagStCtrl[i].state.error THEN
					machine.packTagStCtrl[i].drive.cmd.abort := FALSE;
				ELSIF machine.packTagStCtrl[i].state.done THEN
					machine.packTagStCtrl[i].drive.cmd.abort := FALSE;
				END_IF
			END_IF
		END_FOR	
		IF changeStateFinished THEN
			distep_packTagCtrlLine := 0;
		END_IF
		
	5000:
		rotatorMachine.rotator_packML_u2.drive.setEndProduction();
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF (NOT machine.packTagStCtrl[i].state.packMLState.stopped AND NOT machine.packTagStCtrl[i].state.packMLState.aborted) AND
				machine.packTagStCtrl[i].state.packMLMode.auto THEN
				machine.packTagStCtrl[i].drive.cmd.stop := TRUE;
			END_IF
		END_FOR
		distep_packTagCtrlLine := 5100;
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	5100:
		changeStateFinished := TRUE;
		FOR i:=0 TO NBR_STATIONS_1 DO
			IF machine.packTagStCtrl[i].drive.cmd.stop THEN
				IF NOT machine.packTagStCtrl[i].state.done AND NOT machine.packTagStCtrl[i].state.error THEN 
					changeStateFinished := FALSE;
				ELSIF machine.packTagStCtrl[i].state.error THEN
					machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
				ELSIF machine.packTagStCtrl[i].state.done THEN
					machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
				END_IF
			END_IF
		END_FOR	
		IF changeStateFinished THEN
			distep_packTagCtrlLine := 5200;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	5200:
		timeout(IN:=TRUE,PT:=T#70S);
		IF rotatorMachine.rotator_packML_u2.state.workState.complete THEN
			timeout(IN:=FALSE,PT:=T#0S);
			distep_packTagCtrlLine := 5300;
		END_IF
		IF timeout.Q THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	5300:
		packtag.stationMaster.cmd.stop := TRUE;
		distep_packTagCtrlLine := 5400;
		IF xStopGlobal OR xAbortGlobal THEN
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
		
	5400:
		timeout(IN:=TRUE,PT:=T#40S);
		IF rotatorMachine.rotator_packML_u2.state.workState.stopped THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF timeout.Q THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			distep_packTagCtrlLine := 0;
		END_IF
		IF xStopGlobal OR xAbortGlobal THEN
			timeout(IN:=FALSE,PT:=T#0S);
			packtag.stationMaster.cmd.stop := FALSE;
			FOR i:=0 TO NBR_STATIONS_1 DO
				machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
			END_FOR
			distep_packTagCtrlLine := 0;
		END_IF
	
END_CASE
