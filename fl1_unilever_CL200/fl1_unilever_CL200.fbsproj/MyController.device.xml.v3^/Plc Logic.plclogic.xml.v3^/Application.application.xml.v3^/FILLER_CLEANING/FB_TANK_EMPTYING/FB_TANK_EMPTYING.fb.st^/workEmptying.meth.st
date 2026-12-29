__METADATA__
{
  "v3Meta": {
    "objectGuid": "7cd60f53-defe-48df-9c4a-8c342157316c",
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
METHOD workEmptying
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_TankEmptying OF

(* ################################################# *)
E_TankEmptyingStep.IDLE:
IF xTankStartEmptying  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_CIP_PURGE_READY;
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_CIP_PURGE_READY:
CIP_output.CIP_purge_request:=TRUE;
IF CIP_input.CIP_Purge_ready THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_PRESSURE_LOW;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_PRESSURE_LOW:
IF tankPressure.state.rPressureValue < TANK_PRESSURE_RELEASED THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.OPEN_DRAIN_VALVES;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.SELECT_DRAIN_MODE:
IF (param.timeDrainingByDrain > 0) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.OPEN_DRAIN_VALVES;
ELSE
	IF param.timeTankEmptying > 0 THEN
		distep_FB_TankEmptying:= E_TankEmptyingStep.CLOSE_INLET_VALVE;
	ELSE
		distep_FB_TankEmptying:= E_TankEmptyingStep.NOZZLE_TIMER_RESET;
	END_IF
END_IF 

(* ################################################################### *)
// draining by drain
(* ################################################# *)
E_TankEmptyingStep.OPEN_DRAIN_VALVES:
// drain time 0: the draining stage is skipped, A stays closed, F opens for the emptying of the tank
vN_V25_ManifoldValve.fastStop();
vF_V4_TankDrainValve.fastStart ();
IF param.timeDrainingByDrain > 0 THEN
	vA_V1_MainInletValve.fastStart ();
END_IF

IF vF_V4_TankDrainValve.state.outOk AND (param.timeDrainingByDrain <= 0) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.CLOSE_INLET_VALVE;
ELSIF vF_V4_TankDrainValve.state.outOk AND vA_V1_MainInletValve.state.outOK THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_TIMER_RESET;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.DRAIN_TIMER_RESET:
TON_DrainingByDrain(IN:= FALSE, PT:= );
IF (NOT TON_DrainingByDrain.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_BY_DRAIN;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.DRAIN_BY_DRAIN:
TON_DrainingByDrain(IN:= CIP_input.CIP_Purge_ready, PT:= timDrainingByDrain);

IF (*xTankEmpty AND*) TON_DrainingByDrain.Q THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.CLOSE_INLET_VALVE;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################################### *)
// draining tank
(* ################################################# *)
E_TankEmptyingStep.CLOSE_INLET_VALVE:
vA_V1_MainInletValve.fastStop ();

IF vA_V1_MainInletValve.state.inOK THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.SET_PRESSURE;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.SET_PRESSURE:
// pressure only now: during the draining through F the liquid has to flow from the pipeline into the tank.
// No wait for the pressure: F is open, an empty tank would never reach the set value.
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_TankEmptying:= E_TankEmptyingStep.EMPTY_TIMER_RESET;

(* ################################################# *)
E_TankEmptyingStep.EMPTY_TIMER_RESET:
TON_EmptyingTank(IN:= FALSE, PT:= );
IF (NOT TON_EmptyingTank.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.EMPTY_TIMER_RESET_2;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.EMPTY_TIMER_RESET_2:
TON_EmptyingTank(IN:= FALSE, PT:= timTankEmptying);
IF NOT(TON_EmptyingTank.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.EMPTY_TANK;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.EMPTY_TANK:
TON_EmptyingTank(IN:= xTankEmpty AND CIP_input.CIP_Purge_ready, PT:= timTankEmptying);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:= FALSE, PT:= timTankEmptying);
	distep_FB_TankEmptying:= E_TankEmptyingStep.NOZZLE_TIMER_RESET;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################################### *)
// draining by Nozzle 
(* ################################################# *)
E_TankEmptyingStep.NOZZLE_TIMER_RESET:
TON_DrainingByNozzle(IN:= FALSE, PT:= );
IF (NOT TON_DrainingByNozzle.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.OPEN_MANIFOLD_VALVES;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.OPEN_MANIFOLD_VALVES:
vF_V4_TankDrainValve.fastStop();
vN_V25_ManifoldValve.fastStart();
vJ1_V10_collectorDrainValve.fastStart ();
vJ2_V11_collectorDrainValve.fastStart ();

IF vF_V4_TankDrainValve.state.inOK AND vJ1_V10_collectorDrainValve.state.outOk AND vJ2_V11_collectorDrainValve.state.outOk AND vN_V25_ManifoldValve.state.outOK THEN
	iDrainSection := 1;
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_SECTION_OPEN;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################################### *)
// draining manifold sections one by one: N+O, N+P, N+R, N+S, each for timDrainingBySection
(* ################################################# *)
E_TankEmptyingStep.DRAIN_SECTION_OPEN:
CASE iDrainSection OF
	1: vO_V26_ManifoldValve.fastStart();
	2: vP_V27_ManifoldValve.fastStart();
	3: vR_V28_ManifoldValve.fastStart();
	4: vS_V29_ManifoldValve.fastStart();
END_CASE
TON_DrainingBySection(IN:= FALSE);

IF (iDrainSection = 1 AND vO_V26_ManifoldValve.state.outOK) OR
	(iDrainSection = 2 AND vP_V27_ManifoldValve.state.outOK) OR
	(iDrainSection = 3 AND vR_V28_ManifoldValve.state.outOK) OR
	(iDrainSection = 4 AND vS_V29_ManifoldValve.state.outOK) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_SECTION;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.DRAIN_SECTION:
TON_DrainingBySection(IN:= CIP_input.CIP_Purge_ready, PT:= timDrainingBySection);
IF TON_DrainingBySection.Q THEN
	TON_DrainingBySection(IN:= FALSE);
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_SECTION_CLOSE;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.DRAIN_SECTION_CLOSE:
CASE iDrainSection OF
	1: vO_V26_ManifoldValve.fastStop();
	2: vP_V27_ManifoldValve.fastStop();
	3: vR_V28_ManifoldValve.fastStop();
	4: vS_V29_ManifoldValve.fastStop();
END_CASE

IF (iDrainSection = 1 AND vO_V26_ManifoldValve.state.inOK) OR
	(iDrainSection = 2 AND vP_V27_ManifoldValve.state.inOK) OR
	(iDrainSection = 3 AND vR_V28_ManifoldValve.state.inOK) OR
	(iDrainSection = 4 AND vS_V29_ManifoldValve.state.inOK) THEN
	iDrainSection := iDrainSection + 1;
	IF iDrainSection > NR_MANIFOLD_SECTIONS THEN
		iDrainSection := 1;
		iDrainNozzle := 1;
		distep_FB_TankEmptying:= E_TankEmptyingStep.OPEN_NOZZLES;
	ELSE
		distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_SECTION_OPEN;
	END_IF
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################################### *)
// draining by nozzles one by one, each for timDrainingByNozzle
(* ################################################# *)
E_TankEmptyingStep.OPEN_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= (idx = iDrainNozzle);
	nozzles[idx].close:= (idx <> iDrainNozzle);
END_FOR
TON_DrainingByNozzle(IN:= FALSE);

IF nozzles[iDrainNozzle].opened THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_BY_NOZZLES;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF
				
(* ################################################# *)
E_TankEmptyingStep.DRAIN_BY_NOZZLES:
// current nozzle open only while CIP is ready for purge, time counts only then
nozzles[iDrainNozzle].open:= CIP_input.CIP_Purge_ready;
nozzles[iDrainNozzle].close:= NOT CIP_input.CIP_Purge_ready;

TON_DrainingByNozzle(IN:= CIP_input.CIP_Purge_ready, PT:= timDrainingByNozzle);
IF TON_DrainingByNozzle.Q THEN
	TON_DrainingByNozzle(IN:= FALSE);
	TON_NozzleCloseDelay(IN:= FALSE);
	distep_FB_TankEmptying:= E_TankEmptyingStep.NOZZLE_CLOSE;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.NOZZLE_CLOSE:
nozzles[iDrainNozzle].open:= FALSE;
nozzles[iDrainNozzle].close:= TRUE;

TON_NozzleCloseDelay(IN:= TRUE, PT:= TIM_NOZZLE_CLOSE);
IF TON_NozzleCloseDelay.Q THEN
	TON_NozzleCloseDelay(IN:= FALSE);
	iDrainNozzle := iDrainNozzle + 1;
	IF iDrainNozzle > iNrNozzlesInMachine THEN
		iDrainNozzle := 1;
		distep_FB_TankEmptying:= E_TankEmptyingStep.PASS_340;
	ELSE
		distep_FB_TankEmptying:= E_TankEmptyingStep.OPEN_NOZZLES;
	END_IF
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.PASS_340:
distep_FB_TankEmptying:= E_TankEmptyingStep.STOP_PRESSURE;

(* ################################################# *)
E_TankEmptyingStep.STOP_PRESSURE:
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_PRESSURE_RELEASED;

(* ################################################# *)
E_TankEmptyingStep.WAIT_PRESSURE_RELEASED:
IF tankPressure.state.rPressureValue < TANK_PRESSURE_RELEASED THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.MANIFOLD_TIMER_RESET;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.MANIFOLD_TIMER_RESET:
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF draingValveOpen THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.CIP_OFF;	
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.CIP_OFF:
CIP_output.CIP_purge_request:=FALSE;
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN_2;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN_2:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF draingValveOpen THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.TIMER_RESET_2;	
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.TIMER_RESET_2:
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_DRAIN_VALVE_CLOSED;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_DRAIN_VALVE_CLOSED:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
ELSIF (NOT draingValveOpen) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.CIP_OFF;	
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################################### *)
(* ################################################# *)
E_TankEmptyingStep.END_STOP_VALVES:
vA_V1_MainInletValve.fastStop ();
vD_V6_inletDrainValve.fastStop ();
vF_V4_TankDrainValve.fastStop ();
vE_inletDrainValve.fastStop ();
vK_V9_cleaningValve.fastStop();
vN_V25_ManifoldValve.fastStop();
vO_V26_ManifoldValve.fastStop();
vP_V27_ManifoldValve.fastStop();
vR_V28_ManifoldValve.fastStop();
vS_V29_ManifoldValve.fastStop();

tankPressure.drive.stop();
tankPressure.drive.releasePressure();

CIP_output.CIP_purge_request:=FALSE;

TON_CollectorRelease(IN:= FALSE);
IF xEmergencyOk AND ((NOT xTankStartEmptying) OR xAlarm) AND (vJ1_V10_collectorDrainValve.state.out OR vJ2_V11_collectorDrainValve.state.out) THEN
	// stop / alarm while the collector is in use
	distep_FB_TankEmptying:= E_TankEmptyingStep.COLLECTOR_RELEASE;
ELSE
	vJ1_V10_collectorDrainValve.fastStop ();
	vJ2_V11_collectorDrainValve.fastStop ();
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_CLOSE_NOZZLES;
END_IF

(* ################################################# *)
(* Stop / alarm with emergency OK: release the pressure of the cleaning collector (between J1, J2 valves and nozzles)
   before the sealing is released - nozzles closed, J1, J2 open for 10 s. No emergency: close at once. *)
E_TankEmptyingStep.COLLECTOR_RELEASE:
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
	vJ1_V10_collectorDrainValve.fastStop ();
	vJ2_V11_collectorDrainValve.fastStop ();
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_CLOSE_NOZZLES;
END_IF


(* ################################################# *)
E_TankEmptyingStep.END_CLOSE_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_TankEmptying:= E_TankEmptyingStep.END_CIP_OFF;

(* ################################################# *)
E_TankEmptyingStep.END_CIP_OFF:
CIP_output.CIP_purge_request:=FALSE;
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_WAIT_DRAIN_VALVE;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.END_WAIT_DRAIN_VALVE:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= TIM_DRAIN_VALVE_MAX, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_DONE;	
ELSIF draingValveOpen THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_DONE;		
ELSIF xAlarm THEN	// valves already closed: finish, do not go back to ERROR
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_DONE;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.END_DONE:
state.done:= TRUE;
state.running:= FALSE;
xTankStartEmptying:= FALSE;
distep_FB_TankEmptying:= E_TankEmptyingStep.IDLE;

(* ################################################# *)
E_TankEmptyingStep.ERROR:
state.done:= TRUE;
state.running:= FALSE;
xTankStartEmptying:= FALSE;
distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
