__METADATA__
{
  "v3Meta": {
    "objectGuid": "38123781-b2aa-4323-97ba-a75a6b3b367e",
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
PROGRAM ALARMS_TANK
(*
	Purpose     : Aggregates buffer tank Modbus error words, detects level sensor power loss or stuck level reading, then runs tank alarm set/clear.
	Called from : POU_Tank_Slow
*)
VAR
	xOn_Err0: BOOL;
	xOn_Err1: BOOL;
	xOn_Err2: BOOL;
	xOn_Err3: BOOL;
	xOn_Err4: BOOL;
	
	TON_LevelSensorSignalMiss		:TON;	
	TON_PressureSensorSignalMiss	:TON;
	   
    // Monitoring variables
                     
    LastLevel : REAL;                    // Previous level
    ConditionsActive : BOOL;             // Conditions active
    Monitoring : BOOL;                   // Active monitoring
    LevelChanged : BOOL;                 // Has the level changed
    
    // Timer
    TimeoutTimer : TON;                  // Timer 20s
    // Output
    LevelSensorError : BOOL;             // Sensor error alarm
	
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF ((g_W_Tank_MBErr0 AND 16#FFFE) <> 0) THEN
	xOn_Err0:= TRUE;
ELSE
	xOn_Err0:= FALSE;
END_IF 
IF (g_W_Tank_MBErr1 <> 0) THEN	xOn_Err1:= TRUE;	ELSE	xOn_Err1:= FALSE;	END_IF
IF (g_W_Tank_MBErr2 <> 0) THEN	xOn_Err2:= TRUE;	ELSE	xOn_Err2:= FALSE;	END_IF
IF (g_W_Tank_MBErr3 <> 0) THEN	xOn_Err3:= TRUE;	ELSE	xOn_Err3:= FALSE;	END_IF
IF (g_W_Tank_MBErr4 <> 0) THEN	xOn_Err4:= TRUE;	ELSE	xOn_Err4:= FALSE;	END_IF

(* ##################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* Error   *)
IF xOn_Err0 OR xOn_Err1 OR xOn_Err2 OR xOn_Err3 OR xOn_Err4 THEN
	g_W_Tank_MBErr0:= g_W_Tank_MBErr0 OR 16#0001;
	xTank_MBErr_FAULT:= TRUE;
END_IF 
IF (NOT xOn_Err0) AND (NOT xOn_Err1) AND (NOT xOn_Err2) AND (NOT xOn_Err3) AND (NOT xOn_Err4) THEN
	g_W_Tank_MBErr0:= g_W_Tank_MBErr0 AND 16#0000;
	xTank_MBErr_FAULT:= FALSE;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
machine.io.in.xLevelSensorPowerON_1	:= ibModule_9_IBStatusIW1>0 ;
TON_LevelSensorSignalMiss(IN:=(machine.io.in.xLevelSensorPowerON_1),PT:= T#10S, Q=> , ET=> );
IF TON_LevelSensorSignalMiss.Q OR LevelSensorError THEN
	xTank_MBErr_TankLevelSensorOFF:= TRUE;
	 LevelSensorError := FALSE;
END_IF
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(*check whether the level in the tank changes*)
// Conditions active: dosing AND valve OK AND pump
ConditionsActive := machine.tankVolume.state.outProductFeeding 
                 AND machine.vA_MainInletValve.state.outOK;

// Start monitoring on rising edge of the conditions
IF (ConditionsActive OR TimeoutTimer.Q) AND NOT Monitoring THEN
    Monitoring := TRUE;   
    LastLevel := machine.io.in.VolumeMeasureBuffertank;
    LevelChanged := FALSE;
    TimeoutTimer(IN := FALSE);
END_IF;

// Continuous monitoring
IF Monitoring AND NOT TimeoutTimer.Q THEN
    // Check for change >0.5%
    IF ABS(machine.io.in.VolumeMeasureBuffertank - LastLevel) > 100 THEN
        LevelChanged := TRUE;
        LastLevel := machine.io.in.VolumeMeasureBuffertank;  // Update reference
    END_IF;
    
    // Start timer when conditions active
    TimeoutTimer(IN := ConditionsActive, PT := T#20S);
    
    // Alarm after 30 s without change
    IF TimeoutTimer.Q AND NOT LevelChanged THEN
        LevelSensorError := TRUE;
    END_IF;
    
    // Reset when conditions inactive
    IF NOT ConditionsActive OR TimeoutTimer.Q THEN
        Monitoring := FALSE;
        LevelChanged := FALSE;
       
    END_IF;
END_IF;

(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ######################################################################################################### *)
(* ######################################################################################################### *)
ALR_SET_TANK();
ALR_CLR_TANK();


(* ######################################################################################################### *)
(* ######################################################################################################### *)
