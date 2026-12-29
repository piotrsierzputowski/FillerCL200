__METADATA__
{
  "v3Meta": {
    "objectGuid": "4b7e4bae-554f-484d-958b-696d98eff317",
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
FUNCTION_BLOCK FB_NOZZLE_SEQUENCE
VAR_INPUT
	enable				: BOOL;
	blowing				: BOOL;
	rActPressure		: REAL;
	rSetPointPresssure	: REAL;
	rMinHiztPressure	: REAL;
	rMaxHiztPressure	: REAL;
	param				: NOZZLE_SEQUENCE_PARAM;
END_VAR
VAR_IN_OUT
	nozzles				: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	vF_V4_TankDrainValve	: FB_ACTUATOR;
END_VAR
VAR_OUTPUT
	state				: NOZZLE_SEQUENCE_STATE;
END_VAR
VAR
	xStartSequence			: BOOL;
	distep_nozzles_sequence	: DINT:= 0;
	iNozzleNumber			: INT;
	
	timTimeOnNozzle			: TIME;
	timTimeOverlap			: TIME;
	
	TON_WaitOpenNozzle		: TON;
	TON_WaitCloseNozzle		: TON;
	
	pressureOK				: BOOL;
	iNumberOfCycles			: INT;
	inx: INT;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
timTimeOnNozzle		:= REAL_TO_TIME (param.rTimeOnNozzle * 1000);
timTimeOverlap		:= REAL_TO_TIME (param.rTimeOverlap * 1000);

(* ###################################################################################################################### *)
IF (rActPressure <= (rSetPointPresssure + (rMinHiztPressure*1.2))) AND (rActPressure >= (rSetPointPresssure - (rMinHiztPressure * 1.2))) THEN
	pressureOK:= TRUE;	
ELSE
	pressureOK:= FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
CASE distep_nozzles_sequence OF
	
// ############################################
0: // Idle: on start with enable set running, nozzle 1, load cycles, go 10
IF xStartSequence AND enable THEN
	state.done:= FALSE;
	state.almostDone:= FALSE;
	state.runing:= TRUE;
	iNozzleNumber:= 1;
	iNumberOfCycles:= param.iCycleNumber;
	distep_nozzles_sequence:= 10;
ELSIF xStartSequence THEN
	state.done:= FALSE;
	state.almostDone:= FALSE;
	state.runing:= FALSE;
END_IF

// ############################################
10: // Open current nozzle, go to 20
nozzles[iNozzleNumber].open:= TRUE;
distep_nozzles_sequence:= 20;

// ############################################
20: // Reset nozzle open/overlap timers, go to 30
TON_WaitOpenNozzle(IN:= FALSE, PT:= , Q=> , ET=> );
TON_WaitCloseNozzle(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitOpenNozzle.Q) AND (NOT TON_WaitCloseNozzle.Q) THEN
	distep_nozzles_sequence:= 30;		
END_IF

// ############################################
30: // Keep nozzle open for on-time (drain valve off after overlap), 40
TON_WaitCloseNozzle(IN:= TRUE, PT:= timTimeOverlap, Q=> , ET=> );
IF TON_WaitCloseNozzle.Q THEN
	vF_V4_TankDrainValve.fastStop ();	
END_IF

TON_WaitOpenNozzle (in:=TRUE,pt:= timTimeOnNozzle);
IF TON_WaitOpenNozzle.Q THEN
	TON_WaitCloseNozzle(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_nozzles_sequence:= 40;
ELSIF (NOT xStartSequence) THEN
	distep_nozzles_sequence:= 1000;
END_IF

// ############################################
40: // Open next nozzle (overlap), reset overlap timer, go to 50
IF (iNozzleNumber < param.iNumberOfNozzles) THEN
	nozzles[iNozzleNumber + 1].open:= TRUE;
END_IF
IF (NOT TON_WaitCloseNozzle.Q) THEN
	distep_nozzles_sequence:= 50;
END_IF

// ############################################
50: // After overlap time close current nozzle, go to 60 (stop -> 1000)
TON_WaitCloseNozzle(IN:= TRUE, PT:= timTimeOverlap, Q=> , ET=> );
IF TON_WaitCloseNozzle.Q THEN
	nozzles[iNozzleNumber].close:= TRUE;
	distep_nozzles_sequence:= 60;
ELSIF (NOT xStartSequence) THEN
	distep_nozzles_sequence:= 1000;
END_IF

// ############################################
60: // Last nozzle: set almostDone, go to 200; else next nozzle, go to 70
IF (iNozzleNumber >= param.iNumberOfNozzles) THEN
	state.almostDone:= TRUE;
	distep_nozzles_sequence:= 200;
ELSE
	iNozzleNumber:= iNozzleNumber + 1;
	distep_nozzles_sequence:= 70;
END_IF

// ############################################
70: // Not blowing -> next nozzle (10); blowing -> pressure check 80
IF (NOT blowing) THEN
	distep_nozzles_sequence:= 10;	
ELSE
	distep_nozzles_sequence:= 80;	
END_IF

// ############################################
80: // If pressure OK continue with next nozzle (10), else go to 100
IF pressureOK THEN
	distep_nozzles_sequence:= 10;
ELSE
	distep_nozzles_sequence:= 100;	
END_IF
	
// ############################################
100: // Pressure low: close all nozzles, go to 110
FOR inx:= 1 TO 8 DO
	nozzles[inx].close:= TRUE;
END_FOR
distep_nozzles_sequence:= 110;

// ############################################
110: // Wait for pressure OK, then resume at 10 (stop -> 1000)
IF pressureOK THEN
	distep_nozzles_sequence:= 10;
ELSIF (NOT xStartSequence) THEN
	distep_nozzles_sequence:= 1000;
END_IF

// ############################################
200: // Overpressure blow enabled -> 210, otherwise go to 300
IF (NOT param.overpressureBlow) THEN
	distep_nozzles_sequence:= 300;	
ELSE
	distep_nozzles_sequence:= 210;
END_IF

// ############################################
210: // Reset nozzle open/overlap timers, go to 220
TON_WaitOpenNozzle(IN:= FALSE, PT:= , Q=> , ET=> );
TON_WaitCloseNozzle(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitOpenNozzle.Q) AND (NOT TON_WaitCloseNozzle.Q) THEN
	distep_nozzles_sequence:= 220;		
END_IF

// ############################################
220: // Keep last nozzle open for on-time, close after overlap, go to 230
TON_WaitCloseNozzle(IN:= TRUE, PT:= timTimeOverlap, Q=> , ET=> );
IF TON_WaitCloseNozzle.Q THEN
	nozzles[iNozzleNumber].close:= TRUE;	
END_IF

TON_WaitOpenNozzle (in:=TRUE,pt:= timTimeOnNozzle);
IF TON_WaitOpenNozzle.Q THEN
	TON_WaitCloseNozzle(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_nozzles_sequence:= 230;
ELSIF (NOT xStartSequence) THEN
	distep_nozzles_sequence:= 1000;
END_IF

// ############################################
230: // Pass-through, go to 300
distep_nozzles_sequence:= 300;

// ############################################
// ############################################
300: // Decrement remaining cycle counter, go to 310
IF (iNumberOfCycles > 0) THEN
	iNumberOfCycles:= iNumberOfCycles - 1;	
END_IF
distep_nozzles_sequence:= 310;

// ############################################
310: // More cycles: restart from nozzle 1 (10), else go to 320
IF (iNumberOfCycles > 0) THEN
	state.done:= FALSE;
	state.almostDone:= FALSE;
	state.runing:= TRUE;
	iNozzleNumber:= 1;
	distep_nozzles_sequence:= 10;
ELSE
	distep_nozzles_sequence:= 320;
END_IF

// ############################################
320: // Reset overlap timer, go to 330
TON_WaitCloseNozzle(IN:=FALSE);
IF  (NOT TON_WaitCloseNozzle.Q) THEN
	distep_nozzles_sequence:= 330;
END_IF
// ############################################
330: // Pass-through, go to 500
distep_nozzles_sequence:= 500;

// ############################################
500: // Done: close drain valve and all nozzles, set done, return to 0
vF_V4_TankDrainValve.fastStop ();
FOR inx:= 1 TO 8 DO
	nozzles[inx].close:= TRUE;
END_FOR
state.done:= TRUE;
state.runing:= FALSE;
xStartSequence:= FALSE;
distep_nozzles_sequence:= 0;

// ############################################
1000: // Abort: close drain valve and all nozzles, clear running, return to 0
vF_V4_TankDrainValve.fastStop ();
FOR inx:= 1 TO 8 DO
	nozzles[inx].close:= TRUE;
END_FOR
xStartSequence:= FALSE;
state.done:= FALSE;
state.runing:= FALSE;
distep_nozzles_sequence:=0;


END_CASE
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
