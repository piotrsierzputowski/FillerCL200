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
IF CIP_DrainValveOpen THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.WAIT_PRESSURE_LOW;
ELSIF NOT(xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END;	
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.ERROR;	
END_IF


(* ################################################# *)
E_NozzlesCleaningStep.WAIT_PRESSURE_LOW:
IF tankPressure.state.rPressureValue < TANK_PRESSURE_RELEASED THEN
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
vA_V1_MainInletValve.fastStart();
IF vA_V1_MainInletValve.state.outOK THEN
	vD_V6_tankInletDrain.fastStop();
END_IF

IF vA_V1_MainInletValve.state.outOK THEN
	CIP_output.CIP_ready:=TRUE;
	vD_V6_tankInletDrain.fastStop();
	
	IF CIP_input.CIP_running THEN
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
vN_V25_ManifoldValve.fastStop();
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
vN_V25_ManifoldValve.fastStart();
CASE iManifoldSection OF
	1: vO_V26_ManifoldValve.fastStart();
	2: vP_V27_ManifoldValve.fastStart();
	3: vR_V28_ManifoldValve.fastStart();
	4: vS_V29_ManifoldValve.fastStart();
END_CASE

IF vN_V25_ManifoldValve.state.outOK AND
	((iManifoldSection = 1 AND vO_V26_ManifoldValve.state.outOK) OR
	 (iManifoldSection = 2 AND vP_V27_ManifoldValve.state.outOK) OR
	 (iManifoldSection = 3 AND vR_V28_ManifoldValve.state.outOK) OR
	 (iManifoldSection = 4 AND vS_V29_ManifoldValve.state.outOK)) THEN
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
	vN_V25_ManifoldValve.fastStop();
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
	1: vO_V26_ManifoldValve.fastStop();
	2: vP_V27_ManifoldValve.fastStop();
	3: vR_V28_ManifoldValve.fastStop();
	4: vS_V29_ManifoldValve.fastStop();
END_CASE

IF (iManifoldSection = 1 AND vO_V26_ManifoldValve.state.inOK) OR
	(iManifoldSection = 2 AND vP_V27_ManifoldValve.state.inOK) OR
	(iManifoldSection = 3 AND vR_V28_ManifoldValve.state.inOK) OR
	(iManifoldSection = 4 AND vS_V29_ManifoldValve.state.inOK) THEN
	iManifoldSection := iManifoldSection + 1;
	IF iManifoldSection > NR_MANIFOLD_SECTIONS THEN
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

vN_V25_ManifoldValve.fastStart();
vO_V26_ManifoldValve.fastStart();
vP_V27_ManifoldValve.fastStart();
vR_V28_ManifoldValve.fastStart();
vS_V29_ManifoldValve.fastStart();

IF vN_V25_ManifoldValve.state.outOK AND vO_V26_ManifoldValve.state.outOK AND vP_V27_ManifoldValve.state.outOK AND vR_V28_ManifoldValve.state.outOK AND vS_V29_ManifoldValve.state.outOK THEN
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
vO_V26_ManifoldValve.fastStop();
vP_V27_ManifoldValve.fastStop();
vR_V28_ManifoldValve.fastStop();
vS_V29_ManifoldValve.fastStop();
vJ1_V10_collectorDrainValve.fastStart();
vJ2_V11_collectorDrainValve.fastStart();

IF vO_V26_ManifoldValve.state.inOK AND vP_V27_ManifoldValve.state.inOK AND vR_V28_ManifoldValve.state.inOK AND vS_V29_ManifoldValve.state.inOK AND vJ1_V10_collectorDrainValve.state.outOK AND vJ2_V11_collectorDrainValve.state.outOK THEN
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
IF NOT(TON_NozzleOpen.Q) AND NOT(TON_NozzleCloseDelay.Q) AND (volumeMeasureBuffertank >= param.setTankLvlMin) THEN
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
FOR idx := 1 TO MAX_NR_NOZZLES DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;
END_FOR

TON_NozzleCloseDelay(IN:=TRUE, PT:=timNozzlesDelayClose);
IF StageEnd THEN //CIP_input.CIP_End THEN
	FOR idx := 1 TO MAX_NR_NOZZLES DO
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
// iActOpenNozzle = group number 1..4, nozzles of the group: aiNozzleGroup
FOR idx := 1 TO MAX_NR_NOZZLES DO
	nozzles[idx].open:= (aiNozzleGroup[idx] = iActOpenNozzle);
	nozzles[idx].close:= (aiNozzleGroup[idx] <> iActOpenNozzle);
END_FOR
	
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
FOR idx := 1 TO MAX_NR_NOZZLES DO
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
	ELSIF iActOpenNozzle > NR_NOZZLE_GROUPS THEN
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

vD_V6_tankInletDrain.fastStart();
TON_NozzleOpen(IN:=TRUE,PT:= TIM_INLET_DRAIN_OPEN);
IF TON_NozzleOpen.Q THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.CLOSE_INLET_VALVE;
END_IF

(* ################################################# *)
E_NozzlesCleaningStep.CLOSE_INLET_VALVE:
vA_V1_MainInletValve.fastStop();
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
vA_V1_MainInletValve.fastStop ();
vF_V4_TankDrainValve.fastStop ();
vJ1_V10_collectorDrainValve.fastStop ();
vJ2_V11_collectorDrainValve.fastStop ();
vK_V9_cleaningValve.fastStop();
vN_V25_ManifoldValve.fastStop();
vO_V26_ManifoldValve.fastStop();
vP_V27_ManifoldValve.fastStop();
vR_V28_ManifoldValve.fastStop();
vS_V29_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();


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
vA_V1_MainInletValve.fastStop ();
vF_V4_TankDrainValve.fastStop ();
vK_V9_cleaningValve.fastStop();
vN_V25_ManifoldValve.fastStop();
vO_V26_ManifoldValve.fastStop();
vP_V27_ManifoldValve.fastStop();
vR_V28_ManifoldValve.fastStop();
vS_V29_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();

state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesCleaning:= FALSE;
TON_CollectorRelease(IN:= FALSE);
IF xEmergencyOk AND (vJ1_V10_collectorDrainValve.state.out OR vJ2_V11_collectorDrainValve.state.out) THEN
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.COLLECTOR_RELEASE;
ELSE
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END_CLOSE_VALVES;
END_IF

(* ################################################# *)
(* Stop / alarm with emergency OK: release the pressure of the cleaning collector (between J1, J2 valves and nozzles)
   before the sealing is released - nozzles closed, J1, J2 open for 10 s. No emergency: close at once. *)
E_NozzlesCleaningStep.COLLECTOR_RELEASE:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
vJ1_V10_collectorDrainValve.fastStart ();
vJ2_V11_collectorDrainValve.fastStart ();
state.collectorRelease:= TRUE;

TON_CollectorRelease(IN:= TRUE, PT:= TIM_COLLECTOR_RELEASE);
IF TON_CollectorRelease.Q OR (NOT xEmergencyOk) THEN
	TON_CollectorRelease(IN:= FALSE);
	state.collectorRelease:= FALSE;
	distep_FB_NozzlesCleaning:= E_NozzlesCleaningStep.END_CLOSE_VALVES;
END_IF

END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
