__METADATA__
{
  "v3Meta": {
    "objectGuid": "9a99b79d-e092-417d-93e3-27db1e577383",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD workNozzlesCleaning
VAR_INPUT
END_VAR

VAR
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_NozzlesCleaning OF

(* ################################################# *)
E_NozzlesCleaningStep.IDLE:
IF xStartNozzlesCleaning  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	iActNozzleCleanCycle := 0;
	iActOpenNozzle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.WAIT_CIP_READY;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.WAIT_CIP_READY:
IF CIP_input.CIP_Stage <> 1 THEN
	CIP_Output.CIP_open_drain := TRUE;
	CIP_output.CIP_blow_request:= FALSE;
ELSE
	CIP_Output.CIP_open_drain := FALSE;
	CIP_output.CIP_blow_request:= TRUE;
END_IF
	
IF CIP_input.CIP_Route_ok AND CIP_input.CIP_Ready AND ((CIP_input.CIP_Stage <> 1 AND CIP_DrainValveOpen) OR (CIP_input.CIP_Stage = 1 AND CIP_input.CIP_BlowReady)) THEN
	CIP_output.CIP_ready_next_stage:=FALSE;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.WAIT_PRESSURE_LOW;
ELSIF NOT(xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END;	
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;	
END_IF


(* ################################################# *)
E_NozzlesCleaningStep.WAIT_PRESSURE_LOW:
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.RESET_TIMERS;
ELSIF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.RESET_TIMERS:
TON_EmptyingTank(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_EmptyingTank.Q) AND NOT(TON_NozzleOpen.Q) AND NOT(TON_NozzleCloseDelay.Q) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.SET_PRESSURE;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.SET_PRESSURE:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.CHECK_START;

(* ################################################# *)
E_NozzlesCleaningStep.CHECK_START:
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.PASS_100;
IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.PASS_100:
		
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.OPEN_INLET_VALVE;

(* ################################################# *)
E_NozzlesCleaningStep.OPEN_INLET_VALVE:
vA_MainInletValve.fastStart();
IF vA_MainInletValve.state.outOK THEN
	vD_tankInletDrain.fastStop();
END_IF

IF vA_MainInletValve.state.outOK THEN
	CIP_output.CIP_supply:=TRUE;
	CIP_output.CIP_ready:=TRUE;
	vD_tankInletDrain.fastStop();
	
	IF CIP_input.CIP_running THEN
		CIP_output.CIP_return_pump_cmd:=TRUE;
		iManifoldSection := 1;
		timManifoldDone := T#0S;
		TON_ManifoldClean(IN:=FALSE);
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.MANIFOLD_WAIT_LVL_MAX;
	END_IF
END_IF

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF StageEnd THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;	
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;	
END_IF

(* ################################################# *)
(* Manifold cleaning (moved from FB_CLEAN_CONNECTION): sections one by one N+O, N+P, N+R, N+S,
   each once for timManifoldCleaning (wMB_ManifoldCleaningTime). Every section starts at tank level >= setTankLvlMax.
   Level < setTankLvlMin during cleaning: close N, pause the time, wait for setTankLvlMax again. *)
E_NozzlesCleaningStep.MANIFOLD_WAIT_LVL_MAX:
vN_ManifoldValve.fastStop();
TON_ManifoldClean(IN:=FALSE);

maintainTankLevel();

IF StageEnd THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF volumeMeasureBuffertank >= param.setTankLvlMax THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.MANIFOLD_OPEN;
END_IF

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.MANIFOLD_OPEN:
vN_ManifoldValve.fastStart();
CASE iManifoldSection OF
	1: vO_ManifoldValve.fastStart();
	2: vP_ManifoldValve.fastStart();
	3: vR_ManifoldValve.fastStart();
	4: vS_ManifoldValve.fastStart();
END_CASE

IF vN_ManifoldValve.state.outOK AND
	((iManifoldSection = 1 AND vO_ManifoldValve.state.outOK) OR
	 (iManifoldSection = 2 AND vP_ManifoldValve.state.outOK) OR
	 (iManifoldSection = 3 AND vR_ManifoldValve.state.outOK) OR
	 (iManifoldSection = 4 AND vS_ManifoldValve.state.outOK)) THEN
	TON_ManifoldClean(IN:=FALSE);
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.MANIFOLD_CLEAN;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF StageEnd THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.MANIFOLD_CLEAN:
IF timManifoldDone < timManifoldCleaning THEN
	TON_ManifoldClean(IN:=TRUE, PT:=timManifoldCleaning - timManifoldDone);
END_IF

maintainTankLevel();

IF timManifoldDone >= timManifoldCleaning OR TON_ManifoldClean.Q THEN
	TON_ManifoldClean(IN:=FALSE);
	timManifoldDone := T#0S;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.MANIFOLD_CLOSE;
ELSIF StageEnd THEN
	TON_ManifoldClean(IN:=FALSE);
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	// level too low: pause the cleaning time, close N, wait for setTankLvlMax
	timManifoldDone := timManifoldDone + TON_ManifoldClean.ET;
	TON_ManifoldClean(IN:=FALSE);
	vN_ManifoldValve.fastStop();
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.MANIFOLD_WAIT_LVL_MAX;
END_IF

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.MANIFOLD_CLOSE:
CASE iManifoldSection OF
	1: vO_ManifoldValve.fastStop();
	2: vP_ManifoldValve.fastStop();
	3: vR_ManifoldValve.fastStop();
	4: vS_ManifoldValve.fastStop();
END_CASE

IF (iManifoldSection = 1 AND vO_ManifoldValve.state.inOK) OR
	(iManifoldSection = 2 AND vP_ManifoldValve.state.inOK) OR
	(iManifoldSection = 3 AND vR_ManifoldValve.state.inOK) OR
	(iManifoldSection = 4 AND vS_ManifoldValve.state.inOK) THEN
	iManifoldSection := iManifoldSection + 1;
	IF iManifoldSection > 4 THEN
		// all sections cleaned: N stays open for the nozzles cleaning
		iManifoldSection := 1;
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.CLOSE_MANIFOLD_VALVES;
	ELSE
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.MANIFOLD_WAIT_LVL_MAX;
	END_IF
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.CIP_SUPPLY_OFF:
	CIP_output.CIP_supply:=FALSE;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.OPEN_MANIFOLD_VALVES;
IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
	
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.OPEN_MANIFOLD_VALVES:

vN_ManifoldValve.fastStart();
vO_ManifoldValve.fastStart();
vP_ManifoldValve.fastStart();
vR_ManifoldValve.fastStart();
vS_ManifoldValve.fastStart();

IF vN_ManifoldValve.state.outOK AND vO_ManifoldValve.state.outOK AND vP_ManifoldValve.state.outOK AND vR_ManifoldValve.state.outOK AND vS_ManifoldValve.state.outOK THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.MANIFOLD_TIMER_RESET;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesCleaningStep.MANIFOLD_TIMER_RESET:
TON_ManifoldClean(IN:=FALSE);
IF NOT TON_ManifoldClean.Q THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.CLEAN_MANIFOLD;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.CLEAN_MANIFOLD:
TON_ManifoldClean(IN:=TRUE, PT:=timManifoldCleaning);
IF TON_ManifoldClean.Q THEN
	TON_ManifoldClean(IN:=FALSE);
distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.CLOSE_MANIFOLD_VALVES;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesCleaningStep.CLOSE_MANIFOLD_VALVES:
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
vJ1_collectorDrainValve.fastStart();
vJ2_collectorDrainValve.fastStart();

IF vO_ManifoldValve.state.inOK AND vP_ManifoldValve.state.inOK AND vR_ManifoldValve.state.inOK AND vS_ManifoldValve.state.inOK AND vJ1_collectorDrainValve.state.outOK AND vJ2_collectorDrainValve.state.outOK THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.SELECT_NOZZLE_MODE;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesCleaningStep.SELECT_NOZZLE_MODE:
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_NozzleOpen.Q) AND NOT(TON_NozzleCloseDelay.Q) AND (volumeMeasureBuffertank >= param.setTankLvlMin OR CIP_input.CIP_Stage=1) THEN
	IF param.CleaningNozzlesGroup = 1 THEN //Cleaning in group of 8 nozzles
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.BY_8_OPEN;
	ELSIF param.CleaningNozzlesGroup = 2 THEN //Cleaning All nozzles at once
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ALL_OPEN;
	ELSE
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.BY_ONE_OPEN; //Cleaning nozzles one by one
END_IF
ELSIF StageEnd THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
END_IF	

maintainTankLevel();

(* ################################################# *)
E_NozzlesCleaningStep.BY_ONE_OPEN:
IF iActOpenNozzle <= iNrNozzlesInMachine THEN
	nozzles[iActOpenNozzle].open:= TRUE;
	nozzles[iActOpenNozzle].close:= FALSE;
	TON_NozzleOpen(IN:=TRUE, PT:=timNozzlesOpen);
	IF TON_NozzleOpen.Q THEN
		TON_NozzleOpen(IN:=FALSE);
		iActOpenNozzle := iActOpenNozzle + 1;
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.BY_ONE_NEXT;
	END_IF
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesCleaningStep.BY_ONE_NEXT:
IF iActOpenNozzle > 1 THEN
	nozzles[iActOpenNozzle-1].open:= FALSE;
	nozzles[iActOpenNozzle-1].close:= TRUE;
	TON_NozzleCloseDelay(IN:=TRUE, PT:=timNozzlesDelayClose);
	IF TON_NozzleCloseDelay.Q THEN
		TON_NozzleCloseDelay(IN:=FALSE);
		IF StageEnd THEN //CIP_input.CIP_End THEN
			iActNozzleCleanCycle := 1;
			distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
		ELSIF iActOpenNozzle > iNrNozzlesInMachine THEN
			iActOpenNozzle := 1;
			distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.NEXT_CLEAN_CYCLE;
		ELSE
			distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.SELECT_NOZZLE_MODE;
		END_IF
	END_IF
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF	
/////////////////////////////////////////////////////////////////////////////////// cleaning all nozzles at once
(* ################################################# *)
E_NozzlesCleaningStep.ALL_OPEN:
FOR idx := 1 TO 32 DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;
END_FOR

TON_NozzleCloseDelay(IN:=TRUE, PT:=timNozzlesDelayClose);
IF StageEnd THEN //CIP_input.CIP_End THEN
	FOR idx := 1 TO 32 DO
		nozzles[idx].open:= FALSE;
		nozzles[idx].close:= TRUE;
	END_FOR
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF


maintainTankLevel();
IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF

/////////////////////////////////////////////////////////////////////////////////////// prepared opening nozzles by 8
(* ################################################# *)
E_NozzlesCleaningStep.BY_8_OPEN:
CASE iActOpenNozzle OF
	1: 	FOR idx := 1 TO 8 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
		FOR idx := 9 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	2: 	FOR idx := 1 TO 8 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 9 TO 16 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
		FOR idx := 17 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	3: 	FOR idx := 1 TO 16 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 17 TO 24 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
		FOR idx := 25 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	4: 	FOR idx := 1 TO 24 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 25 TO 32 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
END_CASE
	
TON_NozzleOpen(IN:=TRUE, PT:=timNozzlesOpen);
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	iActOpenNozzle := iActOpenNozzle + 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.BY_8_CLOSE_ALL;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesCleaningStep.BY_8_CLOSE_ALL:
FOR idx := 1 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
TON_NozzleCloseDelay(IN:= FALSE, PT:=);
IF (NOT TON_NozzleCloseDelay.Q) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.BY_8_CLOSE_DELAY;	
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.BY_8_CLOSE_DELAY:
TON_NozzleCloseDelay(IN:=TRUE, PT:=timNozzlesDelayClose);
IF TON_NozzleCloseDelay.Q THEN
	TON_NozzleCloseDelay(IN:=FALSE);
	IF StageEnd THEN //CIP_input.CIP_End THEN
		iActNozzleCleanCycle := 1;
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
	ELSIF iActOpenNozzle > 4 THEN
		iActOpenNozzle := 1;
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.NEXT_CLEAN_CYCLE;
	ELSIF NOT CIP_input.CIP_running THEN
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
	ELSE
		distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.SELECT_NOZZLE_MODE;
	END_IF
END_IF


maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF
	
/////////////////////////////////////////////////////////////////////////////////////// end of opening nozzles by 8

(* ################################################# *)
E_NozzlesCleaningStep.NEXT_CLEAN_CYCLE:
iActNozzleCleanCycle := iActNozzleCleanCycle + 1;
IF StageEnd THEN //CIP_input.CIP_End THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSE
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.SELECT_NOZZLE_MODE;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.STAGE_END_OPEN_INLET_DRAIN:
CIP_Output.CIP_open_drain := FALSE;
CIP_output.CIP_blow_request:= TRUE;

vD_tankInletDrain.fastStart();
TON_NozzleOpen(IN:=TRUE,PT:=T#1S);
IF CIP_input.CIP_BlowReady AND TON_NozzleOpen.Q THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.CLOSE_INLET_VALVE;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.CLOSE_INLET_VALVE:
vA_MainInletValve.fastStop();
CIP_output.CIP_supply:=FALSE;
distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.EMPTY_OPEN_NOZZLES;

(* ################################################# *)
E_NozzlesCleaningStep.EMPTY_OPEN_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;	
END_FOR
distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.WAIT_TANK_EMPTY;

(* ################################################# *)
E_NozzlesCleaningStep.WAIT_TANK_EMPTY:
IF xTankEmpty THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.WAIT_AFTER_EMPTYING;
END_IF

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesCleaningStep.WAIT_AFTER_EMPTYING:
TON_EmptyingTank(IN:=TRUE,pt:=timWaitAfterEmptying);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END;
END_IF

(* ################################################# *)
(* ################################################# *)
E_NozzlesCleaningStep.END:
state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesCleaning := FALSE;
distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END_CLOSE_VALVES;

(* ################################################# *)
E_NozzlesCleaningStep.END_CLOSE_VALVES:
vA_MainInletValve.fastStop ();
vF_TankDrainValve.fastStop ();
vH_sprayBolls.fastStop ();
vJ1_collectorDrainValve.fastStop ();
vJ2_collectorDrainValve.fastStop ();
vK_cleaningValve.fastStop();
vN_ManifoldValve.fastStop();
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();

CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;

distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END_CLOSE_NOZZLES;

(* ################################################# *)
E_NozzlesCleaningStep.END_CLOSE_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END_DONE;

(* ################################################# *)
E_NozzlesCleaningStep.END_DONE:
distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.IDLE;

(* ################################################# *)
(* ################################################# *)
E_NozzlesCleaningStep.ERROR:
vA_MainInletValve.fastStop ();
vF_TankDrainValve.fastStop ();
vH_sprayBolls.fastStop ();
vK_cleaningValve.fastStop();
vN_ManifoldValve.fastStop();
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();

state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesCleaning:= FALSE;
TON_CollectorRelease(IN:= FALSE);
IF xEmergencyOk AND (vJ1_collectorDrainValve.state.out OR vJ2_collectorDrainValve.state.out) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.COLLECTOR_RELEASE;
ELSE
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END_CLOSE_VALVES;
END_IF

(* ################################################# *)
(* Stop / alarm with emergency OK: release the pressure of the cleaning collector (between J valves and nozzles)
   before the sealing is released - nozzles closed, J1 and J2 open for 10 s. No emergency: close at once. *)
E_NozzlesCleaningStep.COLLECTOR_RELEASE:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
vJ1_collectorDrainValve.fastStart ();
vJ2_collectorDrainValve.fastStart ();
state.collectorRelease:= TRUE;

TON_CollectorRelease(IN:= TRUE, PT:= T#10S);
IF TON_CollectorRelease.Q OR (NOT xEmergencyOk) THEN
	TON_CollectorRelease(IN:= FALSE);
	state.collectorRelease:= FALSE;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END_CLOSE_VALVES;
END_IF

END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
