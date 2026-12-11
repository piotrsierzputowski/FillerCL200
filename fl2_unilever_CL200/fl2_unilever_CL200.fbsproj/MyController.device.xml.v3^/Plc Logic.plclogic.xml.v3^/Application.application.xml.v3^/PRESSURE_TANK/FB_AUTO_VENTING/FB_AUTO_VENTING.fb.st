__METADATA__
{
  "v3Meta": {
    "objectGuid": "a3debaa4-1d9c-4388-9acb-45eeb94bdaf1",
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
FUNCTION_BLOCK FB_AUTO_VENTING
VAR_INPUT
	xAlarm						: BOOL;
	draingValveOpen				: BOOL;
	param						: AUTO_VENTING_PARAM;
	CIP_input					: CIP_IN;
	dosingTimeOk				: BOOL;
END_VAR

VAR_IN_OUT
	tankVolume					: TANK_VOLUME;
	tankPressure				: TANK_PRESSURE;
	inputValve					: FB_ACTUATOR;
	colectorDrainValve1			: FB_ACTUATOR;
	colectorDrainValve2			: FB_ACTUATOR;
	vF_TankDrainValve			: FB_ACTUATOR;
	nozzleCleaning				: FB_NOZZLE_POS_CLEAN;
	sealingCleanValve			: FB_ACTUATOR;
	waterRinsingValveX			: FB_ACTUATOR;
	waterRinsingValveY			: FB_ACTUATOR;
	waterRinsingValveZ			: FB_ACTUATOR;
	manifoldvalveO				: FB_ACTUATOR;
	manifoldvalveP				: FB_ACTUATOR;
	manifoldvalveR				: FB_ACTUATOR;
	manifoldvalveS				: FB_ACTUATOR;
	nozzles						: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	CIP_output					: CIP_OUT;
	dosingModule				: PLC_DOSING;
	positionerValves			: ARRAY [1..MAX_NR_NOZZLES] OF FB_POS_VALVE;
	HSCSimFlow				: ARRAY [1..MAX_NR_NOZZLES] OF HSCSimple_TM3;
	correction				: ARRAY [1..MAX_NR_NOZZLES] OF REAL;
END_VAR

VAR_OUTPUT
	state						: AUTO_VENTING_STATE;	
END_VAR
VAR
	xStartVenting				: BOOL;
	distep_FB_AutoVenting		: DINT:= 0;
	
	timDelayStartVenting		: TIME;
	rStartVentingLevel			: REAL;
	TON_DelayStartVenting		: TON;
	
	timMaxTimeVenting			: TIME;
	TON_MaxTimeVenting			: TON;
	inx							: INT;
	
	TON_NozzleOpen				: TON;
	TON_NozzleCloseDelay		: TON;
	timNozzlesOpen				: TIME;
	timNozzlesDelayClose		: TIME;
	iCycleCount					: INT;
	
	timRinseOn					: TIME;
	timRinseOff					: TIME;
	timFinalRinse				: TIME;
	TON_RinseOn					: TON;
	TON_RinseOff				: TON;
	xDosingTimeErr				: BOOL;
	TON_OPRS					: TON;
	R_Vent_O					: R_TRIG;
	R_Vent_P					: R_TRIG;
	R_Vent_R					: R_TRIG;
	R_Vent_S					: R_TRIG;
	
	Nozzles_order				: ARRAY [1..32] OF INT;
	TON_tankLowLevel			: TON;
	
	ventingByDosing				: BOOL; //odpowietrzanie na objetosc lub na czas
	ventingByDosingDone		: BOOL;
	
	ventingFlowChanging		: BOOL;
	FlowOldValue			: ARRAY [1..MAX_NR_NOZZLES] OF DWORD;
	TON_NoFlow				: TON;
	TON_RstHSC				: TON;
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
timDelayStartVenting	:= REAL_TO_TIME (param.delayStartVenting * 1000);
timMaxTimeVenting		:= REAL_TO_TIME (param.maxTimeWork * 1000);

timNozzlesOpen			:= REAL_TO_TIME (param.nozlleOpen * 1000);
timNozzlesDelayClose	:= REAL_TO_TIME (param.nozzleDelay * 1000);

timRinseOn				:= REAL_TO_TIME (param.rinseOn * 1000);
timRinseOff				:= REAL_TO_TIME (param.rinseOff * 1000);
timFinalRinse			:= REAL_TO_TIME (param.finalrinse * 1000);

state.step				:= distep_FB_AutoVenting;
(* ################################################################################################################################ *)
IF distep_FB_AutoVenting >= 500 AND distep_FB_AutoVenting <= 700 THEN
	state.flushing := TRUE;
ELSE
	state.flushing := FALSE;
END_IF
(* ######################################################################################################### *)
IF distep_FB_AutoVenting >= 500 AND distep_FB_AutoVenting < 700 THEN
	state.testCyclesRunning := TRUE;
ELSE
	state.testCyclesRunning := FALSE;
END_IF
(* ######################################################################################################### *)

//nozzlesOrder();
//dosingModule.drive.plcNozzleDosing[1].drive.HSCSimFlow.CurrentValue;

(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_FB_AutoVenting OF

(* ################################################# *)
0:
state.errNoFlow:=FALSE;
state.errDosingTime:=FALSE;
IF xStartVenting  THEN
	state.done:= FALSE;
	state.runing:= TRUE;
	state.productSum:=0;
	iCycleCount:= param.cycleRepeat;
	distep_FB_AutoVenting:= 50;//10;
END_IF

(* ################################################# *)
10:
nozzleCleaning.init ();
distep_FB_AutoVenting:= 20;

(* ################################################# *)
20:
nozzleCleaning.start ();
distep_FB_AutoVenting:= 30;

(* ################################################# *)
30:
IF nozzleCleaning.state.done THEN
	distep_FB_AutoVenting:= 50;
ELSIF nozzleCleaning.state.error THEN
	distep_FB_AutoVenting:= 5000;	
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
END_IF

(* ################################################# *)
50:
FOR inx:=1 TO MAX_NR_NOZZLES DO
	positionerValves[inx].openValve();
END_FOR

//sealingCleanValve.fastStart ();
tankVolume.drive.runWork ();
//tankPressure.drive.start();
tankPressure.drive.releasePressure();
distep_FB_AutoVenting:= 60;

(* ################################################# *)
60:
tankPressure.drive.releasePressure();

IF tankVolume.state.tankLowLevel THEN // IF low level, do NOT open F valve to drop first phase, wait for minimum level
	IF tankVolume.state.tankMinLevel THEN
		distep_FB_AutoVenting:= 70;
	END_IF	
ELSE  // IF NO low level, drop first mixed phase through valve F, then wait for minimum level - go to 80 - NOT ACTIVE NOW
	distep_FB_AutoVenting:= 80;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
70:
tankPressure.drive.start();
distep_FB_AutoVenting:= 100;

(* ################################################# *)
80:
tankPressure.drive.start();
distep_FB_AutoVenting:= 85;

(* ################################################# *)
85:
IF tankVolume.state.tankActlevel > 3.0 THEN
	vF_TankDrainValve.fastStart();
	distep_FB_AutoVenting:= 90;	
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
90:
IF NOT vF_TankDrainValve.state.out THEN
	vF_TankDrainValve.fastStart();
END_IF

IF tankVolume.state.tankActlevel < 1.0 THEN
	vF_TankDrainValve.fastStop();
	distep_FB_AutoVenting:= 100;	
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
100:
IF tankPressure.state.xPressureValueOk AND tankVolume.state.tankMinLevel AND tankVolume.state.done THEN
	distep_FB_AutoVenting:= 105;	
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
105:
CIP_output.CIP_purge_request:=TRUE;
IF CIP_input.CIP_Purge_ready THEN
	distep_FB_AutoVenting:= 110;	
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
110:
colectorDrainValve1.fastStart ();
colectorDrainValve2.fastStart ();
inputValve.fastStart ();
inx:=1;
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF colectorDrainValve1.state.outOK AND colectorDrainValve2.state.outOK AND (NOT TON_NozzleOpen.Q) AND (NOT TON_NozzleCloseDelay.Q) THEN
	distep_FB_AutoVenting:= 120;//300;	
END_IF

(* ################################################# *)
120:

inx:=1;
IF param.testCyclesOnly THEN
	IF param.testCycles > 0 THEN
		state.firstNozzleTestCycles:=TRUE;
		FOR inx:=1 TO MAX_NR_NOZZLES DO
			positionerValves[inx].setPosition();
		END_FOR	
		iCycleCount:=5;//param.testCycles;
		distep_FB_AutoVenting:= 450;//500;
	ELSE
		distep_FB_AutoVenting:= 700;
	END_IF
ELSE
	IF NOT param.ventingByDose THEN
		(*TON_RinseOn(IN:=FALSE);
		distep_FB_AutoVenting:= 130;*)
		IF param.nozzleGroup = 0 THEN
			nozzlesOrder();
			//distep_FB_AutoVenting:= 200;
			distep_FB_AutoVenting:= 220;//200;
		ELSIF param.nozzleGroup = 1 THEN
			distep_FB_AutoVenting:= 300;
		ELSE
			distep_FB_AutoVenting:= 360;
		END_IF
	ELSE
		TON_NozzleOpen(IN:= FALSE);
		dosingModule.drive.init();
		distep_FB_AutoVenting:= 250;
	END_IF
END_IF

(* ################################################# *)
130:
colectorDrainValve1.fastStart ();
colectorDrainValve2.fastStart ();

manifoldvalveO.fastStart();	
manifoldvalveP.fastStart();	
manifoldvalveR.fastStart();	
manifoldvalveS.fastStart();	

IF manifoldvalveO.state.outOK AND manifoldvalveP.state.outOK AND manifoldvalveR.state.outOK AND manifoldvalveS.state.outOK THEN
	TON_RinseOn.IN:=TRUE;
END_IF

TON_RinseOn(PT:=timNozzlesDelayClose);

IF TON_RinseOn.Q THEN
	TON_RinseOn(IN:=FALSE);
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
	
	IF param.nozzleGroup = 0 THEN
		distep_FB_AutoVenting:= 200;
	ELSIF param.nozzleGroup = 1 THEN
		distep_FB_AutoVenting:= 300;
	ELSE
		distep_FB_AutoVenting:= 360;
	END_IF
END_IF

////////////////////////////////////////////////////////////////////// By one
(* ################################################# *)
200:
IF tankVolume.state.tankLowLevel AND CIP_input.CIP_Purge_ready THEN
	nozzles[inx].open:= TRUE;
	nozzles[inx].close:= FALSE;
END_IF

IF NOT CIP_input.CIP_Purge_ready THEN
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;	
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

//////////////////////////////////////////////////////////////////////
R_Vent_O(CLK:=inx=1);
R_Vent_P(CLK:=inx=16);
R_Vent_R(CLK:=inx=17);
R_Vent_S(CLK:=inx=32);
TON_OPRS(IN:=NOT manifoldvalveO.inEndSensor OR
	 NOT manifoldvalveP.inEndSensor OR
	 NOT manifoldvalveR.inEndSensor OR
	 NOT manifoldvalveS.inEndSensor,PT:=T#1S);

IF R_Vent_O.Q THEN
	manifoldvalveO.fastStart();	
END_IF
IF R_Vent_P.Q THEN
	manifoldvalveP.fastStart();	
END_IF
IF R_Vent_R.Q THEN
	manifoldvalveR.fastStart();	
END_IF
IF R_Vent_S.Q THEN
	manifoldvalveS.fastStart();	
END_IF
	 
IF (inx<>1 AND inx<>16 AND inx<>17 AND inx<>32) OR TON_OPRS.Q THEN
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
END_IF

////////////////////////////////////////////

TON_NozzleOpen(IN:= (*TRUE*) CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
	distep_FB_AutoVenting:= 210;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 5000;	
END_IF

(* ################################################# *)
210:
//waterRinsingValveY.fastStop();
//waterRinsingValveZ.fastStop();
inx:=inx+1;
IF inx>MAX_NR_NOZZLES THEN
	distep_FB_AutoVenting:= 400;
ELSE//IF CIP_input.CIP_Purge_ready THEN
	distep_FB_AutoVenting:= 200;
//ELSIF (NOT xStartVenting) THEN
//	distep_FB_AutoVenting:= 5000;
END_IF	

////////////////////////////////////////////////////////////////////// By one from inside using array
(* ################################################# *)
220:
IF tankVolume.state.tankLowLevel AND CIP_input.CIP_Purge_ready THEN
	nozzles[Nozzles_order[inx]].open:= TRUE;
	nozzles[Nozzles_order[inx]].close:= FALSE;
END_IF

IF NOT CIP_input.CIP_Purge_ready THEN
	nozzles[Nozzles_order[inx]].open:= FALSE;
	nozzles[Nozzles_order[inx]].close:= TRUE;	
END_IF

TON_NozzleCloseDelay(IN:= TRUE, PT:= timNozzlesDelayClose, Q=> , ET=> );
IF TON_NozzleCloseDelay.Q THEN
	IF inx>1 THEN
		nozzles[Nozzles_order[inx-1]].close:= TRUE;
		nozzles[Nozzles_order[inx-1]].open:= FALSE;
	ELSE
		nozzles[Nozzles_order[MAX_NR_NOZZLES]].close:=TRUE;
		nozzles[Nozzles_order[MAX_NR_NOZZLES]].open:=FALSE;
	END_IF
END_IF

//////////////////////////////////////////////////////////////////////
R_Vent_O(CLK:=Nozzles_order[inx]=1);
R_Vent_P(CLK:=Nozzles_order[inx]=16);
R_Vent_R(CLK:=Nozzles_order[inx]=17);
R_Vent_S(CLK:=Nozzles_order[inx]=32);
TON_OPRS(IN:=NOT manifoldvalveO.inEndSensor OR
	 NOT manifoldvalveP.inEndSensor OR
	 NOT manifoldvalveR.inEndSensor OR
	 NOT manifoldvalveS.inEndSensor,PT:=T#200MS);

IF R_Vent_O.Q THEN
	manifoldvalveO.fastStart();	
END_IF
IF R_Vent_P.Q THEN
	manifoldvalveP.fastStart();	
END_IF
IF R_Vent_R.Q THEN
	manifoldvalveR.fastStart();	
END_IF
IF R_Vent_S.Q THEN
	manifoldvalveS.fastStart();	
END_IF
	 
IF (Nozzles_order[inx]<>1 AND Nozzles_order[inx]<>16 AND Nozzles_order[inx]<>17 AND Nozzles_order[inx]<>32) OR TON_OPRS.Q THEN
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
END_IF

////////////////////////////////////////////

TON_NozzleOpen(IN:= (*TRUE*) CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	manifoldvalveO.fastStop();
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveS.fastStop();
	distep_FB_AutoVenting:= 230;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 5000;	
END_IF

(* ################################################# *)
230:
//waterRinsingValveY.fastStop();
//waterRinsingValveZ.fastStop();
inx:=inx+1;
IF inx>MAX_NR_NOZZLES THEN
	distep_FB_AutoVenting:= 400;
ELSE//IF CIP_input.CIP_Purge_ready THEN
	distep_FB_AutoVenting:= 220;
//ELSIF (NOT xStartVenting) THEN
//	distep_FB_AutoVenting:= 5000;
END_IF	

/////////////////////////////////////////////////////////// All by dosing
(* ################################################# *)
250:
colectorDrainValve1.fastStart ();
colectorDrainValve2.fastStart ();

manifoldvalveO.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveO.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveO.faststop();
	distep_FB_AutoVenting:= 255;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
255:
manifoldvalveP.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveP.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveP.faststop();
	distep_FB_AutoVenting:= 260;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
260:
manifoldvalveR.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveR.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveR.faststop();
	distep_FB_AutoVenting:= 265;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
265:
manifoldvalveS.fastStart();
TON_NozzleOpen(IN:= NOT manifoldvalveS.inEndSensor, PT:=T#200MS);

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:=FALSE);
	manifoldvalveS.faststop();
	distep_FB_AutoVenting:= 270;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
270:
manifoldvalveO.faststop();
manifoldvalveP.faststop();
manifoldvalveR.faststop();
manifoldvalveS.faststop();
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
TON_MaxTimeVenting(IN:=FALSE);
TON_NoFlow(IN:=FALSE);
dosingModule.drive.init();
distep_FB_AutoVenting:= 272;



(* ################################################# *)
272:
FOR inx := 1 TO MAX_NR_NOZZLES DO
	HSCSimFlow[inx].Sync:= TRUE;	
END_FOR
TON_RstHSC(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_RstHSC.Q) THEN
	distep_FB_AutoVenting:= 274;	
END_IF

(* ################################################# *)
274:
TON_RstHSC(IN:= TRUE, PT:= T#50MS, Q=> , ET=> );
IF TON_RstHSC.Q THEN
	FOR inx := 1 TO MAX_NR_NOZZLES DO
		HSCSimFlow[inx].Sync:= FALSE;	
	END_FOR
	distep_FB_AutoVenting:= 275;
END_IF

(* ################################################# *)
275:
IF tankVolume.state.tankMinLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF
distep_FB_AutoVenting:= 280;


(* ################################################# *)
280:
IF NOT colectorDrainValve1.state.out THEN 
	colectorDrainValve1.fastStart ();
END_IF
IF NOT colectorDrainValve2.state.out THEN 
	colectorDrainValve2.fastStart ();
END_IF

ventingByDosingDone:=TRUE;
ventingFlowChanging:=TRUE;

TON_MaxTimeVenting(IN:=CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel AND colectorDrainValve1.state.outOK AND colectorDrainValve2.state.outOK,PT:=T#180S);

IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		IF HSCSimFlow[inx].CurrentValue < param.ventingDose THEN
			nozzles[inx].open:= TRUE;
			nozzles[inx].close:= FALSE;
		END_IF
	END_FOR
END_IF

FOR inx := 1 TO MAX_NR_NOZZLES DO
	IF HSCSimFlow[inx].CurrentValue > param.ventingDose THEN
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	ELSE
		ventingByDosingDone := FALSE;		
	END_IF
	
	IF (HSCSimFlow[inx].CurrentValue = FlowOldValue[inx]) AND (HSCSimFlow[inx].CurrentValue < param.ventingDose) THEN
		ventingFlowChanging:=FALSE;
	END_IF
	FlowOldValue[inx]:=HSCSimFlow[inx].CurrentValue;
END_FOR

TON_NoFlow(IN:=NOT ventingFlowChanging, PT:=T#10S);

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q OR NOT (colectorDrainValve1.state.outOK AND colectorDrainValve2.state.outOK) THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

IF ventingByDosingDone THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 290;
//ELSIF NOT CIP_input.CIP_Purge_ready THEN
//	distep_FB_AutoVenting:= 5000;
ELSIF TON_MaxTimeVenting.Q THEN
	state.errDosingTime := TRUE;
	distep_FB_AutoVenting:= 1000;
(*ELSIF TON_NoFlow.Q THEN
	state.errNoFlow := TRUE;
	distep_FB_AutoVenting:= 1000;*)
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF
	
(* ################################################# *)
290:
TON_NozzleOpen(IN:= TRUE, PT:= T#2S , Q=> , ET=> );
	
FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_FB_AutoVenting:= 400;
END_IF	

///////////////////////////////////////////////////////////////////// By 8
(* ################################################# *)
300:
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO 8 DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=1 TO 8 DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

IF manifoldvalveO.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
//IF NOT TON_NozzleCloseDelay.Q THEN
	//manifoldvalveO.fastStart();	
//END_IF
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveO.fastStop();
END_IF
(*TON_RinseOff(IN:=TRUE,PT:=timRinseOff);
IF TON_RinseOff.Q THEN
	TON_RinseOn(IN:=TRUE, PT:=timRinseon);
END_IF
IF TON_RinseON.Q THEN
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
END_IF
IF NOT TON_RinseOn.Q AND TON_RinseOff.Q THEN
	waterRinsingValveY.fastStart();
ELSE
	waterRinsingValveY.fastStop();
	waterRinsingValveZ.fastStop();
END_IF*)

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 310;
//ELSIF NOT CIP_input.CIP_Purge_ready THEN
//	distep_FB_AutoVenting:= 5000;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
310:
FOR inx :=1 TO 8 DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=9 TO 16 DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=9 TO 16 DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveO.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

IF manifoldvalveP.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
//IF NOT TON_NozzleCloseDelay.Q THEN
//	manifoldvalveP.fastStart();	
//END_IF
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveP.fastStop();
END_IF
(*TON_RinseOff(IN:=TRUE,PT:=timRinseOff);
IF TON_RinseOff.Q THEN
	TON_RinseOn(IN:=TRUE, PT:=timRinseon);
END_IF
IF TON_RinseON.Q THEN
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
END_IF
IF NOT TON_RinseOn.Q AND TON_RinseOff.Q THEN
	waterRinsingValveY.fastStart();
ELSE
	waterRinsingValveY.fastStop();
	waterRinsingValveZ.fastStop();
END_IF*)

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 320;
//ELSIF NOT CIP_input.CIP_Purge_ready THEN
//	distep_FB_AutoVenting:= 5000;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
320:
FOR inx :=9 TO 16 DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=17 TO 24 DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=17 TO 24 DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveP.fastStop();
manifoldvalveO.fastStop();
manifoldvalveS.fastStop();

IF manifoldvalveR.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
//IF NOT TON_NozzleCloseDelay.Q THEN
//	manifoldvalveR.fastStart();	
//END_IF
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveR.fastStop();
END_IF
(*TON_RinseOff(IN:=TRUE,PT:=timRinseOff);
IF TON_RinseOff.Q THEN
	TON_RinseOn(IN:=TRUE, PT:=timRinseon);
END_IF
IF TON_RinseON.Q THEN
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
END_IF
IF NOT TON_RinseOn.Q AND TON_RinseOff.Q THEN
	waterRinsingValveY.fastStart();
ELSE
	waterRinsingValveY.fastStop();
	waterRinsingValveZ.fastStop();
END_IF*)

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 330;
//ELSIF NOT CIP_input.CIP_Purge_ready THEN
//	distep_FB_AutoVenting:= 5000;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF
	
(* ################################################# *)
330:
FOR inx :=17 TO 24 DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=25 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=25 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveO.fastStop();

IF manifoldvalveS.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
//IF NOT TON_NozzleCloseDelay.Q THEN
//	manifoldvalveS.fastStart();	
//END_IF
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveS.fastStop();
END_IF
(*TON_RinseOff(IN:=TRUE,PT:=timRinseOff);
IF TON_RinseOff.Q THEN
	TON_RinseOn(IN:=TRUE, PT:=timRinseon);
END_IF
IF TON_RinseON.Q THEN
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
END_IF
IF NOT TON_RinseOn.Q AND TON_RinseOff.Q THEN
	waterRinsingValveY.fastStart();
ELSE
	waterRinsingValveY.fastStop();
	waterRinsingValveZ.fastStop();
END_IF*)

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 340;
//ELSIF NOT CIP_input.CIP_Purge_ready THEN
//	distep_FB_AutoVenting:= 5000;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF;
	
(* ################################################# *)
340:

FOR inx :=25 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

distep_FB_AutoVenting:= 400;

/////////////////////////////////////////////////////////// All
(* ################################################# *)
360:
IF tankVolume.state.tankLowLevel THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= TRUE;
		nozzles[inx].close:= FALSE;
	END_FOR
END_IF

TON_tankLowLevel(IN:= NOT (CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel), PT:= timNozzlesOpen, Q=> , ET=> );
IF NOT CIP_input.CIP_Purge_ready OR TON_tankLowLevel.Q THEN
	FOR inx :=1 TO MAX_NR_NOZZLES DO
		nozzles[inx].open:= FALSE;
		nozzles[inx].close:= TRUE;
	END_FOR	
END_IF

IF manifoldvalveO.state.outOK AND manifoldvalveP.state.outOK AND manifoldvalveR.state.outOK AND manifoldvalveS.state.outOK THEN
	TON_NozzleCloseDelay.IN:=TRUE;
END_IF
TON_NozzleCloseDelay(PT:=timNozzlesDelayClose);
//IF NOT TON_NozzleCloseDelay.Q THEN
//	manifoldvalveO.fastStart();
//	manifoldvalveP.fastStart();
//	manifoldvalveR.fastStart();
//	manifoldvalveS.fastStart();	
//END_IF
IF TON_NozzleCloseDelay.Q THEN
	manifoldvalveP.fastStop();
	manifoldvalveR.fastStop();
	manifoldvalveO.fastStop();
	manifoldvalveS.fastStop();
END_IF
(*TON_RinseOff(IN:=TRUE,PT:=timRinseOff);
IF TON_RinseOff.Q THEN
	TON_RinseOn(IN:=TRUE, PT:=timRinseon);
END_IF
IF TON_RinseON.Q THEN
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
END_IF
IF NOT TON_RinseOn.Q AND TON_RinseOff.Q THEN
	waterRinsingValveY.fastStart();
ELSE
	waterRinsingValveY.fastStop();
	waterRinsingValveZ.fastStop();
END_IF*)

TON_NozzleOpen(IN:= CIP_input.CIP_Purge_ready AND tankVolume.state.tankLowLevel, PT:= timNozzlesOpen, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 370;
//ELSIF NOT CIP_input.CIP_Purge_ready THEN
//	distep_FB_AutoVenting:= 5000;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF;
	
(* ################################################# *)
370:

FOR inx :=1 TO MAX_NR_NOZZLES DO
	nozzles[inx].open:= FALSE;
	nozzles[inx].close:= TRUE;
END_FOR
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();

distep_FB_AutoVenting:= 400;
(* ################################################# *)
400: 
IF (iCycleCount > 0) THEN
	iCycleCount:= iCycleCount - 1;
END_IF
distep_FB_AutoVenting:= 410;

(* ################################################# *)
410: 
IF iCycleCount > 0 THEN
	distep_FB_AutoVenting:= 120;
ELSE
	IF param.testCycles > 0 THEN
		state.firstNozzleTestCycles:=TRUE;
		FOR inx:=1 TO MAX_NR_NOZZLES DO
			positionerValves[inx].setPosition();
		END_FOR	
		iCycleCount:=5;//param.testCycles;
		distep_FB_AutoVenting:= 450;//500;
	ELSE
		distep_FB_AutoVenting:= 700;
	END_IF
END_IF

//////////////////////////////////////////////////////////////////////////////Test cycles through nozzle nr 1 to calculate Burkert position
450:

FOR inx:=1 TO MAX_NR_NOZZLES DO
	state.productSum:=state.productSum+HSCSimFlow[inx].CurrentValue/10;
END_FOR	

dosingModule.drive.init ();
distep_FB_AutoVenting:= 451;

451:
TON_NozzleOpen(IN:= TRUE, PT:= T#6S);

IF NOT colectorDrainValve1.state.out THEN 
	colectorDrainValve1.fastStart ();
END_IF
IF NOT colectorDrainValve2.state.out THEN 
	colectorDrainValve2.fastStart ();
END_IF

IF TON_NozzleOpen.Q AND CIP_input.CIP_Purge_ready AND  tankVolume.state.tankLowLevel THEN
	TON_NozzleOpen(IN:=FALSE);
	distep_FB_AutoVenting:= 455;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################ *)
455:
dosingModule.drive.runModule ();	
distep_FB_AutoVenting:= 460;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ###################################### *)
460:
dosingModule.drive.start ();
distep_FB_AutoVenting:= 470;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ###################################### *)
470:
IF dosingModule.state.done THEN
	distep_FB_AutoVenting:= 480;
ELSIF dosingModule.state.error THEN
	distep_FB_AutoVenting:= 5000;
END_IF
	
IF (NOT xStartVenting) THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
480: 
iCycleCount:= iCycleCount - 1;
distep_FB_AutoVenting:= 490;

(* ################################################# *)
490: 
IF iCycleCount > 0 THEN
	distep_FB_AutoVenting:= 450;
ELSE
	IF param.testCycles > 0 THEN
		state.firstNozzleTestCycles:=FALSE;
		FOR inx:=2 TO MAX_NR_NOZZLES DO
			correction[inx]:=correction[1]; //przepisanie korekt z wylewki 1 do wszystkich burkertow
			//positionerValves[inx].setPosition();
		END_FOR	
		iCycleCount:=param.testCycles;
		distep_FB_AutoVenting:= 500;
	ELSE
		distep_FB_AutoVenting:= 700;
	END_IF
END_IF

////////////////////////////////////////////////////////////////////////////// test cycles

500:
FOR inx:=1 TO MAX_NR_NOZZLES DO
//	correction[inx]:=correction[1];
	positionerValves[inx].setPosition(); //ustawienie wszystkich burrkertow na pozycje z korekta obliczona na 1 wylewce
END_FOR	

FOR inx:=1 TO MAX_NR_NOZZLES DO
	state.productSum:=state.productSum+HSCSimFlow[inx].CurrentValue/10;
END_FOR	

dosingModule.drive.init ();
distep_FB_AutoVenting:= 501;

501:
TON_NozzleOpen(IN:= TRUE, PT:= T#6S);

IF NOT colectorDrainValve1.state.out THEN 
	colectorDrainValve1.fastStart ();
END_IF
IF NOT colectorDrainValve2.state.out THEN 
	colectorDrainValve2.fastStart ();
END_IF

IF TON_NozzleOpen.Q AND CIP_input.CIP_Purge_ready AND  tankVolume.state.tankLowLevel AND (colectorDrainValve1.state.outOK AND colectorDrainValve2.state.outOK) THEN
	TON_NozzleOpen(IN:=FALSE);
	distep_FB_AutoVenting:= 505;
END_IF

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################ *)
505:
dosingModule.drive.runModule ();	
distep_FB_AutoVenting:= 510;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ###################################### *)
510:
waterRinsingValveY.fastStart();
waterRinsingValveZ.fastStart();

dosingModule.drive.start ();
distep_FB_AutoVenting:= 520;

IF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ###################################### *)
520:
//dosingModule.drive.start ();
IF dosingModule.state.done THEN
	distep_FB_AutoVenting:= 530;
ELSIF dosingModule.state.error THEN
	distep_FB_AutoVenting:= 5000;
END_IF
	
IF (NOT xStartVenting) THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	dosingModule.drive.stop ();
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
530: 
//waterRinsingValveY.fastStop();
//waterRinsingValveZ.fastStop();


//IF (iCycleCount > 0) THEN
	iCycleCount:= iCycleCount - 1;
//END_IF
distep_FB_AutoVenting:= 540;

(* ################################################# *)
540: 
IF iCycleCount > 0 THEN //next test cycle
	distep_FB_AutoVenting:= 500;
ELSIF iCycleCount > -5 AND NOT dosingTimeOk THEN //max 5 additional test cycles to get target dosing time
	distep_FB_AutoVenting:= 700;//500;
ELSIF iCycleCount > -5 AND dosingTimeOk THEN
	distep_FB_AutoVenting :=700;
ELSE
	distep_FB_AutoVenting:= 700;
	//xDosingTimeErr:=TRUE;
END_IF

(*IF iCycleCount > 0 THEN
	distep_FB_AutoVenting:= 500;
ELSE
	distep_FB_AutoVenting:= 700;	
END_IF*)
///////////////////////////////////////////////////////////////////////////////////



(* ################################################# *)
700:
waterRinsingValveX.fastStart();
waterRinsingValveY.fastStart();
waterRinsingValveZ.fastStart();

TON_RinseOn(IN:=CIP_input.CIP_Purge_ready,PT:=timFinalRinse);
IF TON_RinseOn.Q THEN
	waterRinsingValveX.fastStop();
	waterRinsingValveY.fastStop();
	waterRinsingValveZ.fastStop();
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 710;
(*ELSIF NOT CIP_input.CIP_Purge_ready THEN
	distep_FB_AutoVenting:= 5000;*)
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
710:
//CIP_output.CIP_purge_request:=FALSE;
TON_RinseOn(IN:=TRUE,PT:=T#3S);
IF TON_RinseOn.Q AND waterRinsingValveX.state.inOK AND waterRinsingValveY.state.inOK AND waterRinsingValveZ.state.inOK THEN
	TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
	TON_RinseOff(IN:=FALSE);
	TON_RinseOn(IN:=FALSE);
	distep_FB_AutoVenting:= 720;
(*ELSIF NOT CIP_input.CIP_Purge_ready THEN
	distep_FB_AutoVenting:= 5000;*)
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
720:
IF draingValveOpen THEN
	distep_FB_AutoVenting:= 730;
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF

(* ################################################# *)
730:
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_NozzleOpen.Q) THEN
	distep_FB_AutoVenting:= 740;	
END_IF
(*ELSIF NOT CIP_input.CIP_Purge_ready THEN
	distep_FB_AutoVenting:= 5000;*)
740:
TON_NozzleOpen(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	distep_FB_AutoVenting:= 800;	
ELSIF (NOT draingValveOpen) THEN
	distep_FB_AutoVenting:= 710;	
ELSIF (NOT xStartVenting) THEN
	distep_FB_AutoVenting:= 1000;	
ELSIF xAlarm THEN
	distep_FB_AutoVenting:= 1000;
END_IF


(* ################################################# *)
(* ################################################# *)
800:
sealingCleanValve.fastStop ();
TON_NozzleOpen(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_NozzleOpen.Q) THEN
	distep_FB_AutoVenting:= 850;//810;	
END_IF


(* ################################################# *)
810:
TON_NozzleOpen(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= 820;	
END_IF

(* ################################################# *)
820:
nozzleCleaning.init ();
distep_FB_AutoVenting:= 830;

(* ################################################# *)
830:
nozzleCleaning.back ();
distep_FB_AutoVenting:= 840;

(* ################################################# *)
840:
IF nozzleCleaning.state.doneBack THEN
	distep_FB_AutoVenting:= 850;	
ELSIF (NOT xStartVenting) THEN
	nozzleCleaning.stop ();
	distep_FB_AutoVenting:= 5000;	
ELSIF xAlarm THEN
	nozzleCleaning.stop ();
	distep_FB_AutoVenting:= 5000;
END_IF

(* ################################################# *)
850:
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
CIP_output.CIP_purge_request:=FALSE;
state.runing:= FALSE;
state.done:= TRUE;
distep_FB_AutoVenting:= 1000;


(* ################################################# *)
1000:
CIP_output.CIP_purge_request:=FALSE;
TON_NozzleOpen(IN:= FALSE);
//sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
inputValve.fastStop ();
//colectorDrainValve1.fastStop ();
//colectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
state.firstNozzleTestCycles:=FALSE;
//CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
//FOR inx:= 1 TO MAX_NR_NOZZLES DO
//	nozzles[inx].close:= TRUE;
//END_FOR
//IF xDosingTimeErr THEN
//	xDosingTimeErr:=FALSE;
//	state.errDosingTime:=TRUE;
distep_FB_AutoVenting:= 1010;

(* ################################################# *)
1010:
TON_NozzleOpen(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= 1020;	
END_IF

(* ################################################# *)
1020:
//sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
inputValve.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
distep_FB_AutoVenting:= 1030;

(* ################################################# *)
1030:
TON_NozzleOpen(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= 1040;	
END_IF

(* ################################################# *)
1040:
sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
inputValve.fastStop ();
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
distep_FB_AutoVenting:= 0;

(* ################################################# *)
(* ################################################# *)
5000:
CIP_output.CIP_purge_request:=FALSE;
TON_NozzleOpen(IN:= FALSE);
//sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
inputValve.fastStop ();
//colectorDrainValve1.fastStop ();
//colectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
distep_FB_AutoVenting:= 5010;

(* ################################################# *)
5010:
TON_NozzleOpen(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= 5020;	
END_IF

(* ################################################# *)
5020:
//sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
inputValve.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
distep_FB_AutoVenting:= 5030;

(* ################################################# *)
5030:
TON_NozzleOpen(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF TON_NozzleOpen.Q THEN
	TON_NozzleOpen(IN:= FALSE);
	distep_FB_AutoVenting:= 5040;	
END_IF

(* ################################################# *)
5040:
sealingCleanValve.fastStop ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
inputValve.fastStop ();
colectorDrainValve1.fastStop ();
colectorDrainValve2.fastStop ();
waterRinsingValveX.fastStop();
waterRinsingValveY.fastStop();
waterRinsingValveZ.fastStop();
manifoldvalveO.fastStop();
manifoldvalveP.fastStop();
manifoldvalveR.fastStop();
manifoldvalveS.fastStop();
vF_TankDrainValve.fastStop();
CIP_output.CIP_purge_request:=FALSE;
FOR inx:= 1 TO MAX_NR_NOZZLES DO
	nozzles[inx].close:= TRUE;
END_FOR
IF xDosingTimeErr THEN
	xDosingTimeErr:=FALSE;
	state.errDosingTime:=TRUE;
END_IF
xStartVenting:= FALSE;
state.runing:= FALSE;
state.firstNozzleTestCycles:=FALSE;
distep_FB_AutoVenting:= 0;


END_CASE

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
