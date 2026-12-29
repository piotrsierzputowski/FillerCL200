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
IF CIP_DrainValveOpen THEN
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
vN_V25_ManifoldValve.fastStop();
vD_V6_tankInletDrain.fastStart();

IF vD_V6_tankInletDrain.state.outOK THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_INLET_VALVE;
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;		
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_INLET_VALVE:
TON_ConnectionCleaning(IN:= TRUE, PT:= TIM_STAGE_DELAY);
IF TON_ConnectionCleaning.Q THEN
	vA_V1_MainInletValve.fastStop();
	vN_V25_ManifoldValve.fastStop();
	vO_V26_ManifoldValve.fastStop();
	vP_V27_ManifoldValve.fastStop();
	vR_V28_ManifoldValve.fastStop();
	vS_V29_ManifoldValve.fastStop();


	IF vA_V1_MainInletValve.state.inOK THEN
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

IF CIP_input.CIP_running AND CIP_input.CIP_remaining_time > 0 THEN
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
vF_V4_TankDrainValve.fastStart();
vA_V1_MainInletValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vF_V4_TankDrainValve.state.outOK AND vA_V1_MainInletValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_INLET_DRAIN;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_INLET_DRAIN:
TON_ConnectionCleaning(IN:= TRUE, PT:= TIM_STAGE_DELAY);
IF TON_ConnectionCleaning.Q THEN
	vD_V6_tankInletDrain.fastStop();


	IF vD_V6_tankInletDrain.state.inOK THEN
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
	vF_V4_TankDrainValve.fastStop();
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
vN_V25_ManifoldValve.fastStart();
vO_V26_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_V25_ManifoldValve.state.outOK AND vO_V26_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_DRAIN;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_DRAIN:
TON_ConnectionCleaning(IN:= TRUE, PT:= TIM_STAGE_DELAY);
IF TON_ConnectionCleaning.Q THEN
	vF_V4_TankDrainValve.fastStop();
	IF vF_V4_TankDrainValve.state.inOK THEN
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
vP_V27_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_V25_ManifoldValve.state.outOK AND vP_V27_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_MANIFOLD_O;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_MANIFOLD_O:
TON_ConnectionCleaning(IN:= TRUE, PT:= TIM_STAGE_DELAY);
IF TON_ConnectionCleaning.Q THEN
	vO_V26_ManifoldValve.fastStop();
	IF vO_V26_ManifoldValve.state.inOK THEN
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
vN_V25_ManifoldValve.fastStart();
vR_V28_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_V25_ManifoldValve.state.outOK AND vR_V28_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_MANIFOLD_P;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_MANIFOLD_P:
TON_ConnectionCleaning(IN:= TRUE, PT:= TIM_STAGE_DELAY);
IF TON_ConnectionCleaning.Q THEN
	vP_V27_ManifoldValve.fastStop();
	IF vP_V27_ManifoldValve.state.inOK THEN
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
vN_V25_ManifoldValve.fastStart();
vS_V29_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_V25_ManifoldValve.state.outOK AND vS_V29_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.CLOSE_MANIFOLD_R;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.CLOSE_MANIFOLD_R:
TON_ConnectionCleaning(IN:= TRUE, PT:= TIM_STAGE_DELAY);
IF TON_ConnectionCleaning.Q THEN
	vR_V28_ManifoldValve.fastStop();
	IF vR_V28_ManifoldValve.state.inOK THEN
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
vD_V6_tankInletDrain.fastStart();

	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_DELAY;

(* ################################################# *)
E_ConnectionCleaningStep.STAGE_END_DELAY:
TON_ConnectionCleaning(IN:= TRUE, PT:= TIM_STAGE_DELAY);
IF TON_ConnectionCleaning.Q THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= E_ConnectionCleaningStep.STAGE_END_CLOSE_VALVES;
END_IF

(* ################################################# *)
E_ConnectionCleaningStep.STAGE_END_CLOSE_VALVES:
vA_V1_MainInletValve.fastStop();
vD_V6_tankInletDrain.fastStart();
vF_V4_TankDrainValve.fastStop();
vN_V25_ManifoldValve.fastStop();
vO_V26_ManifoldValve.fastStop();
vP_V27_ManifoldValve.fastStop();
vR_V28_ManifoldValve.fastStop();
vS_V29_ManifoldValve.fastStop();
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
