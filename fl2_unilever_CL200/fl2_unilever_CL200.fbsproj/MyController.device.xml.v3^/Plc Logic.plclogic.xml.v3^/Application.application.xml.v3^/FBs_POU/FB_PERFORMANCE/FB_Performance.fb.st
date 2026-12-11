__METADATA__
{
  "v3Meta": {
    "objectGuid": "da71245c-5d5c-4bda-9770-aa4e661f5d6b",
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
FUNCTION_BLOCK FB_Performance
VAR_INPUT
	factor 				: INT;
	timePerf3min		: REAL;
	timePerf5min		: REAL;
	timePerf15min		: REAL;
	timePerf1h			: REAL;
END_VAR
VAR_OUTPUT
	state : PERFORMANCE_STATE;	
END_VAR
VAR
	(*
	counter : INT;
	tim 	: TON;
	*)	
	total_counter : INT;
	iCntInCycleTrig	: INT;

	xTrig : BOOL;
	xStartOneCycle: BOOL;
	xStartTenCycle: BOOL;
	
	TON_TimeForOneCycle: TON;
	TON_TimeForTenCycle: TON;
	xOneCycleTimeEN: BOOL;
	xTenCycleTimeEN: BOOL;
	
	distep_OneCyclePerformance: DINT:= 0;

	timOneCycle: TIME;
	rOneCycle: REAL;
	rPerfOneCycle: REAL;
	iCntCycle: INT;
	rTenCycle: REAL;
	rPerfAverageOneCycle: REAL;
	
	distep_TenCyclePerformance: DINT:= 0;
	iCntTenCycle: INT;
	timTenCycle: TIME;
	rTenCycleTen: REAL;
	rPerfTenCycle: REAL;	
	
	timIntervalCount		: TIME;

	distep_CheckPerf3min	: DINT:= 0;
	iCountPerf3min			: INT;
	TON_CheckPerf3min		: TON;
	timPerf3min				: TIME;
	outPerf3min				: REAL;
	iCountArr3min			: ARRAY[1..6] OF INT;
	iCountArrInx3min		: INT;
	TON_CheckArrPerf3min	: TON;
	inx3min					: INT;
	iCounterAll3min			: DINT;
	
	
	
	distep_CheckPerf5min	: DINT:= 0;
	iCountPerf5min			: INT;
	TON_CheckPerf5min		: TON;
	timPerf5min				: TIME;
	outPerf5min				: REAL;
	iCountArr5min			: ARRAY[1..10] OF INT;
	iCountArrInx5min		: INT;
	TON_CheckArrPerf5min	: TON;
	inx5min					: INT;
	iCounterAll5min			: DINT;
	

	distep_CheckPerf15min	: DINT:= 0;
	iCountPerf15min			: INT;
	TON_CheckPerf15min		: TON;
	timPerf15min			: TIME;
	outPerf15min			: REAL;
	iCountArr15min			: ARRAY[1..30] OF INT;
	iCountArrInx15min		: INT;
	TON_CheckArrPerf15min	: TON;
	inx15min				: INT;
	iCounterAll15min		: DINT;
	
	
	distep_CheckPerf1h		: DINT:= 0;
	iCountPerf1h			: INT;
	TON_CheckPerf1h			: TON;
	timPerf1h				: TIME;
	outPerf1h				: REAL;
	iCountArr1h				: ARRAY[1..120] OF INT;
	iCountArrInx1h			: INT;
	TON_CheckArrPerf1h		: TON;
	inx1h					: INT;
	iCounterAll1h			: DINT;

	xClear					: BOOL;
	distep_Clear			: DINT:= 0;
	
END_VAR
__IMPLEMENTATION__
//###########################################################################################################################
work_performance_3m ();
work_performance_5m ();
work_performance_15m ();
work_performance_60m ();

work_clear ();

timIntervalCount:= T#30S;
//###########################################################################################################################
state.oneCycle:= rPerfOneCycle;
state.avr_OneCycle:= rPerfAverageOneCycle;
state.tenCycles:= rPerfTenCycle;

//###########################################################################################################################
IF xTrig THEN
	xTrig:= FALSE;
	xStartOneCycle:= TRUE;
	xStartTenCycle:= TRUE;
END_IF

TON_TimeForOneCycle(IN:= xOneCycleTimeEN, PT:= T#100S, Q=> , ET=> );
TON_TimeForTenCycle(IN:= xTenCycleTimeEN, PT:= T#1000S, Q=> , ET=> );

//###########################################################################################################################
CASE distep_OneCyclePerformance OF
	
//#############################################
0:
xOneCycleTimeEN:= FALSE;
TON_TimeForOneCycle(IN:= FALSE, PT:= , Q=> , ET=> );
IF xStartOneCycle THEN
	xStartOneCycle:= FALSE;
	distep_OneCyclePerformance:= 10;	
END_IF

//#############################################
10:
xOneCycleTimeEN:= TRUE;
distep_OneCyclePerformance:= 20;

//#############################################
20:
IF xStartOneCycle THEN
	distep_OneCyclePerformance:= 30;	
END_IF

//#############################################
30:
xStartOneCycle:= FALSE;
timOneCycle:= TON_TimeForOneCycle.ET;
xOneCycleTimeEN:= FALSE;
rOneCycle:= TIME_TO_REAL (timOneCycle) /1000;
IF (rOneCycle > 0) THEN
	rPerfOneCycle:= (60/	rOneCycle)  * iCntInCycleTrig;;
(*ELSE
	rPerfOneCycle:= 0;*)
END_IF
iCntCycle:= iCntCycle + 1;
distep_OneCyclePerformance:= 40;

//#############################################
40:
xOneCycleTimeEN:= TRUE;
rTenCycle:= rTenCycle + rOneCycle;
IF (iCntCycle >= 10) THEN
	distep_OneCyclePerformance:= 50;
ELSE
	distep_OneCyclePerformance:= 10;	
END_IF

//#############################################
50:
iCntCycle:= 0;
rPerfAverageOneCycle:= (60 / (rTenCycle / 10)) * iCntInCycleTrig;
rTenCycle:= 0;
distep_OneCyclePerformance:= 10;

END_CASE

//###########################################################################################################################
//###########################################################################################################################

//###########################################################################################################################
(* 10  cycle *)
//###########################################################################################################################
IF xStartTenCycle THEN
	iCntTenCycle:= iCntTenCycle + 1;
	xStartTenCycle:= FALSE;
END_IF

//###########################################################################################################################
CASE distep_TenCyclePerformance OF

//#############################################
0:
iCntTenCycle:= 0;
xTenCycleTimeEN:= FALSE;
TON_TimeForTenCycle(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_TimeForTenCycle.Q) THEN
	distep_TenCyclePerformance:= 10;		
END_IF

//#############################################
10:
xTenCycleTimeEN:= TRUE;
distep_TenCyclePerformance:= 20;

//#############################################
20:
IF (iCntTenCycle >= 10) THEN
	distep_TenCyclePerformance:= 30;	
END_IF

//#############################################
30:
timTenCycle:= TON_TimeForTenCycle.ET;
xTenCycleTimeEN:= FALSE;
TON_TimeForTenCycle(IN:= FALSE, PT:= , Q=> , ET=> );
rTenCycleTen:= TIME_TO_REAL(timTenCycle) / 1000;
IF (rTenCycleTen >  0) THEN
	rPerfTenCycle:= (600 / rTenCycleTen) * iCntInCycleTrig;
ELSE
	rPerfTenCycle:= 0;
END_IF
distep_TenCyclePerformance:= 40;

//#############################################
40:
distep_TenCyclePerformance:= 0;
	
END_CASE

//###########################################################################################################################
//###########################################################################################################################






//###########################################################################################################################

(*
tim (IN:= TRUE, PT:= T#20S, Q=> , ET=> );
IF tim.Q THEN
	tim (IN:= FALSE, PT:= T#0S, Q=> , ET=> );
	IF counter <> 0 THEN		
		state.avr_OneCycle := counter * 3;
		state.oneCycle := counter * 3;
		state.tenCycles := counter * 3;			
	END_IF
	counter := 0;
END_IF
*)
