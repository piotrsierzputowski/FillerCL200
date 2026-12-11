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
0:
IF xStartNozzlesBlowing  THEN
	state.done:= FALSE;
	state.running:= TRUE;
	tankPressure.drive.stop();
	iActBlowCycle := 0;
	iActOpenNozzle := 1;
	distep_FB_NozzlesBlowing:= 5;
END_IF


(* ################################################# *)
5:
//vD_tankDirectInput.faststart();
CIP_Output.CIP_open_drain:= FALSE;
CIP_output.CIP_blow_request:=TRUE;
IF CIP_input.CIP_Route_ok AND CIP_input.CIP_BlowReady THEN //AND CIP_input.CIP_Ready THEN
	distep_FB_NozzlesBlowing:= 10;
ELSIF NOT(xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 1000;	
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;	
END_IF

(* ################################################# *)
10:
TON_EmptyingTank(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_EmptyingTank.Q) AND NOT(TON_NozzleOpen.Q) THEN
	distep_FB_NozzlesBlowing:= 20;
END_IF

(* ################################################# *)
20:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_NozzlesBlowing:= 30;

(* ################################################# *)
30:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_NozzlesBlowing:= 100;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;	
END_IF

(* ################################################# *)
100:

vF_TankDrainValve.fastStart ();

IF vF_TankDrainValve.state.outOK THEN
	distep_FB_NozzlesBlowing:= 110;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= 1000;
END_IF

(* ################################################# *)
110:
TON_TankBlow(IN:= FALSE, PT:= );
IF (NOT TON_TankBlow.Q) THEN
	distep_FB_NozzlesBlowing:= 120;	
END_IF

(* ################################################# *)
120:
TON_TankBlow(IN:= TRUE, PT:= timTankBlowOpen);
IF TON_TankBlow.Q THEN
	TON_TankBlow(IN:= FALSE, PT:= timTankBlowOpen);
	distep_FB_NozzlesBlowing:= 130;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= 1000;
END_IF

(* ################################################# *)
130:
vF_TankDrainValve.fastStop ();

IF vF_TankDrainValve.state.inOK THEN
	distep_FB_NozzlesBlowing:= 140;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= 1000;
END_IF

(* ################################################# *)
140:
TON_TankBlow(IN:= TRUE, PT:= timTankBlowClose);
IF TON_TankBlow.Q THEN
	TON_TankBlow(IN:= FALSE, PT:= timTankBlowClose);
	distep_FB_NozzlesBlowing:= 150;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF (NOT xStartNozzlesBlowing) OR xAlarm THEN
	distep_FB_NozzlesBlowing:= 1000;
END_IF

(* ################################################# *)
150:
iActBlowCycle := iActBlowCycle + 1;
IF iActBlowCycle >= param.iCntTankCycleBlow THEN
	iActBlowCycle := 1;
	distep_FB_NozzlesBlowing:= 160;
ELSE
	distep_FB_NozzlesBlowing:= 100;
END_IF

(* ################################################# *)
160:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_NozzlesBlowing:= 200;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;	
END_IF

(* ################################################# *)
200:

vN_ManifoldValve.fastStart();
CASE iActBlowCycle OF
	1: vO_ManifoldValve.fastStart();
	2: vP_ManifoldValve.fastStart();
	3: vR_ManifoldValve.fastStart();
	4: vS_ManifoldValve.fastStart();
END_CASE

IF vN_ManifoldValve.state.outOK AND (vO_ManifoldValve.state.outOK OR vP_ManifoldValve.state.outOK OR vR_ManifoldValve.state.outOK OR vS_ManifoldValve.state.outOK) THEN
	distep_FB_NozzlesBlowing:= 210;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
210:
TON_ManifoldBlow(IN:=FALSE);
IF NOT TON_ManifoldBlow.Q THEN
	distep_FB_NozzlesBlowing:= 220;
END_IF

(* ################################################# *)
220:
TON_ManifoldBlow(IN:=TRUE, PT:=timManifoldBlow);
IF TON_ManifoldBlow.Q THEN
	TON_ManifoldBlow(IN:=FALSE);
distep_FB_NozzlesBlowing:= 230;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
230:
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();

IF vO_ManifoldValve.state.inOK AND vP_ManifoldValve.state.inOK AND vR_ManifoldValve.state.inOK AND vS_ManifoldValve.state.inOK THEN
		distep_FB_NozzlesBlowing:= 240;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
240:
iActBlowCycle:=iActBlowCycle+1;

IF iActBlowCycle>4 THEN
	iActBlowCycle:=1;
	distep_FB_NozzlesBlowing:= 250;
ELSE
	distep_FB_NozzlesBlowing:= 200;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
250:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_NozzlesBlowing:= 300;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF

(* ################################################# *)
300:
vJ1_colectorDrainValve.fastStart ();
vJ2_colectorDrainValve.fastStart ();


TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF NOT(TON_NozzleOpen.Q) AND vJ1_colectorDrainValve.state.outOK AND vJ2_colectorDrainValve.state.outOK THEN
	distep_FB_NozzlesBlowing:= 310;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF

(* ################################################# *)
310:
IF iActOpenNozzle <= iNrNozzlesInMachine THEN
	nozzles[iActOpenNozzle].open:= TRUE;
	nozzles[iActOpenNozzle].close:= FALSE;
	TON_NozzleOpen(IN:=TRUE, PT:=timNozzlesOpen);
	IF TON_NozzleOpen.Q THEN
		TON_NozzleOpen(IN:=FALSE, PT:=timNozzlesOpen);
		iActOpenNozzle := iActOpenNozzle + 1;
		distep_FB_NozzlesBlowing:= 320;
	END_IF
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
320:
IF iActOpenNozzle > 1 THEN
	nozzles[iActOpenNozzle-1].close:= TRUE;
	IF iActOpenNozzle > iNrNozzlesInMachine THEN
		iActOpenNozzle := 1;
		distep_FB_NozzlesBlowing:= 330;
	ELSE
		distep_FB_NozzlesBlowing:= 300;
	END_IF
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
330:
iActBlowCycle := iActBlowCycle + 1;
IF iActBlowCycle >= param.iCntNozzleCycleBlow THEN
	iActBlowCycle := 1;
	distep_FB_NozzlesBlowing:= 340;
ELSE
	distep_FB_NozzlesBlowing:= 300;
END_IF

(* ################################################# *)
340:
vA_MainInletValve.fastStop();
distep_FB_NozzlesBlowing:= 350;

(* ################################################# *)
350:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= TRUE;
	nozzles[idx].close:= FALSE;	
END_FOR
distep_FB_NozzlesBlowing:= 360;

(* ################################################# *)
360:
IF xTankEmpty THEN
	distep_FB_NozzlesBlowing:= 370;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
370:
TON_EmptyingTank(IN:=TRUE,pt:=timWaitAfterEmpting);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesBlowing:= 400;//1000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
END_IF

(* ################################################# *)
400:
tankPressure.drive.releasePressure();
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_NozzlesBlowing:= 410;

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
410:
tankPressure.drive.releasePressure();
TON_EmptyingTank(IN:=TRUE,pt:=T#5S);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesBlowing:=420;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ################################################# *)
420:
distep_FB_NozzlesBlowing:= 430;
(*
vJ1_colectorDrainValve.fastStop();
vJ2_colectorDrainValve.fastStop();
IF vJ1_colectorDrainValve.state.inOK AND vJ2_colectorDrainValve.state.inOK THEN
	distep_FB_NozzlesBlowing:= 430;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	
*)

(* ################################################# *)
430:
TON_EmptyingTank(IN:=TRUE,pt:=T#15S);
IF TON_EmptyingTank.Q THEN
	TON_EmptyingTank(IN:=FALSE);
	distep_FB_NozzlesBlowing:=1000;
END_IF

IF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_prev_step := distep_FB_NozzlesBlowing;
	distep_FB_NozzlesBlowing:= 2000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;
END_IF	

(* ####################################################################################### *)
(* ################################################# *)
1000:
FOR inx:= 1 TO iNrNozzlesInMachine DO
	wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
	machine.vBurkPos[inx].setPosition ();	
END_FOR
distep_FB_NozzlesBlowing:= 1100;


(* ####################################################################################### *)
(* ################################################# *)
1100:
distep_FB_NozzlesBlowing:= 1200;	

(* ####################################################################################### *)
(* ################################################# *)
1200:
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR

vA_MainInletValve.fastStop ();
vD_tankDirectInput.fastStop ();
vF_TankDrainValve.fastStop ();
//vF1_safetyPumpValve.fastStop ();
vH_sprayBolls.fastStop ();
vK_cleaningValve.fastStop();
vN_ManifoldValve.fastStop();
vO_ManifoldValve.fastStop();
vP_ManifoldValve.fastStop();
vR_ManifoldValve.fastStop();
vS_ManifoldValve.fastStop();
tankPressure.drive.stop();
tankPressure.drive.releasePressure();
distep_FB_NozzlesBlowing:= 1210;		

(* ################################################# *)
1210:
TON_EmptyingTank(IN:=FALSE,pt:=T#5S);
IF (NOT TON_EmptyingTank.Q) THEN
	distep_FB_NozzlesBlowing:= 1220;		
END_IF

(* ################################################# *)
1220:
TON_EmptyingTank(IN:= TRUE,pt:=T#5S);
IF TON_EmptyingTank.Q THEN
	distep_FB_NozzlesBlowing:= 1230;		
END_IF

(* ################################################# *)
1230:
vJ1_colectorDrainValve.fastStop ();
vJ2_colectorDrainValve.fastStop ();
FOR idx:= 1 TO iNrNozzlesInMachine DO
	nozzles[idx].open:= FALSE;
	nozzles[idx].close:= TRUE;	
END_FOR
distep_FB_NozzlesBlowing:= 1240;

(* ################################################# *)
1240:
state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesBlowing := FALSE;
CIP_output.CIP_supply:=FALSE;
CIP_output.CIP_return_pump_cmd:=FALSE;
CIP_output.CIP_blow_request := FALSE;
distep_FB_NozzlesBlowing:= 0;

(* ####################################################################################### *)
(* ################################################# *) //AIR BLOWING HELD BECAUSE OF LINE CONTROL NOT READY TO BLOW
2000:
tankPressure.drive.releasePressure();
distep_FB_NozzlesBlowing:=2010;

(* ################################################# *)
2010:
IF CIP_input.CIP_BlowReady THEN
	distep_FB_NozzlesBlowing:= 2020;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;	
END_IF

(* ################################################# *)
2020:
IF rSetPressure > 0 THEN
	tankPressure.drive.start();
ELSE
	tankPressure.drive.releasePressure();
END_IF
distep_FB_NozzlesBlowing:= 2030;

(* ################################################# *)
2030:
IF (NOT tankPressure.state.xPressureValueOk) THEN
	vN_ManifoldValve.fastStop ();
END_IF
IF tankPressure.state.xPressureValueOk THEN
	vN_ManifoldValve.fastStart ();
	distep_FB_NozzlesBlowing:= distep_prev_step;
ELSIF NOT CIP_input.CIP_BlowReady THEN
	distep_FB_NozzlesBlowing:= 2000;
ELSIF (NOT xStartNozzlesBlowing) THEN
	distep_FB_NozzlesBlowing:= 5000;
ELSIF xAlarm THEN
	distep_FB_NozzlesBlowing:= 5000;	
END_IF

(* ################################################# *)
5000:
state.done:= TRUE;
state.running:= FALSE;
xStartNozzlesBlowing:= FALSE;
distep_FB_NozzlesBlowing:= 1000;

END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
