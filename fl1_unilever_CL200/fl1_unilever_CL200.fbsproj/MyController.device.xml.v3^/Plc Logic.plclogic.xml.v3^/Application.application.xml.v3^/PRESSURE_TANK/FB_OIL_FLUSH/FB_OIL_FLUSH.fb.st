__METADATA__
{
  "v3Meta": {
    "objectGuid": "d05f8876-413b-431d-8e1c-ecaec234b04f",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION_BLOCK FB_OIL_FLUSH
VAR_INPUT
	xAlarm						: BOOL;
	param						: OIL_FLUSH_PARAM;
	CIP_input					: CIP_IN;
END_VAR

VAR_IN_OUT
	tankVolume					: TANK_VOLUME;
	tankPressure				: TANK_PRESSURE;
	//inputValve					: FB_ACTUATOR;
	colectorDrainValve1			: FB_ACTUATOR;
	colectorDrainValve2			: FB_ACTUATOR;
	//vF_TankDrainValve			: FB_ACTUATOR;
	//nozzleCleaning				: FB_NOZZLE_POS_CLEAN;
	sealingCleanValve			: FB_ACTUATOR;
	vN_ManifoldValve			: FB_ACTUATOR;
	//waterRinsingValveX			: FB_ACTUATOR;
	//waterRinsingValveY			: FB_ACTUATOR;
	//waterRinsingValveZ			: FB_ACTUATOR;
	//manifoldvalveO				: FB_ACTUATOR;
	//manifoldvalveP				: FB_ACTUATOR;
	//manifoldvalveR				: FB_ACTUATOR;
	//manifoldvalveS				: FB_ACTUATOR;
	nozzles							: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	dosingModule					: PLC_DOSING;
	vT_CIPValve						: FB_ACTUATOR;
	vH_Sprayball					: FB_ACTUATOR;
	vI_sprayball					: FB_ACTUATOR;
	CIP_output						: CIP_OUT;
	positionerValves				: ARRAY [1..MAX_NR_NOZZLES] OF FB_POS_VALVE;
	HSCSimFlow						: ARRAY [1..MAX_NR_NOZZLES] OF HSCSimple_TM3;
END_VAR

VAR_OUTPUT
	state						: OIL_FLUSH_STATE;	
END_VAR
VAR
	xStartOilFlush				: BOOL;
	distep_FB_OilFlush		: DINT:= 0;
	
	inx							: INT;
	
	TON_NozzleOpen				: TON;
	TON_NozzleCloseDelay		: TON;
	TON_PressureRelease			: TON;
	timNozzlesOpen				: TIME;
	timNozzlesDelayClose		: TIME;
	timHoldingTime				: TIME;
	TON_ErrTimeOut				: TON;
	TON_Holding					: TON;
	
	flushingDone				: BOOL;
	
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
state.step				:= distep_FB_OilFlush;
timHoldingTime			:= REAL_TO_TIME(param.holdingTime*1000*60);
(* ################################################################################################################################ *)
IF distep_FB_OilFlush = 320 THEN
	state.HoldTimer:=TIME_TO_REAL(TON_Holding.ET)/60000;
ELSE
	state.HoldTimer:=0;
END_IF
(* ################################################# *)
CASE distep_FB_OilFlush OF

(* ################################################# *)
0:
state.err_flushing_timeout:=FALSE;
IF xStartOilFlush  THEN
	state.done:= FALSE;
	state.runing:= TRUE;
	distep_FB_OilFlush:= 50;
END_IF

(* ################################################# *)
50:
FOR inx:=1 TO MAX_NR_NOZZLES DO
	positionerValves[inx].openValve();
END_FOR

distep_FB_OilFlush:= 60;

(* ################################################# *)
60:
tankPressure.drive.releasePressure();

distep_FB_OilFlush:= 70;

IF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 1000;	
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;
END_IF

(* ################################################# *)
70:
tankPressure.drive.start();
distep_FB_OilFlush:= 80;

(* ################################################# *)
80:
vT_CIPValve.fastStart();
vH_Sprayball.fastStart();
vI_sprayball.fastStart();
vN_ManifoldValve.fastStart();
colectorDrainValve1.fastStart ();
colectorDrainValve2.fastStart ();

IF vT_CIPValve.state.outOK AND vH_Sprayball.state.outOK AND vI_sprayball.state.outOK AND vN_ManifoldValve.state.outOK 
	AND colectorDrainValve1.state.outOK AND colectorDrainValve2.state.outOK THEN
	distep_FB_OilFlush:= 100;	
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 1000;	
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;
END_IF

(* ################################################# *)
100:
IF tankPressure.state.xPressureValueOk THEN
	distep_FB_OilFlush:= 105;	
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 1000;	
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;
END_IF

(* ################################################# *)
105:
CIP_output.CIP_purge_request:=TRUE;
CIP_output.CIP_Ready_for_OilFlush:=TRUE;
IF CIP_input.CIP_Purge_ready AND CIP_input.CIP_OilFlushStarted THEN
	IF NOT state.holdingPhase THEN
		distep_FB_OilFlush:= 110;
	ELSE
		distep_FB_OilFlush:= 320;
	END_IF
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 1000;	
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;
END_IF

(* ################################################# *)
110:
inx:=1;
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
TON_ErrTimeOut(IN:=FALSE);
IF (NOT TON_NozzleOpen.Q) AND (NOT TON_NozzleCloseDelay.Q) THEN
	dosingModule.drive.init();
	distep_FB_OilFlush:= 200; //Go to 280 if flushing all nozzles at once is correct	
END_IF

////////////////////////////////////////////////////////////////////// One by one
(* ################################################# *)
200:
TON_ErrTimeOut(IN:=CIP_input.CIP_OilFlushStarted, PT:=T#2M);

IF CIP_input.CIP_Purge_ready THEN
	nozzles[inx].open:= TRUE;
	nozzles[inx].close:= FALSE;
END_IF

IF NOT CIP_input.CIP_Purge_ready THEN
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;	
END_IF

IF tankVolume.state.tankActlevel > 30 THEN
	CIP_output.CIP_Ready_for_OilFlush:=FALSE;
END_IF
IF tankVolume.state.tankActlevel < 20 THEN
	CIP_output.CIP_Ready_for_OilFlush:=TRUE;
END_IF

TON_NozzleCloseDelay(IN:= TRUE, PT:= timNozzlesDelayClose, Q=> , ET=> );
IF TON_NozzleCloseDelay.Q THEN
	IF inx>1 THEN
		nozzles[inx-1].close:= TRUE;
		nozzles[inx-1].open:= FALSE;
	ELSE
		nozzles[MAX_NR_NOZZLES].close:=TRUE;
		nozzles[MAX_NR_NOZZLES].open:=FALSE;
	END_IF
END_IF

IF HSCSimFlow[inx].CurrentValue>param.flushDose THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_ErrTimeOut(IN:=FALSE);
	distep_FB_OilFlush:= 210;
ELSIF TON_ErrTimeOut.Q THEN
	state.err_flushing_timeout:=TRUE;
	distep_FB_OilFlush:= 5000;
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 5000;
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;	
END_IF

(* ################################################# *)
210:
inx:=inx+1;
IF inx>MAX_NR_NOZZLES THEN
	distep_FB_OilFlush:= 300;//400;
ELSE
	dosingModule.drive.init();
	distep_FB_OilFlush:= 200;
END_IF	
	
///////////////////////////////////////////////////////////////////////////////////////////////////////// flushin all nozzles at same time
(* ################################################# *)
(*280:
TON_ErrTimeOut(IN:=CIP_input.CIP_OilFlushStarted,PT:=T#5M);
	
flushingDone:=TRUE;

IF CIP_input.CIP_Purge_ready THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

FOR inx := 1 TO MAX_NR_NOZZLES DO
	IF HSCSimFlow[inx].CurrentValue > param.flushDose THEN
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	ELSE
		flushingDone := FALSE;		
	END_IF
END_FOR

IF NOT CIP_input.CIP_Purge_ready THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

IF tankVolume.state.tankActlevel > 5 THEN
	CIP_output.CIP_Ready_for_OilFlush:=FALSE;
END_IF
IF tankVolume.state.tankActlevel < 3 THEN
	CIP_output.CIP_Ready_for_OilFlush:=TRUE;
END_IF

IF flushingDone THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_ErrTimeOut(IN:=FALSE);
	distep_FB_OilFlush:= 290;
ELSIF TON_ErrTimeOut.Q THEN
	state.err_flushing_timeout:=TRUE;
	distep_FB_OilFlush:= 5000;
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 1000;	
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;
END_IF
	
(* ################################################# *)
290:
TON_NozzleOpen(IN:= TRUE, PT:= T#2S , Q=> , ET=> );
	
FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_FB_OilFlush:= 400;
END_IF*)

////////////////////////////////////////////////////////////////////// Holding oil phase
(* ################################################# *)
300:
CIP_output.CIP_Ready_for_OilFlush:=TRUE;
FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR

distep_FB_OilFlush:= 310;

(* ################################################# *)
310:
IF tankVolume.state.tankActlevel > 30 THEN
	CIP_output.CIP_Ready_for_OilFlush:=FALSE;
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_ErrTimeOut(IN:=FALSE);
	TON_Holding(IN:=FALSE);
	distep_FB_OilFlush:= 320;
ELSIF TON_ErrTimeOut.Q THEN
	state.err_flushing_timeout:=TRUE;
	distep_FB_OilFlush:= 5000;
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 5000;
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;	
END_IF

(* ################################################# *)
320:
state.holdingPhase:=TRUE;
TON_Holding(IN:=TRUE, PT:=timHoldingTime);

IF TON_Holding.Q THEN
	state.holdingPhase:=FALSE;
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_ErrTimeOut(IN:=FALSE);
	TON_Holding(In:=FALSE);
	distep_FB_OilFlush:= 400;
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 5000;
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;	
END_IF
	
/////////////////////////////////////////////////////////////////////////////////////////////////////////
(* ################################################# *)
400:
CIP_output.CIP_blow_request := TRUE;
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= TRUE;
	nozzles[inx].close:= FALSE;
END_FOR
IF (*NOT CIP_input.CIP_OilFlushStarted AND*) tankVolume.state.tankActlevel < 1 THEN
	distep_FB_OilFlush:= 410;
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 1000;	
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;
END_IF

(* ################################################# *)
410:
FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
inx:=1;
TON_NozzleCloseDelay(IN:=FALSE);
TON_NozzleOpen(IN:=FALSE);
distep_FB_OilFlush:= 420;

(* ################################################# *)
420:
nozzles[inx].open:= TRUE;
nozzles[inx].close:= FALSE;

TON_NozzleCloseDelay(IN:= TRUE, PT:= timNozzlesDelayClose, Q=> , ET=> );
IF TON_NozzleCloseDelay.Q THEN
	IF inx>1 THEN
		nozzles[inx-1].close:= TRUE;
		nozzles[inx-1].open:= FALSE;
	ELSE
		nozzles[MAX_NR_NOZZLES].close:=TRUE;
		nozzles[MAX_NR_NOZZLES].open:=FALSE;
	END_IF
END_IF

TON_NozzleOpen(IN:=TRUE,PT:=T#5S);
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_ErrTimeOut(IN:=FALSE);
	distep_FB_OilFlush:= 430;
ELSIF TON_ErrTimeOut.Q THEN
	state.err_flushing_timeout:=TRUE;
	distep_FB_OilFlush:= 5000;
ELSIF (NOT xStartOilFlush) THEN
	distep_FB_OilFlush:= 5000;
ELSIF xAlarm THEN
	distep_FB_OilFlush:= 1000;	
END_IF

(* ################################################# *)
430:
inx:=inx+1;
IF inx>MAX_NR_NOZZLES THEN
	tankPressure.drive.stop();
	distep_FB_OilFlush:= 500;
ELSE
	distep_FB_OilFlush:= 420;
END_IF	

(* ################################################# *)
500: 
FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
CIP_output.CIP_OilFlush_Completed:=TRUE;
tankPressure.drive.releasePressure();
TON_PressureRelease(IN:=TRUE,PT:=T#15S);
IF tankPressure.state.rPressureValue<0.2 OR TON_PressureRelease.Q THEN
	TON_PressureRelease(IN:=FALSE);
	distep_FB_OilFlush:= 800;
END_IF

(* ################################################# *)
800:
sealingCleanValve.fastStop ();
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_NozzleOpen.Q) THEN
	distep_FB_OilFlush:= 850;//810;	
END_IF

(* ################################################# *)
850:
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
vT_CIPValve.fastStop();
vI_sprayball.fastStop();
vH_Sprayball.fastStop();
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
CIP_output.CIP_OilFlush_Completed:=FALSE;
CIP_output.CIP_blow_request := FALSE;
state.runing:= FALSE;
state.done:= TRUE;
distep_FB_OilFlush:= 1000;


(* ################################################# *)
1000:
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
CIP_output.CIP_OilFlush_Completed:=FALSE;
CIP_output.CIP_blow_request := FALSE;
vT_CIPValve.fastStop();
vI_sprayball.fastStop();
vH_Sprayball.fastStop();
TON_NozzleOpen(IN:= FALSE);
tankPressure.drive.stop ();
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR

distep_FB_OilFlush:= 1010;

(* ################################################# *)
1010:
TON_PressureRelease(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_PressureRelease.Q THEN
	TON_PressureRelease(IN:= FALSE);
	distep_FB_OilFlush:= 1020;	
END_IF

(* ################################################# *)
1020:
tankPressure.drive.stop ();
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
vT_CIPValve.fastStop();
vI_sprayball.fastStop();
vH_Sprayball.fastStop();
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
CIP_output.CIP_OilFlush_Completed:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
CIP_output.CIP_blow_request := FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
xStartOilFlush:= FALSE;
state.runing:= FALSE;
distep_FB_OilFlush:= 1030;

(* ################################################# *)
1030:
TON_PressureRelease(IN:= TRUE, PT:= T#3S, Q=> , ET=> );
IF TON_PressureRelease.Q THEN
	TON_PressureRelease(IN:= FALSE);
	distep_FB_OilFlush:= 1040;	
END_IF

(* ################################################# *)
1040:
sealingCleanValve.fastStop ();
tankPressure.drive.stop ();
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
vT_CIPValve.fastStop();
vI_sprayball.fastStop();
vH_Sprayball.fastStop();
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
CIP_output.CIP_OilFlush_Completed:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
CIP_output.CIP_blow_request := FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
xStartOilFlush:= FALSE;
state.runing:= FALSE;
distep_FB_OilFlush:= 0;

(* ################################################# *)
(* ################################################# *)
5000:
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
CIP_output.CIP_OilFlush_Completed:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
CIP_output.CIP_blow_request := FALSE;
TON_NozzleOpen(IN:= FALSE);
tankPressure.drive.stop ();
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
	nozzles[inx].open:= FALSE;
END_FOR
distep_FB_OilFlush:= 5010;

(* ################################################# *)
5010:
TON_NozzleOpen(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_OilFlush:= 5020;	
END_IF

(* ################################################# *)
5020:
//sealingCleanValve.fastStop ();
tankPressure.drive.stop ();
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
vT_CIPValve.fastStop();
vI_sprayball.fastStop();
vH_Sprayball.fastStop();
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
CIP_output.CIP_OilFlush_Completed:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
CIP_output.CIP_blow_request := FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
xStartOilFlush:= FALSE;
state.runing:= FALSE;
distep_FB_OilFlush:= 5030;

(* ################################################# *)
5030:
TON_NozzleOpen(IN:= TRUE, PT:= T#3S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_OilFlush:= 5040;	
END_IF

(* ################################################# *)
5040:
sealingCleanValve.fastStop ();
tankPressure.drive.stop ();
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
vT_CIPValve.fastStop();
vI_sprayball.fastStop();
vH_Sprayball.fastStop();
CIP_output.CIP_Ready_for_OilFlush:=FALSE;
CIP_output.CIP_OilFlush_Completed:=FALSE;
CIP_output.CIP_purge_request:=FALSE;
CIP_output.CIP_blow_request := FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
xStartOilFlush:= FALSE;
state.runing:= FALSE;
distep_FB_OilFlush:= 0;


END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
