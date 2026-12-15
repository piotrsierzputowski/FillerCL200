__METADATA__
{
  "v3Meta": {
    "objectGuid": "9a93e367-5ac5-440a-a0ef-1e9d2e7fae17",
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
METHOD workTankCleaning
VAR_INPUT
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_TankCleaning OF

(* ################################################# *)
E_TankCleaningStep.IDLE:
IF xStartTankCleaning  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	iActSprayballCycle := 0;
	distep_FB_TankCleaning:= E_TankCleaningStep.WAIT_CIP_READY;	
END_IF

(* ################################################# *)
E_TankCleaningStep.WAIT_CIP_READY:
IF CIP_input.CIP_Stage <> 1 THEN
	CIP_Output.CIP_open_drain := TRUE;
	CIP_output.CIP_blow_request:= FALSE;
ELSE
	CIP_Output.CIP_open_drain := FALSE;
	CIP_output.CIP_blow_request:= TRUE;
END_IF
	
IF CIP_input.CIP_Route_ok AND CIP_input.CIP_Ready AND ((CIP_input.CIP_Stage <> 1 AND CIP_DrainValveOpen) OR (CIP_input.CIP_Stage = 1 AND CIP_input.CIP_BlowReady)) THEN
	CIP_output.CIP_ready_next_stage:=FALSE;
	distep_FB_TankCleaning:= E_TankCleaningStep.PASS_10;
ELSIF NOT(xStartTankCleaning) THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.END;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_TankCleaningStep.PASS_10:
distep_FB_TankCleaning:= E_TankCleaningStep.WAIT_PRESSURE_LOW;

(* ################################################# *)
E_TankCleaningStep.WAIT_PRESSURE_LOW:
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.RESET_TIMERS;
ELSIF NOT(xStartTankCleaning) THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.END;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_TankCleaningStep.RESET_TIMERS:
TON_VentingValveCleaning(IN:= FALSE, PT:= , Q=> , ET=> );
TON_VentingValveCleaningDelay(IN:= FALSE, PT:= , Q=> , ET=> );
TON_EmptyingTank(IN:= FALSE, PT:= , Q=> , ET=> );
TON_Sprayball(IN:= FALSE, PT:= , Q=> , ET=> );
TON_SprayballBreak(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_VentingValveCleaning.Q) AND NOT(TON_EmptyingTank.Q) AND NOT(TON_Sprayball.Q) AND NOT(TON_SprayballBreak.Q) AND 
	NOT(TON_VentingValveCleaningDelay.Q) THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.CIP_SUPPLY_ON;	
END_IF
 
(* ################################################# *)
E_TankCleaningStep.CIP_SUPPLY_ON:
CIP_output.CIP_supply:=TRUE;
CIP_output.CIP_return_pump_cmd:=TRUE;
distep_FB_TankCleaning:= E_TankCleaningStep.SPRAYBALLS_CLEAN;
IF NOT(xStartTankCleaning) THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
(* ################################################# *)
E_TankCleaningStep.SPRAY_START:
vN_ManifoldValve.fastStop();
vF_TankDrainValve.fastStart();
vK_cleaningValve.fastStart();
vT_CIPValve.fastStart();
IF vT_CIPValve.state.outOK AND vK_cleaningValve.state.outOK AND vN_ManifoldValve.state.inOK THEN
	CIP_output.CIP_ready:=TRUE;
	CIP_output.CIP_open_drain:=FALSE;
	IF CIP_input.CIP_running THEN
		distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_I_STOP;
	END_IF
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

(* ################################################# *)
E_TankCleaningStep.SPRAY_I_STOP:
TON_Sprayball(IN:=TRUE,PT:=T#200MS);
IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:=FALSE);
	vI_sprayBolls.fastStop();
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_VENTING_VALVE;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;
END_IF;

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
E_TankCleaningStep.SPRAY_VENTING_VALVE:
TON_Sprayball(IN:= TRUE, PT:= timVentingValveCleaning);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_H_OPEN;
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
E_TankCleaningStep.SPRAY_H_OPEN:
vH_sprayBolls.fastStart();

IF vT_CIPValve.state.outOK AND vH_sprayBolls.state.outOK THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_K_STOP;
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
E_TankCleaningStep.SPRAY_K_STOP:
TON_Sprayball(IN:=TRUE,PT:=T#100ms);
IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:=FALSE);
	vK_cleaningValve.fastStop();
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_H;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;
END_IF;

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
E_TankCleaningStep.SPRAY_H:
TON_VentingValveCleaning(IN:= TRUE, PT:= timSprayballDuration);

IF TON_VentingValveCleaning.Q THEN
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_I_OPEN;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;		
ELSIF NOT xStartTankCleaning THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF
(* ################################################# *)
E_TankCleaningStep.SPRAY_I_OPEN:
vI_sprayBolls.fastStart();

IF vT_CIPValve.state.outOK AND vI_sprayBolls.state.outOK THEN
	CIP_output.CIP_ready:=TRUE;
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_H_STOP;
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
E_TankCleaningStep.SPRAY_H_STOP:
TON_Sprayball(IN:=TRUE,PT:=T#1S);
IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:=FALSE);
	vH_sprayBolls.fastStop();
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_I;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;
END_IF;

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

E_TankCleaningStep.SPRAY_I:
TON_Sprayball(IN:= TRUE, PT:= timSprayballDuration);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_NEXT_CYCLE;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;		
ELSIF NOT xStartTankCleaning THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF
(* ################################################# *)
E_TankCleaningStep.SPRAY_NEXT_CYCLE:
tankPressure.drive.stop();
iActSprayballCycle := iActSprayballCycle + 1;
IF StageEnd THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.OPEN_INLET_DRAIN;
ELSE
	distep_FB_TankCleaning:= E_TankCleaningStep.SPRAY_START;
END_IF

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

(* ################################################# *)
E_TankCleaningStep.SPRAYBALLS_CLEAN:

vN_ManifoldValve.fastStop();
vF_TankDrainValve.fastStart();
vH_sprayBolls.fastStart();
vI_sprayBolls.fastStart();
vT_CIPValve.fastStart();
IF vT_CIPValve.state.outOK AND vF_TankDrainValve.state.outOK AND vH_sprayBolls.state.outOK AND vI_sprayBolls.state.outOK AND vN_ManifoldValve.state.inOK THEN
	CIP_output.CIP_ready:=TRUE;
	CIP_output.CIP_open_drain:=FALSE;
	vD_tankInletDrain.fastStop();
END_IF

TON_VentingValveCleaning(IN:= vK_cleaningValve.state.out, PT:= T#400MS);
TON_VentingValveCleaningDelay(IN:= NOT vK_cleaningValve.state.out, PT:= timSprayballBreakDuration);

IF TON_VentingValveCleaning.Q THEN
	vK_cleaningValve.fastStop();
END_IF
IF TON_VentingValveCleaningDelay.Q THEN
	vK_cleaningValve.fastStart();
END_IF

IF StageEnd THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.OPEN_INLET_DRAIN;
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	TON_VentingValveCleaningDelay(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
(* ################################################# *)
E_TankCleaningStep.OPEN_INLET_DRAIN:
vD_tankInletDrain.fastStart();
CIP_output.CIP_open_drain:=FALSE;

TON_Sprayball(IN:= TRUE, PT:=T#1S);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.CLOSE_SPRAY_VALVES;
END_IF

(* ################################################# *)
E_TankCleaningStep.CLOSE_SPRAY_VALVES:

vH_sprayBolls.fastStop();
vI_sprayBolls.fastStop();
vK_cleaningValve.fastStop();
vT_CIPValve.fastStop();

distep_FB_TankCleaning:= E_TankCleaningStep.PASS_500;

(* ################################################# *)

(* ################################################# *)
(* ################################################# *)
E_TankCleaningStep.PASS_500:
	distep_FB_TankCleaning:= E_TankCleaningStep.CLOSE_SPRAY_VALVES_2;

(* ################################################# *)
E_TankCleaningStep.CLOSE_SPRAY_VALVES_2:
vH_sprayBolls.fastStop();
vI_sprayBolls.fastStop();
vK_cleaningValve.fastStop ();
vT_CIPValve.fastStop();
distep_FB_TankCleaning:= E_TankCleaningStep.SET_PRESSURE;//attempt to blow out condensate 530;//505; skip emptying tank because next step is nozzle cleaning

(* ################################################# *)
E_TankCleaningStep.SET_PRESSURE:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
END_IF
distep_FB_TankCleaning:= E_TankCleaningStep.WAIT_AFTER_EMPTYING;

(* ################################################# *)
E_TankCleaningStep.WAIT_TANK_EMPTY:
IF xTankEmpty THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.WAIT_AFTER_EMPTYING;
ELSIF (NOT xStartTankCleaning) THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.END;
ELSIF xAlarm  THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_TankCleaningStep.WAIT_AFTER_EMPTYING:
TON_EmptyingTank(IN:= TRUE, PT:= timWaitAfterEmptying);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.STOP_PRESSURE;
ELSIF (NOT xStartTankCleaning) THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.END;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= E_TankCleaningStep.ERROR;	
END_IF

(* ################################################# *)
E_TankCleaningStep.STOP_PRESSURE:
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
vF_TankDrainValve.fastStop();
vJ1_collectorDrainValve.fastStop();
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_TankCleaning:= E_TankCleaningStep.END;

(* ################################################# *)
E_TankCleaningStep.OPEN_INLET_VALVE:
vA_MainInletValve.fastStart();

TON_Sprayball(IN:= TRUE, PT:=T#1S);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= E_TankCleaningStep.CLOSE_INLET_DRAIN;
END_IF

(* ################################################# *)
E_TankCleaningStep.CLOSE_INLET_DRAIN:

vD_tankInletDrain.fastStop();

distep_FB_TankCleaning:= E_TankCleaningStep.END;

(* ################################################# *)
(* ################################################# *)
E_TankCleaningStep.END:
state.done:= TRUE;
state.running:= FALSE;
xStartTankCleaning:= FALSE;
distep_FB_TankCleaning:= E_TankCleaningStep.END_CLOSE_VALVES;

(* ################################################# *)
E_TankCleaningStep.END_CLOSE_VALVES:
vA_MainInletValve.fastStop ();
vH_sprayBolls.fastStop();
vI_sprayBolls.fastStop();
vF_TankDrainValve.fastStop ();
vH_sprayBolls.fastStop ();
vI_sprayBolls.fastStop ();
vT_CIPValve.fastStop();
vJ1_collectorDrainValve.fastStop ();
vJ2_collectorDrainValve.fastStop ();
vK_cleaningValve.fastStop();
vN_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();

CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;

distep_FB_TankCleaning:= E_TankCleaningStep.END_CLOSE_NOZZLES;

(* ################################################# *)
E_TankCleaningStep.END_CLOSE_NOZZLES:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_TankCleaning:= E_TankCleaningStep.END_DONE;

(* ################################################# *)
E_TankCleaningStep.END_DONE:
state.running:= FALSE;
xStartTankCleaning:= FALSE;
iActSprayballCycle := 0;
distep_FB_TankCleaning:= E_TankCleaningStep.IDLE;

(* ################################################# *)
(* ################################################# *)
E_TankCleaningStep.ERROR:
state.done:= TRUE;
state.running:= FALSE;
xStartTankCleaning:= FALSE;
distep_FB_TankCleaning:= E_TankCleaningStep.END_CLOSE_VALVES;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
