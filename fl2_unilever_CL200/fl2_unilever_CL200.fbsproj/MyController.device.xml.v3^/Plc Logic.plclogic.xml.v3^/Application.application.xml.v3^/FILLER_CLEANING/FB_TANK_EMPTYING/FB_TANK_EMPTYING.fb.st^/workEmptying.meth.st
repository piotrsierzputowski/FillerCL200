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
CIP_output.CIP_return_pump_cmd:=TRUE;
CIP_output.CIP_purge_request:=TRUE;
IF CIP_input.CIP_Route_ok  AND CIP_input.CIP_Purge_ready THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_PRESSURE_LOW;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_PRESSURE_LOW:
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.SET_PRESSURE;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.SET_PRESSURE:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_PRESSURE_OK;

(* ################################################# *)
E_TankEmptyingStep.WAIT_PRESSURE_OK:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.OPEN_DRAIN_VALVES;
ELSIF (NOT xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;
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
vN_ManifoldValve.fastStop();
vA_MainInletValve.fastStart ();
vF_TankDrainValve.fastStart ();

IF vF_TankDrainValve.state.outOk AND vA_MainInletValve.state.outOK THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_TIMER_RESET;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.DRAIN_TIMER_RESET:
TON_DrainingByDrain(IN:= FALSE, PT:= );
IF (NOT TON_DrainingByDrain.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_SET_PRESSURE;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.DRAIN_SET_PRESSURE:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
END_IF
distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_BY_DRAIN;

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
vA_MainInletValve.fastStop ();

IF vA_MainInletValve.state.inOK THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.EMPTY_TIMER_RESET;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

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
vF_TankDrainValve.fastStop();
vO_ManifoldValve.fastStart();
vP_ManifoldValve.fastStart();
vR_ManifoldValve.fastStart();
vS_ManifoldValve.fastStart();
vN_ManifoldValve.fastStart();
vJ1_collectorDrainValve.fastStart ();
vJ2_collectorDrainValve.fastStart ();

IF vF_TankDrainValve.state.inOK AND vJ1_collectorDrainValve.state.outOk AND vJ2_collectorDrainValve.state.outOk AND vN_ManifoldValve.state.outOK THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.OPEN_NOZZLES;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF

(* ################################################# *)
E_TankEmptyingStep.OPEN_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;	
END_FOR
xAllNozzleOpen:= nozzles[1].opened AND nozzles[2].opened AND nozzles[3].opened AND nozzles[4].opened AND
					nozzles[5].opened AND nozzles[6].opened AND nozzles[7].opened AND nozzles[8].opened AND
				nozzles[9].opened AND nozzles[10].opened AND nozzles[11].opened AND nozzles[12].opened AND
					nozzles[13].opened AND nozzles[14].opened AND nozzles[15].opened AND nozzles[16].opened AND
				nozzles[17].opened AND nozzles[18].opened AND nozzles[19].opened AND nozzles[20].opened AND
					nozzles[21].opened AND nozzles[22].opened AND nozzles[23].opened AND nozzles[24].opened AND
				nozzles[25].opened AND nozzles[26].opened AND nozzles[27].opened AND nozzles[28].opened AND
					nozzles[29].opened AND nozzles[30].opened AND nozzles[31].opened AND nozzles[32].opened;
IF xAllNozzleOpen THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.DRAIN_BY_NOZZLES;
ELSIF (NOT xTankStartEmptying) OR xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;
END_IF
				
(* ################################################# *)
E_TankEmptyingStep.DRAIN_BY_NOZZLES:
IF CIP_input.CIP_Purge_ready THEN
	FOR idx:= 1 TO iNrNozzlesInMachine DO
		nozzles[idx].open:= TRUE;
		nozzles[idx].close:= FALSE;	
	END_FOR
ELSE
	FOR idx:= 1 TO iNrNozzlesInMachine DO
		nozzles[idx].open:= FALSE;
		nozzles[idx].close:= TRUE;	
	END_FOR
END_IF

TON_DrainingByNozzle(IN:= CIP_input.CIP_Purge_ready, PT:= timDrainingByNozzle);
IF TON_DrainingByNozzle.Q THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.PASS_340;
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
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.MANIFOLD_TIMER_RESET;
ELSIF NOT(xTankStartEmptying) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_STOP_VALVES;	
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.MANIFOLD_TIMER_RESET:
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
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
CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN_2;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_DRAIN_VALVE_OPEN_2:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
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
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.WAIT_DRAIN_VALVE_CLOSED;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.WAIT_DRAIN_VALVE_CLOSED:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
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
vA_MainInletValve.fastStop ();
vD_tankDirectInput.fastStop ();
vF_TankDrainValve.fastStop ();
vE_inletDrainValve.fastStop ();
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
CIP_output.CIP_purge_request:=FALSE;

distep_FB_TankEmptying:= E_TankEmptyingStep.END_CLOSE_NOZZLES;

(* ################################################# *)
E_TankEmptyingStep.END_CLOSE_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_TankEmptying:= E_TankEmptyingStep.END_CIP_OFF;

(* ################################################# *)
E_TankEmptyingStep.END_CIP_OFF:
CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
TON_WaitForPressurInManifoldOff (IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForPressurInManifoldOff.Q) THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_WAIT_DRAIN_VALVE;	
END_IF

(* ################################################# *)
E_TankEmptyingStep.END_WAIT_DRAIN_VALVE:
TON_WaitForPressurInManifoldOff (IN:= TRUE, PT:= T#30S, Q=> , ET=> );
IF TON_WaitForPressurInManifoldOff.Q THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_DONE;	
ELSIF draingValveOpen THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.END_DONE;		
ELSIF xAlarm THEN
	distep_FB_TankEmptying:= E_TankEmptyingStep.ERROR;	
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
