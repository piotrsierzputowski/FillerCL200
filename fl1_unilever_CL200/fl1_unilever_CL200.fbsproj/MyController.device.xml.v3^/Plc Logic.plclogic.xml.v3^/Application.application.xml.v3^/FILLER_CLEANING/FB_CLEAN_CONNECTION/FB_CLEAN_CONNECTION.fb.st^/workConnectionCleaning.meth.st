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
0:
IF xStartConnectionClean  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	distep_FB_ConnectionClean:= 5;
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
	distep_FB_ConnectionClean:= 10;
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;	
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF


(* ################################################# *)
10:
TON_ConnectionCleaning(IN:=FALSE);
TON_EmptyingTank(IN:=FALSE);
IF NOT(TON_ConnectionCleaning.Q) AND NOT(TON_EmptyingTank.Q) THEN
	distep_FB_ConnectionClean:= 20;//100;
END_IF

(* ################################################# *)
20:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_ConnectionClean:= 30;

(* ################################################# *)
30:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_ConnectionClean:= 100;
ELSIF (NOT xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 5000;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
100:
vN_ManifoldValve.fastStop();
vD_tankInletDrain.fastStart();

IF vD_tankInletDrain.state.outOK THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 105;
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;		
END_IF

(* ################################################# *)
105:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	//vF_TankDrainValve.fastStart();
	vA_MainInletValve.fastStop();
	vN_ManifoldValve.fastStop();
	vO_ManifoldValve.fastStop();
	vP_ManifoldValve.fastStop();
	vR_ManifoldValve.fastStop();
	vS_ManifoldValve.fastStop();
	//vD_tankDirectInput.fastStop();


	IF vA_MainInletValve.state.inOK THEN
		distep_FB_ConnectionClean:= 110;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
110:
CIP_output.CIP_ready:=TRUE;
CIP_output.CIP_supply:=TRUE;
CIP_output.CIP_open_drain:=FALSE;

IF CIP_input.CIP_running AND CIP_input.CIP_remaining_time_stage > 0 THEN
	CIP_output.CIP_ready_next_stage:=FALSE;
	CIP_output.CIP_return_pump_cmd:=TRUE;
	distep_FB_ConnectionClean:= 120;
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

	
(* ################################################# *)
120:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= 130;
END_IF

(* ################################################# *)
130:
TON_ConnectionCleaning(IN:= TRUE, PT:=timInletDrainCleaningDuration);

IF TON_ConnectionCleaning.Q THEN
	distep_FB_ConnectionClean:= 200;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= 500;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 5000;	
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= 5000;
END_IF

(* ################################################# *)
200:
//vD_tankDirectInput.fastStop();
vF_TankDrainValve.fastStart();
vA_MainInletValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

//IF vD_tankDirectInput.state.inOK THEN
IF vF_TankDrainValve.state.outOK AND vA_MainInletValve.state.outOK THEN
	distep_FB_ConnectionClean:= 205;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
205:
//vF1_safetyPumpValve.fastStop();
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	//vF_TankDrainValve.fastStart();
	//vA_MainInletValve.fastStart();
	vD_tankInletDrain.fastStop();


	IF vD_tankInletDrain.state.inOK THEN
		distep_FB_ConnectionClean:= 210;
	END_IF
END_IF

(*IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF*)

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
210:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= 220;
END_IF

(* ################################################# *)
220:
TON_ConnectionCleaning(IN:= TRUE, PT:=timInletDrainCleaningDuration);//timMainInletValveCleaningDuration);

(*IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF*)
maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 230;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= 500;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= 5000;
END_IF

(* ################################################# *)
230:
vN_ManifoldValve.fastStart();
vO_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vO_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= 235;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
235:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vF_TankDrainValve.fastStop();
	IF vF_TankDrainValve.state.inOK THEN
		distep_FB_ConnectionClean:= 240;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
240:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= 245;
END_IF

(* ################################################# *)
245:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

(*IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF*)
maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 250;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= 500;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= 5000;
END_IF


(* ################################################# *)
250:
vP_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vP_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= 255;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
255:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vO_ManifoldValve.fastStop();
	IF vO_ManifoldValve.state.inOK THEN
		distep_FB_ConnectionClean:= 260;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
260:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= 265;
END_IF

(* ################################################# *)
265:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

(*IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF*)
maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 270;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= 500;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= 5000;
END_IF


(* ################################################# *)
270:
vN_ManifoldValve.fastStart();
vR_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vR_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= 275;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
275:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vP_ManifoldValve.fastStop();
	IF vP_ManifoldValve.state.inOK THEN
		distep_FB_ConnectionClean:= 280;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
280:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= 285;
END_IF

(* ################################################# *)
285:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

(*IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF*)
maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 290;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= 500;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= 5000;
END_IF


(* ################################################# *)
290:
vN_ManifoldValve.fastStart();
vS_ManifoldValve.fastStart();
TON_ConnectionCleaning(IN:=FALSE);

IF vN_ManifoldValve.state.outOK AND vS_ManifoldValve.state.outOK THEN
	distep_FB_ConnectionClean:= 295;	
ELSIF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
295:
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	vR_ManifoldValve.fastStop();
	IF vR_ManifoldValve.state.inOK THEN
		distep_FB_ConnectionClean:= 300;
	END_IF
END_IF

IF NOT(xStartConnectionClean) THEN
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	distep_FB_ConnectionClean:= 5000;	
END_IF

(* ################################################# *)
300:
TON_ConnectionCleaning(IN:= FALSE);
IF NOT(TON_ConnectionCleaning.Q) THEN
	distep_FB_ConnectionClean:= 305;
END_IF

(* ################################################# *)
305:
TON_ConnectionCleaning(IN:= TRUE, PT:=timMainInletValveCleaningDuration);

(*IF volumeMeasureBuffertank > param.setTankLvlMax THEN
	//CIP_output.CIP_open_drain := TRUE;
	vD_tankInletDrain.fastStart();
ELSIF volumeMeasureBuffertank < param.setTankLvlMin THEN
	CIP_output.CIP_open_drain := FALSE;
	vD_tankInletDrain.fastStop();
END_IF*)
maintainTankLevel();

IF TON_ConnectionCleaning.Q  THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 310;
ELSIF StageEnd THEN
	distep_FB_ConnectionClean:= 500;
ELSIF NOT(xStartConnectionClean) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 1000;
ELSIF xAlarm THEN //OR (volumeMeasureBuffertank > param.setTankLvlMax) THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= 5000;
END_IF

(* ################################################# *)
310:
IF StageEnd THEN
	distep_FB_ConnectionClean:= 500;
ELSE
	distep_FB_ConnectionClean:= 100;
END_IF;
(* ################################################# *)
500:
vD_tankInletDrain.fastStart();
CIP_output.CIP_open_drain:=FALSE;//TRUE;

//CIP_output.CIP_ready:=FALSE;
//IF NOT CIP_input.CIP_running THEN
	distep_FB_ConnectionClean:= 505;
//END_IF

(* ################################################# *)
505:
//vF1_safetyPumpValve.fastStop();
TON_ConnectionCleaning(IN:= TRUE, PT:=T#1S);
IF TON_ConnectionCleaning.Q THEN
	TON_ConnectionCleaning(IN:= FALSE);
	distep_FB_ConnectionClean:= 510;
END_IF

(* ################################################# *)
510:
vA_MainInletValve.fastStop();
//vD_tankInletDrain.fastStop();
vD_tankInletDrain.fastStart();
vF_TankDrainValve.fastStop();
vN_ManifoldValve.fastStop();
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
distep_FB_ConnectionClean:= 1000;


(* ################################################# *)
(* ################################################# *)
1000:
state.done:= TRUE;
state.running:= FALSE;
xStartConnectionClean:= FALSE;
distep_FB_ConnectionClean:= 1010;

(* ################################################# *)
1010:
vA_MainInletValve.fastStop ();
//vD_tankInletDrain.fastStop ();
vF_TankDrainValve.fastStop ();
vH_sprayBolls.fastStop ();
vJ1_colectorDrainValve.fastStop ();
vJ2_colectorDrainValve.fastStop ();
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
//CIP_output.CIP_ready:=FALSE;

distep_FB_ConnectionClean:= 1020;

(* ################################################# *)
1020:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_ConnectionClean:= 1030;

(* ################################################# *)
1030:
distep_FB_ConnectionClean:= 0;

(* ################################################# *)
(* ################################################# *)
5000:
state.done:= TRUE;
state.running:= FALSE;
xStartConnectionClean:= FALSE;
distep_FB_ConnectionClean:= 1010;

END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
