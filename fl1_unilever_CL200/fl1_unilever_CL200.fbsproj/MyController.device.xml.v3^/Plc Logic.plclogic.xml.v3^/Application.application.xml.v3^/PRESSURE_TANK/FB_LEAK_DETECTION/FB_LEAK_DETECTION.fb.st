__METADATA__
{
  "v3Meta": {
    "objectGuid": "6bd2ae8d-cced-4bed-82f5-b306a0e0c8ef",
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
FUNCTION_BLOCK FB_LEAK_DETECTION
VAR_INPUT
	volumeMeasureBuffertank		: REAL;
	pressureMeasureBuffertank	: REAL;
	xAlarm						: BOOL;
	param						: LEAK_DETECTION_PARAM;
END_VAR
VAR_IN_OUT
	tankPressure				: TANK_PRESSURE;
	tankVolume					: TANK_VOLUME;
	nozzles						: ARRAY [1..MAX_NR_NOZZLES] OF ETH_NOZZLE;
	vN_V25_ManifoldValve			: FB_ACTUATOR;
END_VAR
VAR_OUTPUT
	state						: LEAK_DETECTION_STATE;	
END_VAR
VAR
	xStartTest					: BOOL;
	i							: INT;
	nozzleClosed				: BOOL;	
	
	distepLeakDetectionCheck	: DINT:= 0;


	TON_CheckTime				: TON;
	timeCheckLeakDetection		: TIME;
	
	rStartPressure				: REAL;
	rEndPressure				: REAL;
	xPressureTankStarted		: BOOL;
	TON_DelayCheck				: TON;
	
	TON_CheckDiff				: TON;
	xDiffBig					: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
nozzleClosed:= TRUE;
FOR i:= 1 TO MAX_NR_NOZZLES DO
	IF nozzles[i].opened THEN
		nozzleClosed:= FALSE;	
	END_IF	
END_FOR

(* ######################################################################################################### *)
timeCheckLeakDetection:= REAL_TO_TIME (param.detectionTime * 1000);

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
(* ################################################# *)
CASE distepLeakDetectionCheck OF
	
(* ################################################# *)
0: // idle: on test start clear error/done flags, set running, go 10
IF xStartTest THEN
	state.error:= FALSE;
	state.done:= FALSE;
	state.error_leak:= FALSE;
	state.running:= TRUE;
	distepLeakDetectionCheck:= 10;	
END_IF

(* ################################################# *)
10: // all nozzles closed go 20, else abort with error (2000)
IF nozzleClosed THEN
	distepLeakDetectionCheck:= 20;
ELSE
	distepLeakDetectionCheck:= 2000;		
END_IF

(* ################################################# *)
20: // open manifold valve N, pause tank volume control, remember press. state
vN_V25_ManifoldValve.fastStart ();
tankVolume.drive.runPause ();
xPressureTankStarted:= tankPressure.state.xStart;
distepLeakDetectionCheck:= 40;

(* ################################################# *)
40: // buffer tank pressure >50 and OK go 100, else go 50 to build pressure
IF (pressureMeasureBuffertank > 50) AND tankPressure.state.xPressureValueOk THEN
	distepLeakDetectionCheck:= 100;	
ELSE
	distepLeakDetectionCheck:= 50;
END_IF

(* ################################################# *)
50: // start tank pressure control, go 60
tankPressure.drive.start ();
distepLeakDetectionCheck:= 60;

(* ################################################# *)
60: // wait for pressure value OK then go 100; test cancelled go 2000
IF (*(pressureMeasureBuffertank > 0.1) AND*) tankPressure.state.xPressureValueOk THEN
	distepLeakDetectionCheck:= 100;	
ELSIF (NOT  xStartTest) THEN
	distepLeakDetectionCheck:= 2000;		
END_IF

(* ################################################# *)
100: // stop pressure control, reset settle delay timer, go 110
tankPressure.drive.stop ();
TON_DelayCheck(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DelayCheck.Q) THEN
	distepLeakDetectionCheck:= 110;	
END_IF

(* ################################################# *)
110: // wait 1 s for pressure to settle, go 120
TON_DelayCheck(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_DelayCheck.Q THEN
	distepLeakDetectionCheck:= 120;	
END_IF

(* ################################################# *)
120: // store start pressure of buffer tank, go 130
rStartPressure:= pressureMeasureBuffertank;
distepLeakDetectionCheck:= 130;

(* ################################################# *)
130: // reset detection time timer, go 140
TON_CheckTime(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_CheckTime.Q) THEN
	distepLeakDetectionCheck:= 140;	
END_IF

(* ################################################# *)
140: // monitor pressure drop for detection time; drop>min (300ms) go 1500
IF ((rStartPressure - pressureMeasureBuffertank) > param.minPressureDiff) THEN
	xDiffBig:= TRUE;
ELSE
	xDiffBig:= FALSE;
END_IF

TON_CheckDiff(IN:= xDiffBig, PT:= T#300MS, Q=> , ET=> );


TON_CheckTime(IN:= TRUE, PT:= timeCheckLeakDetection, Q=> , ET=> );
IF TON_CheckTime.Q THEN
	distepLeakDetectionCheck:= 150;	
ELSIF ((rStartPressure - pressureMeasureBuffertank) > param.minPressureDiff) AND TON_CheckDiff.Q THEN
	distepLeakDetectionCheck:= 1500;	
ELSIF (NOT  xStartTest) THEN
	distepLeakDetectionCheck:= 2000;		
END_IF

(* ################################################# *)
150: // detection time elapsed without leak, go 1000
distepLeakDetectionCheck:= 1000;	


(* ################################################# *)
1000: // test OK: set done, resume volume control, restart pressure if was on
state.running:= FALSE;
state.done:= TRUE;
state.error:= FALSE;
xStartTest:= FALSE;
tankVolume.drive.stopPause ();
IF xPressureTankStarted THEN
	tankPressure.drive.start ();	
END_IF
distepLeakDetectionCheck:= 0;


(* ################################################# *)
1500: // leak found: set leak error, close valve N, stop volume/pressure
state.running:= FALSE;
state.error:= FALSE;
xStartTest:= FALSE;
state.error_leak:= TRUE;
vN_V25_ManifoldValve.fastStop ();
tankVolume.drive.stopPause ();
tankVolume.drive.stop ();
tankPressure.drive.stop ();
distepLeakDetectionCheck:= 0;



(* ################################################# *)
2000: // test aborted: set error, resume volume control, restart pressure
state.running:= FALSE;
state.error:= TRUE;
xStartTest:= FALSE;
tankVolume.drive.stopPause ();
IF xPressureTankStarted THEN
	tankPressure.drive.start ();	
END_IF
distepLeakDetectionCheck:= 0;



END_CASE











(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)

(* ################################################################################################################################ *)

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
