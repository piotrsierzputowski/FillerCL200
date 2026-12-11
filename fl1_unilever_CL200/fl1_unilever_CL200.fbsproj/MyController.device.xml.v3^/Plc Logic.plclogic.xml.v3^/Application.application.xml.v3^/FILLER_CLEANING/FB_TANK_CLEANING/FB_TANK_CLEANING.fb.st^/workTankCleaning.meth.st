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
0:
IF xStartTankCleaning  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	iActSprayballCycle := 0;
	distep_FB_TankCleaning:= 5;	
END_IF

(* ################################################# *)
5:
IF CIP_input.CIP_Stage <> 1 THEN
	CIP_Output.CIP_open_drain := TRUE;
	CIP_output.CIP_blow_request:= FALSE;
ELSE
	CIP_Output.CIP_open_drain := FALSE;
	CIP_output.CIP_blow_request:= TRUE;
END_IF
	
IF CIP_input.CIP_Route_ok AND CIP_input.CIP_Ready AND ((CIP_input.CIP_Stage <> 1 AND CIP_DrainValveOpen) OR (CIP_input.CIP_Stage = 1 AND CIP_input.CIP_BlowReady)) THEN
	CIP_output.CIP_ready_next_stage:=FALSE;
	distep_FB_TankCleaning:= 10;
ELSIF NOT(xStartTankCleaning) THEN
	distep_FB_TankCleaning:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
10:
distep_FB_TankCleaning:= 20;

(* ################################################# *)
20:
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_TankCleaning:= 30;
ELSIF NOT(xStartTankCleaning) THEN
	distep_FB_TankCleaning:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
30:
TON_VentingValveCleaning(IN:= FALSE, PT:= , Q=> , ET=> );
TON_VentingValveCleaningDelay(IN:= FALSE, PT:= , Q=> , ET=> );
TON_EmptyingTank(IN:= FALSE, PT:= , Q=> , ET=> );
TON_Sprayball(IN:= FALSE, PT:= , Q=> , ET=> );
TON_SprayballBreak(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_VentingValveCleaning.Q) AND NOT(TON_EmptyingTank.Q) AND NOT(TON_Sprayball.Q) AND NOT(TON_SprayballBreak.Q) AND 
	NOT(TON_VentingValveCleaningDelay.Q) THEN
	distep_FB_TankCleaning:= 110;	
END_IF
 
(* ################################################# *)
110:
CIP_output.CIP_supply:=TRUE;
//IF CIP_input.CIP_running THEN
CIP_output.CIP_return_pump_cmd:=TRUE;
distep_FB_TankCleaning:= 300;//200;
IF NOT(xStartTankCleaning) THEN
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_TankCleaning:= 5000;	
END_IF
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
(*
(* ################################################# *)
200:
vN_ManifoldValve.fastStop();
vF_TankDrainValve.fastStart();
//vK_cleaningValve.fastStart();
//vM_TankDrainValve.fastStart();
vT_CIPValve.fastStart();
CIP_output.CIP_ready:=TRUE;


IF vF_TankDrainValve.state.outOK  AND CIP_input.CIP_running(*AND vT_CIPValve.state.outOK AND vK_cleaningValve.state.outOK*) THEN
	distep_FB_TankCleaning:= 210;
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	vK_cleaningValve.fastStop ();
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	vK_cleaningValve.fastStop ();
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
210:
TON_VentingValveCleaningDelay(IN:= TRUE, PT:= T#3S);
IF (*iActSprayballCycle = 0 AND*) NOT(TON_VentingValveCleaning.Q) AND TON_VentingValveCleaningDelay.Q THEN
	vK_cleaningValve.fastStart();
	TON_VentingValveCleaning(IN:= TRUE, PT:= timVentingValveCleaning);
END_IF

IF TON_VentingValveCleaning.Q THEN
	TON_VentingValveCleaningDelay(IN:=FALSE);
	TON_VentingValveCleaning(IN:=FALSE);
	TON_Sprayball(IN:=FALSE);
	vK_cleaningValve.fastStop ();
	distep_FB_TankCleaning:= 220;
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	vK_cleaningValve.fastStop ();
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	vK_cleaningValve.fastStop ();
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
220:
TON_Sprayball(IN:= TRUE, PT:=timSprayballBreakDuration);
IF TON_Sprayball.Q THEN
	vH_sprayBolls.fastStart();
	IF vH_sprayBolls.state.outOK THEN
		TON_Sprayball(IN:= FALSE);
		distep_FB_TankCleaning:= 230;
	END_IF
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
230:
TON_Sprayball(IN:= TRUE, PT:=timSprayballDuration);
IF TON_Sprayball.Q THEN
	vH_sprayBolls.fastStop();
	IF vH_sprayBolls.state.inOK THEN
		TON_Sprayball(IN:= FALSE);
		distep_FB_TankCleaning:= 240;
	END_IF
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF
(* ################################################# *)
240:
TON_Sprayball(IN:= TRUE, PT:=timSprayballBreakDuration);
IF TON_Sprayball.Q THEN
	vI_sprayBolls.fastStart();
	IF vI_sprayBolls.state.outOK THEN
		TON_Sprayball(IN:= FALSE);
		distep_FB_TankCleaning:= 250;
	END_IF
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
250:
TON_Sprayball(IN:= TRUE, PT:=timSprayballDuration);
IF TON_Sprayball.Q THEN
	vI_sprayBolls.fastStop();
	IF vI_sprayBolls.state.inOK THEN
		TON_Sprayball(IN:= FALSE);
		distep_FB_TankCleaning:= 270;
	END_IF
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF*)
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
(* ################################################# *)
200:
vN_ManifoldValve.fastStop();
vF_TankDrainValve.fastStart();
vK_cleaningValve.fastStart();
vT_CIPValve.fastStart();
IF vT_CIPValve.state.outOK AND vK_cleaningValve.state.outOK AND vN_ManifoldValve.state.inOK THEN
	CIP_output.CIP_ready:=TRUE;
	CIP_output.CIP_open_drain:=FALSE;
	IF CIP_input.CIP_running THEN
		distep_FB_TankCleaning:= 205;
	END_IF
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

(* ################################################# *)
205:
TON_Sprayball(IN:=TRUE,PT:=T#200MS);
IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:=FALSE);
	vI_sprayBolls.fastStop();
	distep_FB_TankCleaning:= 210;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;
END_IF;

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
210:
TON_Sprayball(IN:= TRUE, PT:= timVentingValveCleaning);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= 220;
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
220:
vH_sprayBolls.fastStart();

IF vT_CIPValve.state.outOK AND vH_sprayBolls.state.outOK THEN
	distep_FB_TankCleaning:= 225;
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
225:
TON_Sprayball(IN:=TRUE,PT:=T#100ms);
IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:=FALSE);
	vK_cleaningValve.fastStop();
	distep_FB_TankCleaning:= 230;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;
END_IF;

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
230:
TON_VentingValveCleaning(IN:= TRUE, PT:= timSprayballDuration);

IF TON_VentingValveCleaning.Q THEN
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 240;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_TankCleaning:= 5000;		
ELSIF NOT xStartTankCleaning THEN
	distep_FB_TankCleaning:= 5000;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= 5000;
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF
(* ################################################# *)
240:
vI_sprayBolls.fastStart();

IF vT_CIPValve.state.outOK AND vI_sprayBolls.state.outOK THEN
	CIP_output.CIP_ready:=TRUE;
	distep_FB_TankCleaning:= 245;
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF
(* ################################################# *)
245:
TON_Sprayball(IN:=TRUE,PT:=T#1S);
IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:=FALSE);
	vH_sprayBolls.fastStop();
	distep_FB_TankCleaning:= 250;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;
END_IF;

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

250:
TON_Sprayball(IN:= TRUE, PT:= timSprayballDuration);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= 270;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_TankCleaning:= 5000;		
ELSIF NOT xStartTankCleaning THEN
	distep_FB_TankCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= 5000;
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

IF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF
(* ################################################# *)
270:
tankPressure.drive.stop();
iActSprayballCycle := iActSprayballCycle + 1;
IF StageEnd THEN
	distep_FB_TankCleaning:= 470;
(*ELSIF
	iActSprayballCycle >= param.nrSprayballCycles THEN
	iActSprayballCycle := 0;		
	distep_FB_TankCleaning:= 200;//470;*)
ELSE
	distep_FB_TankCleaning:= 200;
END_IF

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

(* ################################################# *)
300:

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
	distep_FB_TankCleaning:= 470;
ELSIF NOT(xStartTankCleaning) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	TON_VentingValveCleaningDelay(IN:= FALSE);
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	TON_Sprayball(IN:= FALSE);
	TON_VentingValveCleaning(IN:= FALSE);
	distep_FB_TankCleaning:= 5000;	
END_IF

IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
(* ################################################# *)
470:
vD_tankInletDrain.fastStart();
CIP_output.CIP_open_drain:=FALSE;//TRUE;

TON_Sprayball(IN:= TRUE, PT:=T#1S);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= 480;
END_IF

(* ################################################# *)
480:

//CIP_output.CIP_ready:=FALSE;

//vA_MainInletValve.fastStart();
vH_sprayBolls.fastStop();
vI_sprayBolls.fastStop();
vK_cleaningValve.fastStop();
//vD_tankInletDrain.fastStop();
vT_CIPValve.fastStop();
(*IF rSetPressure > 0 THEN
	tankPressure.drive.start();
END_IF*)

distep_FB_TankCleaning:= 500;

(* ################################################# *)
(*490:
tankPressure.drive.stop();
iActSprayballCycle := iActSprayballCycle + 1;
IF iActSprayballCycle >= param.nrSprayballCycles THEN
	iActSprayballCycle := 0;		
	distep_FB_TankCleaning:= 500;
ELSE
	distep_FB_TankCleaning:= 200;
END_IF*)

(* ################################################# *)
(* ################################################# *)
500:
//CIP_output.CIP_ready:=FALSE;
//IF NOT CIP_input.CIP_running THEN
	distep_FB_TankCleaning:= 501;
//END_IF

(* ################################################# *)
501:
//vA_MainInletValve.fastStop();
vH_sprayBolls.fastStop();
vI_sprayBolls.fastStop();
//vD_tankInletDrain.fastStop();
vK_cleaningValve.fastStop ();
vT_CIPValve.fastStop();
distep_FB_TankCleaning:= 505;//proba wydmuchania kondensatu 530;//505; skip emptying tank because next step is nozzle cleaning

(* ################################################# *)
505:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
END_IF
distep_FB_TankCleaning:= 520;//510;

(* ################################################# *)
510:
IF xTankEmpty THEN
	distep_FB_TankCleaning:= 520;
ELSIF (NOT xStartTankCleaning) THEN
	distep_FB_TankCleaning:= 1000;
ELSIF xAlarm (*OR (volumeMeasureBuffertank > param.setTankLvlMax)*) THEN
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
520:
TON_EmptyingTank(IN:= TRUE, PT:= timWaitAfterEmpting);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_TankCleaning:= 530;
ELSIF (NOT xStartTankCleaning) THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_TankCleaning:= 1000;	
ELSIF xAlarm THEN
	distep_FB_TankCleaning:= 5000;	
END_IF

(* ################################################# *)
530:
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
vF_TankDrainValve.fastStop();
vJ1_colectorDrainValve.fastStop();
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_TankCleaning:= 1000;

(* ################################################# *)
540:
vA_MainInletValve.fastStart();

TON_Sprayball(IN:= TRUE, PT:=T#1S);

IF TON_Sprayball.Q THEN
	TON_Sprayball(IN:= FALSE);
	distep_FB_TankCleaning:= 550;
END_IF

(* ################################################# *)
550:

vD_tankInletDrain.fastStop();

distep_FB_TankCleaning:= 1000;

(* ################################################# *)
(* ################################################# *)
1000:
state.done:= TRUE;
state.running:= FALSE;
xStartTankCleaning:= FALSE;
distep_FB_TankCleaning:= 1010;

(* ################################################# *)
1010:
vA_MainInletValve.fastStop ();
vH_sprayBolls.fastStop();
vI_sprayBolls.fastStop();
//vD_tankInletDrain.fastStop ();
vF_TankDrainValve.fastStop ();
vH_sprayBolls.fastStop ();
vI_sprayBolls.fastStop ();
vT_CIPValve.fastStop();
vJ1_colectorDrainValve.fastStop ();
vJ2_colectorDrainValve.fastStop ();
vK_cleaningValve.fastStop();
vN_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();

CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
//CIP_output.CIP_ready:=FALSE;

distep_FB_TankCleaning:= 1020;

(* ################################################# *)
1020:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_TankCleaning:= 1030;

(* ################################################# *)
1030:
state.running:= FALSE;
xStartTankCleaning:= FALSE;
iActSprayballCycle := 0;
distep_FB_TankCleaning:= 0;

(* ################################################# *)
(* ################################################# *)
5000:
state.done:= TRUE;
state.running:= FALSE;
xStartTankCleaning:= FALSE;
distep_FB_TankCleaning:= 1010;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
