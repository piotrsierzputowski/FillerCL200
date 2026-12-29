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
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.RESET_TIMERS;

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
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;	
END_IF

(* ################################################# *)
(* Blowing of the tank inlets with tank pressure: CIP valve T (sprayballs) and inlet drain D open for timInletBlow (30 s),
   then closed, next tank blowing by the drain F *)
E_NozzlesBlowingStep.INLET_BLOW_OPEN:
vT_V2_CIPValve.fastStart ();
vD_V6_inletDrainValve.fastStart ();

IF vT_V2_CIPValve.state.outOK AND vD_V6_inletDrainValve.state.outOK THEN
	TON_InletBlow(IN:= FALSE);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.INLET_BLOW;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.INLET_BLOW:
TON_InletBlow(IN:= TRUE, PT:= timInletBlow);
IF TON_InletBlow.Q THEN
	TON_InletBlow(IN:= FALSE);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.INLET_BLOW_CLOSE;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.INLET_BLOW_CLOSE:
vT_V2_CIPValve.fastStop ();
vD_V6_inletDrainValve.fastStop ();

IF vT_V2_CIPValve.state.inOK AND vD_V6_inletDrainValve.state.inOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_OPEN_DRAIN;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_OPEN_DRAIN:

vF_V4_TankDrainValve.fastStart ();

IF vF_V4_TankDrainValve.state.outOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_TIMER_RESET;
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
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_CLOSE_DRAIN:
vF_V4_TankDrainValve.fastStop ();

IF vF_V4_TankDrainValve.state.inOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_CLOSED;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.TANK_BLOW_CLOSED:
TON_TankBlow(IN:= TRUE, PT:= timTankBlowClose);
IF TON_TankBlow.Q THEN
	TON_TankBlow(IN:= FALSE, PT:= timTankBlowClose);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.TANK_BLOW_NEXT_CYCLE;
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
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;	
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_OPEN:

vN_V25_ManifoldValve.fastStart();
CASE iActBlowCycle OF
	1: vO_V26_ManifoldValve.fastStart();
	2: vP_V27_ManifoldValve.fastStart();
	3: vR_V28_ManifoldValve.fastStart();
	4: vS_V29_ManifoldValve.fastStart();
END_CASE

IF vN_V25_ManifoldValve.state.outOK AND (vO_V26_ManifoldValve.state.outOK OR vP_V27_ManifoldValve.state.outOK OR vR_V28_ManifoldValve.state.outOK OR vS_V29_ManifoldValve.state.outOK) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_TIMER_RESET;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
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
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_CLOSE:
vO_V26_ManifoldValve.fastStop();
vP_V27_ManifoldValve.fastStop();
vR_V28_ManifoldValve.fastStop();
vS_V29_ManifoldValve.fastStop();

IF vO_V26_ManifoldValve.state.inOK AND vP_V27_ManifoldValve.state.inOK AND vR_V28_ManifoldValve.state.inOK AND vS_V29_ManifoldValve.state.inOK THEN
		distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_NEXT;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.MANIFOLD_NEXT:
iActBlowCycle:=iActBlowCycle+1;

IF iActBlowCycle > NR_MANIFOLD_SECTIONS THEN
	iActBlowCycle:=1;
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLES_WAIT_PRESSURE;
ELSE
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.MANIFOLD_OPEN;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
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
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.NOZZLES_OPEN_COLLECTOR:
vJ1_V10_collectorDrainValve.fastStart ();
vJ2_V11_collectorDrainValve.fastStart ();


TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_NozzleOpen.Q) AND vJ1_V10_collectorDrainValve.state.outOK AND vJ2_V11_collectorDrainValve.state.outOK THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.NOZZLE_OPEN;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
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
vA_V1_MainInletValve.fastStop();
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
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.WAIT_AFTER_EMPTYING:
TON_EmptyingTank(IN:=TRUE,pt:=timWaitAfterEmptying);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.RELEASE_PRESSURE;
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
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.RELEASE_WAIT:
tankPressure.drive.releasePressure();
vO_V26_ManifoldValve.fastStart();	// manifold ends open: pressure drops faster
vP_V27_ManifoldValve.fastStart();
vR_V28_ManifoldValve.fastStart();
vS_V29_ManifoldValve.fastStart();
IF tankPressure.state.rPressureValue < TANK_PRESSURE_RELEASED THEN
	TON_EmptyingTank(IN:=FALSE);
	vO_V26_ManifoldValve.fastStop();
	vP_V27_ManifoldValve.fastStop();
	vR_V28_ManifoldValve.fastStop();
	vS_V29_ManifoldValve.fastStop();
	distep_FB_NozzlesBlowing:=E_NozzlesBlowingStep.PASS_420;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
END_IF	

(* ################################################# *)
E_NozzlesBlowingStep.PASS_420:
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.FINAL_WAIT;

(* ################################################# *)
E_NozzlesBlowingStep.FINAL_WAIT:
TON_EmptyingTank(IN:=TRUE,PT:= TIM_FINAL_WAIT);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesBlowing:=E_NozzlesBlowingStep.END_SET_BURKERT;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.ERROR;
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

vA_V1_MainInletValve.fastStop ();
vD_V6_inletDrainValve.fastStop ();
vF_V4_TankDrainValve.fastStop ();
vT_V2_CIPValve.fastStop ();
vK_V9_cleaningValve.fastStop();
vN_V25_ManifoldValve.fastStop();
vO_V26_ManifoldValve.fastStop();
vP_V27_ManifoldValve.fastStop();
vR_V28_ManifoldValve.fastStop();
vS_V29_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_TIMER_RESET;		

(* ################################################# *)
E_NozzlesBlowingStep.END_TIMER_RESET:
TON_EmptyingTank(IN:=FALSE,PT:= TIM_END_WAIT);
IF (NOT TON_EmptyingTank.Q) THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_WAIT;		
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.END_WAIT:
TON_EmptyingTank(IN:= TRUE,PT:= TIM_END_WAIT);
IF TON_EmptyingTank.Q THEN
	distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_CLOSE_VALVES;		
END_IF

(* ################################################# *)
E_NozzlesBlowingStep.END_CLOSE_VALVES:
vJ1_V10_collectorDrainValve.fastStop ();
vJ2_V11_collectorDrainValve.fastStop ();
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
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.IDLE;

(* ####################################################################################### *)
(* ################################################# *)
E_NozzlesBlowingStep.ERROR:
state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesBlowing:= FALSE;
distep_FB_NozzlesBlowing:= E_NozzlesBlowingStep.END_SET_BURKERT;

END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
