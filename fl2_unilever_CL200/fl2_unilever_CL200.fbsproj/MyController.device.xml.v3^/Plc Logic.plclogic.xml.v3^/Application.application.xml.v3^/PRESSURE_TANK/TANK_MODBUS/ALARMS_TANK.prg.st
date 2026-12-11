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
VAR
	xOn_Err0: BOOL;
	xOn_Err1: BOOL;
	xOn_Err2: BOOL;
	xOn_Err3: BOOL;
	xOn_Err4: BOOL;
	
	TON_LevelSensorSignalMiss		:TON;	
	TON_PressureSensorSignalMiss	:TON;
	   
    // Zmienne monitoringu
                     
    LastLevel : REAL;                    // Poprzedni poziom
    ConditionsActive : BOOL;             // Warunki aktywne
    Monitoring : BOOL;                   // Aktywne monitorowanie
    LevelChanged : BOOL;                 // Czy poziom się zmienił
    
    // Timer
    TimeoutTimer : TON;                  // Timer 20s
    // Output
    LevelSensorError : BOOL;             // Alarm błędu czujnika
	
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
	xTank_MBErr_AWARIA:= TRUE;
END_IF 
IF (NOT xOn_Err0) AND (NOT xOn_Err1) AND (NOT xOn_Err2) AND (NOT xOn_Err3) AND (NOT xOn_Err4) THEN
	g_W_Tank_MBErr0:= g_W_Tank_MBErr0 AND 16#0000;
	xTank_MBErr_AWARIA:= FALSE;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
xLevelSensorPowerON_1	:= ibModule_9_IBStatusIW1>0 ;
TON_LevelSensorSignalMiss(IN:=(xLevelSensorPowerON_1),PT:= T#10S, Q=> , ET=> );
IF TON_LevelSensorSignalMiss.Q OR LevelSensorError THEN
	xTank_MBErr_TankLevelSensorOFF:= TRUE;
	 LevelSensorError := FALSE;
END_IF
(* ######################################################################################################### *)
(*IF machine.tankPressure.state.MaxPressureExceeded THEN
	xTank_MBErr_PressureNoStering:=TRUE;
END_IF
(* ######################################################################################################### *)
xPressureSensorPowerON_1 := ibModule_9_IBStatusIW0>0 ;
TON_PressureSensorSignalMiss(IN:=(xPressureSensorPowerON_1),PT:= T#10S, Q=> , ET=> );
IF TON_PressureSensorSignalMiss.Q THEN
	xNoSignalFromPressureSensor:=TRUE;
ELSE
	xNoSignalFromPressureSensor:=FALSE;
END_IF*)
(* ######################################################################################################### *)
(*sprawdzanie czy poziom w zbiorniku się zmienia*)
// Warunki aktywne: dozowanie AND zawór OK AND pompa
ConditionsActive := machine.tankVolume.state.outProductFeeding 
                 AND machine.vA_MainInletValve.state.outOK;

// Start monitoringu na narastającym zboczu warunków
IF (ConditionsActive OR TimeoutTimer.Q) AND NOT Monitoring THEN
    Monitoring := TRUE;   
    LastLevel := iIn_VolumeMeasureBuffertank;
    LevelChanged := FALSE;
    TimeoutTimer(IN := FALSE);
END_IF;

// Ciągłe monitorowanie
IF Monitoring AND NOT TimeoutTimer.Q THEN
    // Sprawdź zmianę >0.5%
    IF ABS(iIn_VolumeMeasureBuffertank - LastLevel) > 100 THEN
        LevelChanged := TRUE;
        LastLevel := iIn_VolumeMeasureBuffertank;  // Aktualizuj referencję
    END_IF;
    
    // Uruchom timer gdy warunki aktywne
    TimeoutTimer(IN := ConditionsActive, PT := T#20S);
    
    // Alarm po 30s bez zmiany
    IF TimeoutTimer.Q AND NOT LevelChanged THEN
        LevelSensorError := TRUE;
    END_IF;
    
    // Reset gdy warunki nieaktywne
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
