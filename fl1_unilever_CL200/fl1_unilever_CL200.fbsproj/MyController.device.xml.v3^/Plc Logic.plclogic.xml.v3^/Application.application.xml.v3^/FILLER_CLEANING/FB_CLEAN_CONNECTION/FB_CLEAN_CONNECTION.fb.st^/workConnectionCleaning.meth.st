__METADATA__
{
  "v3Meta": {
    "objectGuid": "27b2e65b-8400-4a4e-81a2-1ecadf7fa8a3",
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
METHOD workConnectionCleaning
VAR_INPUT
END_VAR

VAR
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_ConnectionClean OF

(* ################################################# *)
E_ConnectionCleaningStep.IDLE:
IF xStartConnectionClean  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.WAIT_CIP_READY;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.WAIT_CIP_READY:
IF CIP_input.CIP_Stage <> 1 THEN
	CIP_Output.CIP_open_drain := TRUE;
	CIP_output.CIP_blow_request:= FALSE;
ELSE
	CIP_Output.CIP_open_drain := FALSE;
	CIP_output.CIP_blow_request:= TRUE;
END_IF
	
IF CIP_input.CIP_Route_ok AND CIP_input.CIP_Ready AND ((CIP_input.CIP_Stage <> 1 AND CIP_DrainValveOpen) OR (CIP_input.CIP_Stage = 1 AND CIP_input.CIP_BlowReady)) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.RESET_TIMERS;
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;	
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF


(* ################################################# *)
E_ConnectionCleaningStep.RESET_TIMERS:
TON_ConnectionCleaning(IN:=FALSE);
TON_EmptyingTank(IN:=FALSE);
IF NOT(TON_ConnectionCleaning.Q) AND NOT(TON_EmptyingTank.Q) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.SET_PRESSURE;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.SET_PRESSURE:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_ConnectionClean:= E_ConnectionCleaningStep.WAIT_PRESSURE_OK;

(* ################################################# *)
E_ConnectionCleaningStep.WAIT_PRESSURE_OK:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.OPEN_INLET_DRAIN;
ELSIF (NOT xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.OPEN_INLET_DRAIN:
vN_ManifoldValve.fastStop();
vD_tankInletDrain.fastStart();

IF vD_tankInletDrain.state.outOK THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_INLET_VALVE;
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;		
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_INLET_VALVE:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vA_MainInletValve.fastStop();
	vN_ManifoldValve.fastStop();
	vO_ManifoldValve.fastStop();
	vP_ManifoldValve.fastStop();
	vR_ManifoldValve.fastStop();
	vS_ManifoldValve.fastStop();


	IF vA_MainInletValve.state.inOK THEN
		distep_FB_ConnectionClean:= E_ConnectionCleaningStep.WAIT_CIP_RUNNING;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.WAIT_CIP_RUNNING:
CIP_output.CIP_ready:=TRUE;
CIP_output.CIP_supply:=TRUE;
CIP_output.CIP_open_drain:=FALSE;

IF CIP_input.CIP_running AND CIP_input.CIP_remaining_time_stage > 0 THEN
	CIP_output.CIP_ready_next_stage:=FALSE;
	CIP_output.CIP_return_pump_cmd:=TRUE;
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.INLET_DRAIN_TIMER_RESET;
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

	
(* ################################################# *)
E_ConnectionCleaningStep.INLET_DRAIN_TIMER_RESET:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLEAN_INLET_DRAIN;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLEAN_INLET_DRAIN:
TON_ConnectionCleaning(IN:= TRUE, PT:=timInletDrainCleaningDuration);

IF TON_ConnectionCleaning.Q THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.OPEN_DRAIN_INLET;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.OPEN_DRAIN_INLET:
vF_TankDrainValve.fastStart();
vA_MainInletValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vF_TankDrainValve.state.outOK AND vA_MainInletValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_INLET_DRAIN;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_INLET_DRAIN:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vD_tankInletDrain.fastStop();


	IF vD_tankInletDrain.state.inOK THEN
		distep_FB_ConnectionClean:= E_ConnectionCleaningStep.INLET_TIMER_RESET;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.INLET_TIMER_RESET:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLEAN_INLET;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLEAN_INLET:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration); //main inlet valve A cleaning time: wMB_TankDrainTime

maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	// Manifold cleaning (N + O, P, R, S) moved to FB_CLEAN_NOZZLES: steps OPEN_MANIFOLD_O .. CLEAN_MANIFOLD_S are skipped (kept in code)
	vF_TankDrainValve.fastStop();
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CHECK_STAGE_END;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.OPEN_MANIFOLD_O:
vN_ManifoldValve.fastStart();
vO_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vO_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_DRAIN;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_DRAIN:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vF_TankDrainValve.fastStop();
	IF vF_TankDrainValve.state.inOK THEN
		distep_FB_ConnectionClean:= E_ConnectionCleaningStep.MANIFOLD_O_TIMER_RESET;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.MANIFOLD_O_TIMER_RESET:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLEAN_MANIFOLD_O;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLEAN_MANIFOLD_O:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.OPEN_MANIFOLD_P;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;
END_IF


(* ################################################# *)
E_ConnectionCleaningStep.OPEN_MANIFOLD_P:
vP_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vP_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_MANIFOLD_O;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_MANIFOLD_O:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vO_ManifoldValve.fastStop();
	IF vO_ManifoldValve.state.inOK THEN
		distep_FB_ConnectionClean:= E_ConnectionCleaningStep.MANIFOLD_P_TIMER_RESET;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.MANIFOLD_P_TIMER_RESET:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLEAN_MANIFOLD_P;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLEAN_MANIFOLD_P:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.OPEN_MANIFOLD_R;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;
END_IF


(* ################################################# *)
E_ConnectionCleaningStep.OPEN_MANIFOLD_R:
vN_ManifoldValve.fastStart();
vR_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vR_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_MANIFOLD_P;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_MANIFOLD_P:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vP_ManifoldValve.fastStop();
	IF vP_ManifoldValve.state.inOK THEN
		distep_FB_ConnectionClean:= E_ConnectionCleaningStep.MANIFOLD_R_TIMER_RESET;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.MANIFOLD_R_TIMER_RESET:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLEAN_MANIFOLD_R;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLEAN_MANIFOLD_R:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.OPEN_MANIFOLD_S;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;
END_IF


(* ################################################# *)
E_ConnectionCleaningStep.OPEN_MANIFOLD_S:
vN_ManifoldValve.fastStart();
vS_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vS_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_MANIFOLD_R;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_MANIFOLD_R:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vR_ManifoldValve.fastStop();
	IF vR_ManifoldValve.state.inOK THEN
		distep_FB_ConnectionClean:= E_ConnectionCleaningStep.MANIFOLD_S_TIMER_RESET;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.MANIFOLD_S_TIMER_RESET:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLEAN_MANIFOLD_S;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLEAN_MANIFOLD_S:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CHECK_STAGE_END;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CHECK_STAGE_END:
IF StageEnd THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN;
ELSE
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.OPEN_INLET_DRAIN;
END_IF;
(* ################################################# *)
E_ConnectionCleaningStep.STAGE_END_OPEN_INLET_DRAIN:
vD_tankInletDrain.fastStart();
CIP_output.CIP_open_drain:=FALSE;

	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_DELAY;

(* ################################################# *)
E_ConnectionCleaningStep.STAGE_END_DELAY:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_CLOSE_VALVES;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.STAGE_END_CLOSE_VALVES:
vA_MainInletValve.fastStop();
vD_tankInletDrain.fastStart();
vF_TankDrainValve.fastStop();
vN_ManifoldValve.fastStop();
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;


(* ################################################# *)
(* ################################################# *)
E_ConnectionCleaningStep.END:
state.done:= TRUE;
state.running:= FALSE;
xStartConnectionClean:= FALSE;
distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END_CLOSE_VALVES;

(* ################################################# *)
E_ConnectionCleaningStep.END_CLOSE_VALVES:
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

distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END_CLOSE_NOZZLES;

(* ################################################# *)
E_ConnectionCleaningStep.END_CLOSE_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END_DONE;

(* ################################################# *)
E_ConnectionCleaningStep.END_DONE:
distep_FB_ConnectionClean:= E_ConnectionCleaningStep.IDLE;

(* ################################################# *)
(* ################################################# *)
E_ConnectionCleaningStep.ERROR:
state.done:= TRUE;
state.running:= FALSE;
xStartConnectionClean:= FALSE;
distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END_CLOSE_VALVES;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
