__METADATA__
{
  "v3Meta": {
    "objectGuid": "1a0473ef-ecff-4f90-b9d7-fd5528b4edeb",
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
METHOD workNozzlesBlowing
VAR_INPUT
END_VAR

VAR
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_NozzlesBlowing OF

(* ################################################# *)
E_NozzlesBlowingStep.IDLE:
IF xStartNozzlesBlowing  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	iActBlowCycle := 0;
	iActOpenNozzle := 1;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.WAIT_CIP_BLOW_READY;
END_IF


(* ################################################# *)
E_NozzlesBlowingStep.WAIT_CIP_BLOW_READY:
CIP_Output.CIP_open_drain:= FALSE;
CIP_output.CIP_blow_request:=TRUE;
IF CIP_input.CIP_Route_ok AND CIP_input.CIP_BlowReady THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.RESET_TIMERS;
ELSIF NOT(xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;	
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;	
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.RESET_TIMERS:
TON_EmptyingTank(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_EmptyingTank.Q) AND NOT(TON_NozzleOpen.Q) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.SET_PRESSURE;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.SET_PRESSURE:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.WAIT_PRESSURE_OK;

(* ################################################# *)
E_NozzlesBlowingStep.WAIT_PRESSURE_OK:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.INLET_BLOW_OPEN;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;	
END_IF

(* ################################################# *)
(* Blowing of the tank inlets with tank pressure: sprayballs H, I, CIP valve T and inlet drain D open for timInletBlow (30 s),
   then closed, next tank blowing by the drain F *)
E_NozzlesBlowingStep.INLET_BLOW_OPEN:
vH_sprayBolls.fastStart ();
vI_sprayBolls.fastStart ();
vT_CIPValve.fastStart ();
vD_tankDirectInput.fastStart ();

IF vH_sprayBolls.state.outOK AND vI_sprayBolls.state.outOK AND vT_CIPValve.state.outOK AND vD_tankDirectInput.state.outOK THEN
	TON_InletBlow(IN:= FALSE);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.INLET_BLOW;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.INLET_BLOW:
TON_InletBlow(IN:= TRUE, PT:= timInletBlow);
IF TON_InletBlow.Q THEN
	TON_InletBlow(IN:= FALSE);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.INLET_BLOW_CLOSE;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.INLET_BLOW_CLOSE:
vH_sprayBolls.fastStop ();
vI_sprayBolls.fastStop ();
vT_CIPValve.fastStop ();
vD_tankDirectInput.fastStop ();

IF vH_sprayBolls.state.inOK AND vI_sprayBolls.state.inOK AND vT_CIPValve.state.inOK AND vD_tankDirectInput.state.inOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_OPEN_DRAIN;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_OPEN_DRAIN:

vF_TankDrainValve.fastStart ();

IF vF_TankDrainValve.state.outOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_TIMER_RESET;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_TIMER_RESET:
TON_TankBlow(IN:= FALSE, PT:= );
IF (NOT TON_TankBlow.Q) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_OPEN;	
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_OPEN:
TON_TankBlow(IN:= TRUE, PT:= timTankBlowOpen);
IF TON_TankBlow.Q THEN
	TON_TankBlow(IN:= FALSE, PT:= timTankBlowOpen);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_CLOSE_DRAIN;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_CLOSE_DRAIN:
vF_TankDrainValve.fastStop ();

IF vF_TankDrainValve.state.inOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_CLOSED;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_CLOSED:
TON_TankBlow(IN:= TRUE, PT:= timTankBlowClose);
IF TON_TankBlow.Q THEN
	TON_TankBlow(IN:= FALSE, PT:= timTankBlowClose);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_NEXT_CYCLE;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_NEXT_CYCLE:
iActBlowCycle := iActBlowCycle + 1;
IF iActBlowCycle >= param.iCntTankCycleBlow THEN
	iActBlowCycle := 1;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_WAIT_PRESSURE;
ELSE
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_OPEN_DRAIN;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_WAIT_PRESSURE:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_OPEN;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;	
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_OPEN:

vN_ManifoldValve.fastStart();
CASE iActBlowCycle OF
	1: vO_ManifoldValve.fastStart();
	2: vP_ManifoldValve.fastStart();
	3: vR_ManifoldValve.fastStart();
	4: vS_ManifoldValve.fastStart();
END_CASE

IF vN_ManifoldValve.state.outOK AND (vO_ManifoldValve.state.outOK OR vP_ManifoldValve.state.outOK OR vR_ManifoldValve.state.outOK OR vS_ManifoldValve.state.outOK) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_TIMER_RESET;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_TIMER_RESET:
TON_ManifoldBlow(IN:=FALSE);
IF NOT TON_ManifoldBlow.Q THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_BLOW;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_BLOW:
TON_ManifoldBlow(IN:=TRUE, PT:=timManifoldBlow);
IF TON_ManifoldBlow.Q THEN
	TON_ManifoldBlow(IN:=FALSE);
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_CLOSE;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_CLOSE:
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();

IF vO_ManifoldValve.state.inOK AND vP_ManifoldValve.state.inOK AND vR_ManifoldValve.state.inOK AND vS_ManifoldValve.state.inOK THEN
		distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_NEXT;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_NEXT:
iActBlowCycle:=iActBlowCycle+1;

IF iActBlowCycle>4 THEN
	iActBlowCycle:=1;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLES_WAIT_PRESSURE;
ELSE
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_OPEN;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.NOZZLES_WAIT_PRESSURE:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLES_OPEN_COLLECTOR;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.NOZZLES_OPEN_COLLECTOR:
vJ1_collectorDrainValve.fastStart ();
vJ2_collectorDrainValve.fastStart ();


TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_NozzleOpen.Q) AND vJ1_collectorDrainValve.state.outOK AND vJ2_collectorDrainValve.state.outOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLE_OPEN;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.NOZZLE_OPEN:
IF iActOpenNozzle <= iNrNozzlesInMachine THEN
	nozzles[iActOpenNozzle].open:= TRUE;
	nozzles[iActOpenNozzle].close:= FALSE;
	TON_NozzleOpen(IN:=TRUE, PT:=timNozzlesOpen);
	IF TON_NozzleOpen.Q THEN
		TON_NozzleOpen(IN:=FALSE, PT:=timNozzlesOpen);
		iActOpenNozzle := iActOpenNozzle + 1;
		distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLE_NEXT;
	END_IF
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.NOZZLE_NEXT:
IF iActOpenNozzle > 1 THEN
	nozzles[iActOpenNozzle-1].open:= FALSE;
	nozzles[iActOpenNozzle-1].close:= TRUE;
	IF iActOpenNozzle > iNrNozzlesInMachine THEN
		iActOpenNozzle := 1;
		distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLE_NEXT_CYCLE;
	ELSE
		distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLES_OPEN_COLLECTOR;
	END_IF
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.NOZZLE_NEXT_CYCLE:
iActBlowCycle := iActBlowCycle + 1; //counter starts at 1 (set after the manifold): iCntNozzleCycleBlow cycles, at least 1
IF iActBlowCycle > param.iCntNozzleCycleBlow THEN
	iActBlowCycle := 1;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.CLOSE_INLET_VALVE;
ELSE
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLES_OPEN_COLLECTOR;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.CLOSE_INLET_VALVE:
vA_MainInletValve.fastStop();
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.EMPTY_OPEN_NOZZLES;

(* ################################################# *)
E_NozzlesBlowingStep.EMPTY_OPEN_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;	
END_FOR
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.WAIT_TANK_EMPTY;

(* ################################################# *)
E_NozzlesBlowingStep.WAIT_TANK_EMPTY:
IF xTankEmpty THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.WAIT_AFTER_EMPTYING;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.WAIT_AFTER_EMPTYING:
TON_EmptyingTank(IN:=TRUE,pt:=timWaitAfterEmptying);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.RELEASE_PRESSURE;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.RELEASE_PRESSURE:
tankPressure.drive.releasePressure();
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.RELEASE_WAIT;

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.RELEASE_WAIT:
tankPressure.drive.releasePressure();
vO_ManifoldValve.fastStart();	// manifold ends open: pressure drops faster
vP_ManifoldValve.fastStart();
vR_ManifoldValve.fastStart();
vS_ManifoldValve.fastStart();
IF tankPressure.state.rPressureValue < 0.1 THEN	// measured tank pressure below 0.1 bar
	TON_EmptyingTank(IN:=FALSE);
	vO_ManifoldValve.fastStop();
	vP_ManifoldValve.fastStop();
	vR_ManifoldValve.fastStop();
	vS_ManifoldValve.fastStop();
	distep_FB_NozzlesBlowing:=E_NozzlesBlowingStep.PASS_420;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.PASS_420:
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.FINAL_WAIT;

(* ################################################# *)
E_NozzlesBlowingStep.FINAL_WAIT:
TON_EmptyingTank(IN:=TRUE,pt:=T#15S);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesBlowing:=E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ####################################################################################### *)
(* ################################################# *)
E_NozzlesBlowingStep.END_SET_BURKERT:
FOR inx:= 1 TO iNrNozzlesInMachine DO
	wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
	machine.vBurkPos[inx].setPosition ();	
END_FOR
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PASS_1100;


(* ####################################################################################### *)
(* ################################################# *)
E_NozzlesBlowingStep.PASS_1100:
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_CLOSE_NOZZLES;	

(* ####################################################################################### *)
(* ################################################# *)
E_NozzlesBlowingStep.END_CLOSE_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR

vA_MainInletValve.fastStop ();
vD_tankDirectInput.fastStop ();
vF_TankDrainValve.fastStop ();
vH_sprayBolls.fastStop ();
vI_sprayBolls.fastStop ();
vT_CIPValve.fastStop ();
vK_cleaningValve.fastStop();
vN_ManifoldValve.fastStop();
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_TIMER_RESET;		

(* ################################################# *)
E_NozzlesBlowingStep.END_TIMER_RESET:
TON_EmptyingTank(IN:=FALSE,pt:=T#5S);
IF (NOT TON_EmptyingTank.Q) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_WAIT;		
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.END_WAIT:
TON_EmptyingTank(IN:= TRUE,pt:=T#5S);
IF TON_EmptyingTank.Q THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_CLOSE_VALVES;		
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.END_CLOSE_VALVES:
vJ1_collectorDrainValve.fastStop ();
vJ2_collectorDrainValve.fastStop ();
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_DONE;

(* ################################################# *)
E_NozzlesBlowingStep.END_DONE:
state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesBlowing := FALSE;
CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
CIP_output.CIP_blow_request := FALSE;
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.IDLE;

(* ####################################################################################### *)
(* ################################################# *) //AIR BLOWING HELD BECAUSE OF LINE CONTROL NOT READY TO BLOW
E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE:
tankPressure.drive.releasePressure();
distep_FB_NozzlesBlowing:=E_NozzlesBlowingStep.PAUSE_WAIT_BLOW_READY;

(* ################################################# *)
E_NozzlesBlowingStep.PAUSE_WAIT_BLOW_READY:
IF CIP_input.CIP_BlowReady THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_SET_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;	
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.PAUSE_SET_PRESSURE:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_WAIT_PRESSURE;

(* ################################################# *)
E_NozzlesBlowingStep.PAUSE_WAIT_PRESSURE:
IF (NOT tankPressure.state.xPressureValueOk) THEN
	vN_ManifoldValve.fastStop ();
END_IF
IF tankPressure.state.xPressureValueOk THEN
	vN_ManifoldValve.fastStart ();
	distep_FB_NozzlesBlowing:= distep_prev_step;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.PAUSE_RELEASE_PRESSURE;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;	
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.ERROR:
state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesBlowing:= FALSE;
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;

END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
