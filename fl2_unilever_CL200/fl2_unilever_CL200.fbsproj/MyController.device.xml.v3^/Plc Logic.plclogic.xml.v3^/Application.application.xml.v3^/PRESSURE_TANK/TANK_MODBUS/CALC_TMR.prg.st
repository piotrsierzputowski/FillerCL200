__METADATA__
{
  "v3Meta": {
    "objectGuid": "9e2a9a4d-a8c8-4762-84bd-65f3297dcf3c",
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
PROGRAM CALC_TMR
(*
	Purpose     : Converts HMI h/min/s parameters into TIME values for buffer tank air-pressure feeding and tank phase step timers.
	Called from : POU_Tank_Slow
*)
VAR
	g_DINT_MaxTimeWork_AirpressureFeedingWaterpump_AL25AP02: DINT;
	g_DINT_MaxTimeWork_AirpressureFeedingBuffertank_AL25AA06: DINT;
	g_DINT_MinTimeWork_AirpressureFeedingBuffertank_AL25AA06: DINT;
	g_REAL_TimeON_AirpressureFeedingBuffertank_AL25AA06: REAL;
	g_REAL_TimeOFF_AirpressureFeedingBuffertank_AL25AA06: REAL;
	g_REAL_TimeForEmpty: REAL;
	
	g_REAL_TankClean_EmptyingTankTime					:REAL;
	g_REAL_TanlClean_DrainValveCleaningTime				:REAL;
	g_REAL_TankClean_TankCleaningThroughSprayballTime	:REAL;
	g_REAL_TankClean_VentingValveCleaningTime			:REAL;
	g_REAL_NozzlesClean_EmptyingTankTime				:REAL;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################### *)
g_DINT_MaxTimeWork_AirpressureFeedingWaterpump_AL25AP02:=  
	(wMB_MaxTimeWork_AirpressureFeedingWaterpump_S * 100) + 
		(wMB_MaxTimeWork_AirpressureFeedingWaterpump_M * 60 * 100) + 
			(wMB_MaxTimeWork_AirpressureFeedingWaterpump_H * 3600 * 100);
timMaxTimeWork_AirpressureFeedingWaterpump:= DINT_TO_TIME (g_DINT_MaxTimeWork_AirpressureFeedingWaterpump_AL25AP02*10);

(* ################################################################################################################### *)
g_DINT_MaxTimeWork_AirpressureFeedingBuffertank_AL25AA06:=  
	(wMB_MaxTimeWork_AirpressureFeedingBuffertank_S * 100) + 
		(wMB_MaxTimeWork_AirpressureFeedingBuffertank_M * 60 * 100) + 
			(wMB_MaxTimeWork_AirpressureFeedingBuffertank_H * 3600 * 100);
timMaxTimeWork_AirpressureFeedingBuffertank:= DINT_TO_TIME (g_DINT_MaxTimeWork_AirpressureFeedingBuffertank_AL25AA06*10);

(* ################################################################################################################### *)
g_DINT_MinTimeWork_AirpressureFeedingBuffertank_AL25AA06:=  
	(wMB_MinTimeWork_AirpressureFeedingBuffertank_S * 100) + 
		(wMB_MinTimeWork_AirpressureFeedingBuffertank_M * 60 * 100);
timMinTimeWork_AirpressureFeedingBuffertank:= DINT_TO_TIME (g_DINT_MinTimeWork_AirpressureFeedingBuffertank_AL25AA06*10);

(* ################################################################################################################### *)
g_REAL_TimeON_AirpressureFeedingBuffertank_AL25AA06:= WORD_TO_REAL (wMB_TimeON_AirpressureFeedingBuffertank_S);
timTimeON_AirpressureFeedingBuffertank:= REAL_TO_TIME (g_REAL_TimeON_AirpressureFeedingBuffertank_AL25AA06*10);	

(* ################################################################################################################### *)
g_REAL_TimeOFF_AirpressureFeedingBuffertank_AL25AA06:= WORD_TO_REAL (wMB_TimeOFF_AirpressureFeedingBuffertank_S);
timTimeOFF_AirpressureFeedingBuffertank:= REAL_TO_TIME (g_REAL_TimeOFF_AirpressureFeedingBuffertank_AL25AA06*10);

(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
g_DINT_TimePhase:= (wMB_TimePhase_S * 100) +	(wMB_TimePhase_M * 60 * 100) + (wMB_TimePhase_H * 3600 * 100);
g_TIME_TimePhase:= DINT_TO_TIME (g_DINT_TimePhase*10);

(* ################################################################################################################### *)
g_DINT_TimePhaseStep1:= (wMB_TimePhase_Step1_S * 100) +	(wMB_TimePhase_Step1_M * 60 * 100) + (wMB_TimePhase_Step1_H * 3600 * 100);
g_TIME_TimePhaseStep1:= DINT_TO_TIME (g_DINT_TimePhaseStep1*10);

g_DINT_TimePhaseStep2:= (wMB_TimePhase_Step2_S * 100) +	(wMB_TimePhase_Step2_M * 60 * 100) + (wMB_TimePhase_Step2_H * 3600 * 100);
g_TIME_TimePhaseStep2:= DINT_TO_TIME (g_DINT_TimePhaseStep2*10);

g_DINT_TimePhaseStep3:= (wMB_TimePhase_Step3_S * 100) +	(wMB_TimePhase_Step3_M * 60 * 100) + (wMB_TimePhase_Step3_H * 3600 * 100);
g_TIME_TimePhaseStep3:= DINT_TO_TIME (g_DINT_TimePhaseStep3*10);

g_DINT_TimePhaseStep4:= (wMB_TimePhase_Step4_S * 100) +	(wMB_TimePhase_Step4_M * 60 * 100) + (wMB_TimePhase_Step4_H * 3600 * 100);
g_TIME_TimePhaseStep4:= DINT_TO_TIME (g_DINT_TimePhaseStep4*10);

(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)

(* ################################################################################################################### *)

(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
(* ################################################################################################################### *)
