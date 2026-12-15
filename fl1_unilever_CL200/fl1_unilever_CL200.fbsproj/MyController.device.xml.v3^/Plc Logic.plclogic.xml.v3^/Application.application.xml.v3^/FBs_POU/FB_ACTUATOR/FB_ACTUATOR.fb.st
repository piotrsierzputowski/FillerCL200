__METADATA__
{
  "v3Meta": {
    "objectGuid": "652e419c-3153-4d3a-8a40-35e8fb8b2d11",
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
FUNCTION_BLOCK FB_ACTUATOR
(*
	Purpose     : Controls a generic pneumatic actuator/valve with start/stop delays, optional sensor trigger and open/close end-sensor timeout errors.
	Called from : ALARMS_TANK, FB_NOZZLE_POS_CLEAN, MAN_AX_NOZZLES, MAN_INIT, MAN_TANK, MAN_TANK_CLEAN,
	              MAN_TANK_VALVES, MAN_WORK_MFILL, MB_REFRESH_Tank, MB_StateRefreshTank, MOTIONS_DOSING, VALVE_OFF,
	              WORK_ALL, WORK_CLR, WORK_ERR, WORK_TANK_AUTO, WORK_TANK_DRIVES, WORK_TST_DOSING, worker_MES_Sim,
	              worker_autoCleaning, worker_autoVenting, worker_blowing, worker_cip_ds, worker_drives,
	              worker_filler, worker_flowmeter, worker_mcMode, worker_mc_filler, worker_nozzle_for_clean,
	              worker_nozzles_cleaning, worker_nozzles_venting, worker_pump, worker_tank_cleaning,
	              worker_tank_emptying, worker_tank_oilFlush, worker_tank_valves, worker_tank_valves_AL_OP_RST,
	              worker_tank_valves_sprayballs
	Inputs      : sens, active, inEndSensor, outEndSensor, param
	Outputs     : state
*)
VAR_INPUT
	sens			: SENSOR;
	active			: BOOL;
	inEndSensor		: BOOL;
	outEndSensor	: BOOL;
	param			: ACTUATOR_PARAM;
END_VAR
VAR_IN_OUT
	
END_VAR
VAR_OUTPUT
	state			: ACTUATOR_STATE;
END_VAR
VAR
	xActive			: BOOL;
	xStart			: BOOL;
	xStop			: BOOL;
	
	xCheckingIn		: BOOL;
	xCheckingOut	: BOOL;

	timOn			: TIME;
	timOff			: TIME;
	
	TON_Start		: TON;
	TON_Stop		: TON;
	
	distep_ACTUATOR	: DINT:= 0;
	
	timeIn			: TIME;
	timeOut			: TIME;
	timCheckIn		: TIME;
	timCheckOut		: TIME;
	
	
	TON_In			: TON;
	TON_Out			: TON;
	
	xRisingTrig		: BOOL;
	R_TRIG_InSens	: R_TRIG;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
IF (active OR xActive) THEN
	R_TRIG_InSens(CLK:= sens.in , Q=> );
	IF 	R_TRIG_InSens.Q THEN
		xRisingTrig:= TRUE;	
	END_IF
	IF (NOT sens.in) THEN
		xRisingTrig:= FALSE;
	END_IF
END_IF

(* ###################################################################################################################### *)
IF (param.speed > 0) THEN
	timOn:= REAL_TO_TIME (param.timStart * 1000 / param.speed);
ELSE
	timOn:= REAL_TO_TIME (param.timStart * 1000);
END_IF

timOff:= REAL_TO_TIME (param.timStop * 1000);

timeIn:= REAL_TO_TIME (param.maxTimeIn * 1000);
timeOut:= REAL_TO_TIME (param.maxTimeOut * 1000);

(* ###################################################################################################################### *)
TON_In(IN:= param.ctrl AND xCheckingIn AND (NOT state.out) AND (NOT inEndSensor), PT:= timCheckIn, Q=> , ET=> );
IF TON_In.Q THEN
	TON_In(IN:= FALSE);
	xCheckingIn:= FALSE;
	state.inErr:= TRUE;	
END_IF
IF (NOT state.out) AND inEndSensor THEN
	TON_In(IN:= FALSE);
	state.inOK:= TRUE;
	state.inErr:= FALSE;
	state.outErr:= FALSE;
ELSE
	state.inOK:= FALSE;
END_IF

TON_Out(IN:= param.ctrl AND xCheckingOut AND state.out AND (NOT outEndSensor), PT:= timCheckOut, Q=> , ET=> );
IF TON_Out.Q THEN
	TON_Out(IN:= FALSE);
	xCheckingOut:= FALSE;	
	state.outErr:= TRUE;
END_IF

IF state.out AND outEndSensor THEN
	TON_Out(IN:= FALSE);
	state.outOK:= TRUE;
	state.outErr:= FALSE;
	state.inErr:= FALSE;
ELSE
	state.outOK:= FALSE;
END_IF


(* ###################################################################################################################### *)
CASE distep_ACTUATOR OF

(* ################################################# *)
0:
IF (active OR xActive) AND xStart THEN
	distep_ACTUATOR:= 10;	
ELSIF (active OR xActive) AND xStop THEN
	distep_ACTUATOR:= 200;
END_IF

(* ################################################# *)
10:
IF state.out THEN 
	xStart:= FALSE;
	distep_ACTUATOR:= 0;	
ELSE
	xRisingTrig:= FALSE;
	distep_ACTUATOR:= 20;
END_IF

(* ################################################# *)
20:
IF (NOT sens.in) AND (active OR xActive) AND (NOT param.risingMode) THEN
	distep_ACTUATOR:= 30;
ELSIF xRisingTrig AND (active OR xActive) AND param.risingMode THEN
	distep_ACTUATOR:= 30;	
ELSIF (NOT active) AND (NOT xActive) THEN
	distep_ACTUATOR:= 500;	
END_IF

(* ################################################# *)
30:
TON_Start(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_Start.Q) THEN
	IF (param.timStart = 0) THEN
		distep_ACTUATOR:= 50;
	ELSE
		distep_ACTUATOR:= 40;
	END_IF
END_IF

(* ################################################# *)
40:
TON_Start(IN:= TRUE, PT:= timOn, Q=> , ET=> );
IF TON_Start.Q THEN
	distep_ACTUATOR:= 50;
ELSIF (NOT active) AND (NOT xActive) THEN
	distep_ACTUATOR:= 500;	
END_IF

(* ################################################# *)
50:
state.out:= TRUE;
xStart:= FALSE;
distep_ACTUATOR:= 0;


(* ################################################# *)
200:
IF state.out THEN
	distep_ACTUATOR:= 210;	
ELSE
	xStop:= FALSE;
	distep_ACTUATOR:= 0;
END_IF

(* ################################################# *)
210:
TON_Stop(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_Stop.Q) THEN
	distep_ACTUATOR:= 220;	
END_IF

(* ################################################# *)
220:
TON_Stop(IN:= TRUE, PT:= timOff, Q=> , ET=> );
IF TON_Stop.Q THEN
	distep_ACTUATOR:= 230;
ELSIF (NOT active) THEN
	distep_ACTUATOR:= 500;	
END_IF

(* ################################################# *)
230:
state.out:= FALSE;
xStop:= FALSE;
distep_ACTUATOR:= 0;
 
(* ################################################# *)
500:
xStart:= FALSE;
xStop:= FALSE;
distep_ACTUATOR:= 0;


END_CASE

(* ###################################################################################################################### *)

