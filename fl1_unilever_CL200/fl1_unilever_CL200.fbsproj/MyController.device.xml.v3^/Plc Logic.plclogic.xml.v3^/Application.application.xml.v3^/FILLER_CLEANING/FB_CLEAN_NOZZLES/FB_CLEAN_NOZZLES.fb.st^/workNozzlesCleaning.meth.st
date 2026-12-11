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
0:
IF xStartNozzlesCleaning  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	tankPressure.drive.releasePressure();
	iActNozzleCleanCycle := 0;
	iActOpenNozzle := 1;
	distep_FB_NozzlesCleaning:= 5;
END_IF

(* ################################################# *)
5:
//CIP_output.CIP_ready:=TRUE;
IF CIP_input.CIP_Stage <> 1 THEN
	CIP_Output.CIP_open_drain := TRUE;
	CIP_output.CIP_blow_request:= FALSE;
ELSE
	CIP_Output.CIP_open_drain := FALSE;
	CIP_output.CIP_blow_request:= TRUE;
END_IF
	
IF CIP_input.CIP_Route_ok AND CIP_input.CIP_Ready AND ((CIP_input.CIP_Stage <> 1 AND CIP_DrainValveOpen) OR (CIP_input.CIP_Stage = 1 AND CIP_input.CIP_BlowReady)) THEN
	CIP_output.CIP_ready_next_stage:=FALSE;
	distep_FB_NozzlesCleaning:= 10;
ELSIF NOT(xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 1000;	
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;	
END_IF


(* ################################################# *)
10:
IF tankPressure.state.rPressureValue < 10 THEN
	distep_FB_NozzlesCleaning:= 20;
ELSIF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;		
END_IF

(* ################################################# *)
20:
TON_EmptyingTank(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_EmptyingTank.Q) AND NOT(TON_NozzleOpen.Q) AND NOT(TON_NozzleCloseDelay.Q) THEN
	distep_FB_NozzlesCleaning:= 30;
END_IF

(* ################################################# *)
30:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_NozzlesCleaning:= 40;

(* ################################################# *)
40:
//IF tankPressure.state.xPressureValueOk THEN
	distep_FB_NozzlesCleaning:= 100;
IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;	
END_IF

(* ################################################# *)
100:
(*IF volumeMeasureBuffertank < param.setTankLvlMax THEN
		vA_MainInletValve.fastStart();*)
		
	distep_FB_NozzlesCleaning:= 110;
//ELSE
//	distep_FB_NozzlesCleaning:= 200;
//END_IF

(* ################################################# *)
110:
vA_MainInletValve.fastStart();
IF volumeMeasureBuffertank >= param.setTankLvlMin THEN
	vN_ManifoldValve.fastStart();
END_IF
IF vA_MainInletValve.state.outOK THEN
	vD_tankInletDrain.fastStop();
END_IF

IF vA_MainInletValve.state.outOK AND vN_ManifoldValve.state.outOK THEN
	CIP_output.CIP_supply:=TRUE;
	CIP_output.CIP_ready:=TRUE;
	//CIP_output.CIP_open_drain:=FALSE;
	vD_tankInletDrain.fastStop();
	
	IF CIP_input.CIP_running THEN
		CIP_output.CIP_return_pump_cmd:=TRUE;
		distep_FB_NozzlesCleaning:= 230;//120;
	END_IF
END_IF

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF StageEnd THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= 435;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;	
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;	
END_IF

(* ################################################# *)
120:
//IF volumeMeasureBuffertank >= param.setTankLvlMin THEN
	//vA_MainInletValve.fastStop();
	CIP_output.CIP_supply:=FALSE;
	distep_FB_NozzlesCleaning:= 200;
IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;		
	
END_IF

(* ################################################# *)
200:
//vA_MainInletValve.fastStop();

vN_ManifoldValve.fastStart();
vO_ManifoldValve.fastStart();
vP_ManifoldValve.fastStart();
vR_ManifoldValve.fastStart();
vS_ManifoldValve.fastStart();

IF vN_ManifoldValve.state.outOK AND vO_ManifoldValve.state.outOK AND vP_ManifoldValve.state.outOK AND vR_ManifoldValve.state.outOK AND vS_ManifoldValve.state.outOK THEN
	distep_FB_NozzlesCleaning:= 210;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF	

(* ################################################# *)
210:
TON_ManifoldClean(IN:=FALSE);
IF NOT TON_ManifoldClean.Q THEN
	distep_FB_NozzlesCleaning:= 220;
END_IF

(* ################################################# *)
220:
TON_ManifoldClean(IN:=TRUE, PT:=timManifoldCleaning);
IF TON_ManifoldClean.Q THEN
	TON_ManifoldClean(IN:=FALSE);
distep_FB_NozzlesCleaning:= 230;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF	

(* ################################################# *)
230:
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
vJ1_colectorDrainValve.fastStart();
vJ2_colectorDrainValve.fastStart();

IF vO_ManifoldValve.state.inOK AND vP_ManifoldValve.state.inOK AND vR_ManifoldValve.state.inOK AND vS_ManifoldValve.state.inOK AND vJ1_colectorDrainValve.state.outOK AND vJ2_colectorDrainValve.state.outOK THEN
	distep_FB_NozzlesCleaning:= 300;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF	

(* ################################################# *)
300:
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_NozzleOpen.Q) AND NOT(TON_NozzleCloseDelay.Q) AND (volumeMeasureBuffertank >= param.setTankLvlMin OR CIP_input.CIP_Stage=1) THEN
	IF param.CleaningNozzlesGroup = 1 THEN //Cleaning in group of 8 nozzles
		distep_FB_NozzlesCleaning:= 410;
	ELSIF param.CleaningNozzlesGroup = 2 THEN //Cleaning All nozzles at once
		distep_FB_NozzlesCleaning:= 350;
	ELSE
		distep_FB_NozzlesCleaning:= 310; //Cleaning nozzles one by one
END_IF
ELSIF StageEnd THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= 435;
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;		
END_IF	

maintainTankLevel();

(* ################################################# *)
310:
IF iActOpenNozzle <= iNrNozzlesInMachine THEN
	nozzles[iActOpenNozzle].open:= TRUE;
	nozzles[iActOpenNozzle].close:= FALSE;
	TON_NozzleOpen(IN:=TRUE, PT:=timNozzlesOpen);
	IF TON_NozzleOpen.Q THEN
		TON_NozzleOpen(IN:=FALSE);
		iActOpenNozzle := iActOpenNozzle + 1;
		distep_FB_NozzlesCleaning:= 320;
	END_IF
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF	

(* ################################################# *)
320:
IF iActOpenNozzle > 1 THEN
	nozzles[iActOpenNozzle-1].open:= FALSE;
	nozzles[iActOpenNozzle-1].close:= TRUE;
	TON_NozzleCloseDelay(IN:=TRUE, PT:=timNozzlesDelayClose);
	IF TON_NozzleCloseDelay.Q THEN
		TON_NozzleCloseDelay(IN:=FALSE);
		//nozzles[iActOpenNozzle-1].open:= FALSE;
		//nozzles[iActOpenNozzle-1].close:= TRUE;
		IF StageEnd THEN //CIP_input.CIP_End THEN
			iActNozzleCleanCycle := 1;
			distep_FB_NozzlesCleaning:= 435;
		ELSIF iActOpenNozzle > iNrNozzlesInMachine THEN
			iActOpenNozzle := 1;
			distep_FB_NozzlesCleaning:= 430;
		ELSE
			distep_FB_NozzlesCleaning:= 300;
		END_IF
	END_IF
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;		
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF	
/////////////////////////////////////////////////////////////////////////////////// cleaning all nozzles at once
(* ################################################# *)
350:
FOR idx := 1 TO 32 DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;
END_FOR

TON_NozzleCloseDelay(IN:=TRUE, PT:=timNozzlesDelayClose);
IF StageEnd THEN //CIP_input.CIP_End THEN
	FOR idx := 1 TO 32 DO
		nozzles[idx].open:= FALSE;
		nozzles[idx].close:= TRUE;
	END_FOR
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= 435;
ELSIF NOT CIP_input.CIP_running THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF


maintainTankLevel();
	//CIP_output.CIP_open_drain := TRUE;
IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF

/////////////////////////////////////////////////////////////////////////////////////// prepared opening nozzles by 8
(* ################################################# *)
410:
CASE iActOpenNozzle OF
	1: 	FOR idx := 1 TO 8 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
		FOR idx := 9 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	2: 	FOR idx := 1 TO 8 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 9 TO 16 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
		FOR idx := 17 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	3: 	FOR idx := 1 TO 16 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 17 TO 24 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
		FOR idx := 25 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	4: 	FOR idx := 1 TO 24 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 25 TO 32 DO
			nozzles[idx].open:= TRUE;
			nozzles[idx].close:= FALSE;
		END_FOR
END_CASE
	
TON_NozzleOpen(IN:=TRUE, PT:=timNozzlesOpen);
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	iActOpenNozzle := iActOpenNozzle + 1;
	distep_FB_NozzlesCleaning:= 415;
END_IF

maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF	

(* ################################################# *)
415:
FOR idx := 1 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
TON_NozzleCloseDelay(IN:= FALSE, PT:=);
IF (NOT TON_NozzleCloseDelay.Q) THEN
	distep_FB_NozzlesCleaning:= 420;	
END_IF

(* ################################################# *)
420:
(*
CASE iActOpenNozzle OF
	1: 	FOR idx := 1 TO 8 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 9 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	2: 	FOR idx := 1 TO 8 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 9 TO 16 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 17 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	3: 	FOR idx := 1 TO 16 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 17 TO 24 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 25 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
	4: 	FOR idx := 1 TO 24 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
		FOR idx := 25 TO 32 DO
			nozzles[idx].open:= FALSE;
			nozzles[idx].close:= TRUE;
		END_FOR
END_CASE
*)
TON_NozzleCloseDelay(IN:=TRUE, PT:=timNozzlesDelayClose);
IF TON_NozzleCloseDelay.Q THEN
	TON_NozzleCloseDelay(IN:=FALSE);
	//nozzles[iActOpenNozzle-1].open:= FALSE;
	//nozzles[iActOpenNozzle-1].close:= TRUE;
	IF StageEnd THEN //CIP_input.CIP_End THEN
		iActNozzleCleanCycle := 1;
		distep_FB_NozzlesCleaning:= 435;
	ELSIF iActOpenNozzle > 4 THEN
		iActOpenNozzle := 1;
		distep_FB_NozzlesCleaning:= 430;
	ELSIF NOT CIP_input.CIP_running THEN
		distep_FB_NozzlesCleaning:= 5000;
	ELSE
		distep_FB_NozzlesCleaning:= 300;
	END_IF
END_IF


maintainTankLevel();

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF
	
/////////////////////////////////////////////////////////////////////////////////////// end of opening nozzles by 8

(* ################################################# *)
430:
iActNozzleCleanCycle := iActNozzleCleanCycle + 1;
(*IF iActNozzleCleanCycle >= param.iCntNozzleCycleClean THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= 335;
ELSE
	distep_FB_NozzlesCleaning:= 300;
END_IF*)
IF StageEnd THEN //CIP_input.CIP_End THEN
	iActNozzleCleanCycle := 1;
	distep_FB_NozzlesCleaning:= 435;
ELSE
	distep_FB_NozzlesCleaning:= 300;
END_IF

(* ################################################# *)
435:
CIP_Output.CIP_open_drain := FALSE;
CIP_output.CIP_blow_request:= TRUE;

vD_tankInletDrain.fastStart();
//CIP_output.CIP_open_drain := FALSE;//TRUE;
TON_NozzleOpen(IN:=TRUE,PT:=T#1S);
//CIP_output.CIP_ready:=FALSE;
//IF NOT CIP_input.CIP_running THEN
IF CIP_input.CIP_BlowReady AND TON_NozzleOpen.Q THEN
	distep_FB_NozzlesCleaning:= 440;
END_IF
//END_IF

(* ################################################# *)
440:
vA_MainInletValve.fastStop();
CIP_output.CIP_supply:=FALSE;
distep_FB_NozzlesCleaning:= 450;

(* ################################################# *)
450:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;	
END_FOR
distep_FB_NozzlesCleaning:= 460;

(* ################################################# *)
460:
IF xTankEmpty THEN
	distep_FB_NozzlesCleaning:= 470;
END_IF

IF (NOT xStartNozzlesCleaning) THEN
	distep_FB_NozzlesCleaning:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesCleaning:= 5000;
END_IF	

(* ################################################# *)
470:
TON_EmptyingTank(IN:=TRUE,pt:=timWaitAfterEmpting);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesCleaning:= 1000;
END_IF

(* ################################################# *)
(* ################################################# *)
1000:
state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesCleaning := FALSE;
distep_FB_NozzlesCleaning:= 1010;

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

distep_FB_NozzlesCleaning:= 1020;

(* ################################################# *)
1020:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_NozzlesCleaning:= 1030;

(* ################################################# *)
1030:
distep_FB_NozzlesCleaning:= 0;

(* ################################################# *)
(* ################################################# *)
5000:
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

state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesCleaning:= FALSE;
distep_FB_NozzlesCleaning:= 1010;

END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
