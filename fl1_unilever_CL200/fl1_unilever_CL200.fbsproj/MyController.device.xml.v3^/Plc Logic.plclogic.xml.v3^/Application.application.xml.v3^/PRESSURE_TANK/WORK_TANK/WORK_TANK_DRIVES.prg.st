__METADATA__
{
  "v3Meta": {
    "objectGuid": "88ebca3e-a5b3-400c-a04f-8e1dee280106",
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
PROGRAM WORK_TANK_DRIVES
(*
	Purpose     : Sets buffer tank volume/level/pressure parameters, pigging level and closes manifold valve on safety loss.
	Called from : POU_Tank_Main
*)
VAR

	distep_SafetyHandle		: DINT := 0;
	
	iCycleDuringCompleting	: INT;
	rTankTotal				: REAL;
	rOneBottleVolume		: REAL;
	rOneCycleVolume			: REAL;
	rCompletingVolume		: REAL;
	rPiggingLevelNeed		: REAL;
	
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
CASE distep_SafetyHandle OF
	
(* ###################################### *)
0:
IF machine.safetyStatus.fillerRDY THEN
	distep_SafetyHandle:= 10;	
END_IF

(* ###################################### *)
10:
IF (NOT machine.safetyStatus.fillerRDY) THEN
	distep_SafetyHandle:= 20;	
END_IF

(* ###################################### *)
20:
machine.vN_ManifoldValve.fastStop ();
IF machine.safetyStatus.fillerRDY THEN
	distep_SafetyHandle:= 0;	
END_IF



END_CASE




(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.tankVolume.param.tankON					:= TRUE;
machine.tankVolume.param.maxTimeWork			:= wMB_RefillmaxTimeWork/100;
machine.tankVolume.param.setPointMIN			:= rSetPointMIN_VolumeMeasureBuffertank;
machine.tankVolume.param.setPointMAX			:= rSetPointMAX_VolumeMeasureBuffertank;
machine.tankVolume.param.setPointHIGHHIGH		:= 99.0;		// %
machine.tankVolume.param.setPointCLEAN			:= rSetPointMAX_CLEAN_VolumeMeasureBuffertank;
machine.tankVolume.param.setPointRefillInLoop	:= 30;
machine.tankVolume.param.setPointRNSING			:= 20.0;
machine.tankVolume.param.setPointVENTING		:= 190.0;


iCycleDuringCompleting:= 4;
rTankTotal:= 700.0;
rOneBottleVolume:= WORD_TO_REAL(wMB_Plc_TotalDoseL + wMB_Plc_TotalDoseH*16#FFFF) / 10000;
rOneCycleVolume:= 32 * rOneBottleVolume;
rCompletingVolume:=  iCycleDuringCompleting * rOneCycleVolume;
rPiggingLevelNeed:= (rCompletingVolume/rTankTotal) * 100.0;

machine.state.pigLevel:= rSetPointMIN_STOP_VolumeMeasureBuffertank + rPiggingLevelNeed + 1;
IF (machine.state.pigLevel > (rSetPointMIN_VolumeMeasureBuffertank-5)) THEN
	machine.state.pigLevel:= rSetPointMIN_VolumeMeasureBuffertank-5;
END_IF


IF (NOT machine.state.pigStart) THEN
	machine.tankVolume.param.setPoingLowLevel		:= rSetPointMIN_STOP_VolumeMeasureBuffertank;
ELSE
	IF xCheckingEndTank THEN
machine.tankVolume.param.setPoingLowLevel		:= rSetPointMIN_STOP_VolumeMeasureBuffertank;
	ELSE
		machine.tankVolume.param.setPoingLowLevel		:= machine.state.pigLevel;
	END_IF
END_IF

machine.tankVolume.param.zeroLevel				:= INT_TO_REAL(iTankZeroLevel);
machine.tankVolume.param.setPressure			:= rSetPointPressureMeasureBuffertank;
machine.tankVolume.param.setPressureHistHigh	:= rVolumeMeasureBuffertank_Hist_Low; 
machine.tankVolume.param.setPressureHistLow		:= rVolumeMeasureBuffertank_Hist_High;
machine.tankVolume.param.extPump				:= xMB_ExtPump_ON;

machine.tankVolume.param.delayPumpOn			:= 1.0;
machine.tankVolume.param.delayValveOff			:= 1.0;

machine.tankVolume.param.valveA_prod_mode		:= machine.lineConfig.valveA_prod_mode;
machine.tankVolume.drive(
	volumeMeasureBuffertank:= rVolumeMeasureBuffertank_L,
	pressureMeasureBuffertank:= rPressureMeasureBuffertank_Bar, 
	xEndCycleMode:= xMB_TankVolumeMin_EndCycleMode, 
	xAlarm:= xMBErr_FAULT OR xTank_MBErr_FAULT,
	param:= machine.tankVolume.param,
	prodFeeding:= machine.vA_MainInletValve,
	sprayball:= machine.vH_sprayBollsValve, 
	sprayball2:= machine.vI_sprayBollsValve, 
	state=> machine.tankVolume.state);
	
IF machine.tankVolume.state.errHighHigh THEN
	xMBErr_TankOverfill:= TRUE;
	machine.tankVolume.drive.clearError ();
END_IF
	

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF (NOT xMBParam_CleaningParamLatch) THEN
	machine.tankEmptying.param.timeDrainingByNozzle	:= WORD_TO_REAL(wMB_TankClean_EmptyingNozzleTime);
	machine.tankEmptying.param.timeDrainingByDrain	:= 30.0;
	machine.tankEmptying.param.timeDrainingBySection	:= SEL(wMB_TankClean_EmptyingSectionTime = 0, WORD_TO_REAL(wMB_TankClean_EmptyingSectionTime), 5.0);
	machine.tankEmptying.param.timeTankEmptying		:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
	machine.tankEmptying.param.tankEmptyLevel		:= INT_TO_REAL(iTankZeroLevel);   
	machine.tankEmptying.param.timeAfterEmptying		:= WORD_TO_REAL(wMB_TankClean_AFterEmptyingTankTime); 
ELSE
	machine.tankEmptying.param.timeDrainingByNozzle	:= machine.param.cleaning_param.tankEmptying_timeDrainingByNozzle;
	machine.tankEmptying.param.timeDrainingByDrain	:= machine.param.cleaning_param.tankEmptying_timeDrainingByDrain;
	machine.tankEmptying.param.timeDrainingBySection	:= SEL(wMB_TankClean_EmptyingSectionTime = 0, WORD_TO_REAL(wMB_TankClean_EmptyingSectionTime), 5.0);
	machine.tankEmptying.param.timeAfterEmptying		:= machine.param.cleaning_param.tankEmptying_timeAfterEmptying;
	machine.tankEmptying.param.timeTankEmptying		:= machine.param.cleaning_param.tankEmptying_timeAfterEmptying;
	machine.tankEmptying.param.tankEmptyLevel		:= machine.param.cleaning_param.tankEmptying_tankEmptyLevel;  
END_IF

machine.tankEmptying.drive(
	volumeMeasureBuffertank:= rVolumeMeasureBuffertank_L,
	rSetPressure:= WORD_TO_REAL (wMB_EmptyingPointPressureMeasureBuffertank)/100,
	xAlarm:= xMBErr_FAULT OR xTank_MBErr_FAULT,
	xEmergencyOk:= machine.state.emergencyDelayed,
	iNrNozzlesInMachine:=machine.config.iNozzleNumbers, 
	draingValveOpen:= CIP_DrainValveOpen,
	param:= machine.tankEmptying.param, 
	vA_MainInletValve:= machine.vA_MainInletValve,
	vD_tankDirectInput:= machine.vD_inletDrainValve,	
	vF_TankDrainValve:= machine.vF_TankDrainValve,
	vE_inletDrainValve:= machine.vD_inletDrainValve,
	vH_sprayBolls:= machine.vH_sprayBollsValve,
	vN_ManifoldValve:=machine.vN_ManifoldValve,
	vJ1_collectorDrainValve:= machine.vJ1_collectorDrainValve,
	vJ2_collectorDrainValve:= machine.vJ2_collectorDrainValve,
	vK_cleaningValve:= machine.vK_cleaningValve,
	vO_ManifoldValve:= machine.vO_ManifoldValve,
	vP_ManifoldValve:= machine.vP_ManifoldValve,
	vR_ManifoldValve:= machine.vR_ManifoldValve,
	vS_ManifoldValve:= machine.vS_ManifoldValve,
	tankPressure:= machine.tankPressure,
	nozzles:= fillerMachine.nozzles, 
	CIP_input:=CIP_Inputs,
	CIP_output:=CIP_Outputs,
	state=> machine.tankEmptying.state);
	
(* ###################################################################################################################### *)
IF NOT CIP_Inputs.CIP_Purge_ready AND
	((machine.fillerAutoVenting.state.step >= E_VentingStep.WAIT_CIP_PURGE_READY AND machine.fillerAutoVenting.state.step <= E_VentingStep.RINSE_START) OR
	 (machine.tankEmptying.state.distep >= E_TankEmptyingStep.WAIT_CIP_PURGE_READY AND machine.tankEmptying.state.distep <= E_TankEmptyingStep.PASS_340)) THEN
	xMB_LineControlPurgeNotReady := TRUE;
ELSE
	xMB_LineControlPurgeNotReady := FALSE;
END_IF
	
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF (NOT xMBParam_CleaningParamLatch) THEN
	machine.connectionCleaning.param.timeAfterEmptying				:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
	machine.connectionCleaning.param.setTankLvlMax					:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;
	machine.connectionCleaning.param.setTankLvlMin					:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;
	machine.connectionCleaning.param.inletDrainCleaningDuration		:= WORD_TO_REAL(wMB_TankClean_InletValveCleaningTime);
	machine.connectionCleaning.param.mainInletValveCleaningDuration :=WORD_TO_REAL(wMB_TankDrainTime);
ELSE
	machine.connectionCleaning.param.timeAfterEmptying				:= machine.param.cleaning_param.connectionCleaning_timeAfterEmptying;
	machine.connectionCleaning.param.setTankLvlMax					:= machine.param.cleaning_param.connectionCleaning_setTankLvlMax;
	machine.connectionCleaning.param.setTankLvlMin					:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/100;
	machine.connectionCleaning.param.inletDrainCleaningDuration		:= machine.param.cleaning_param.connectionCleaning_inletDrainCleaningDuration;
	machine.connectionCleaning.param.mainInletValveCleaningDuration :=WORD_TO_REAL(wMB_TankDrainTime);
END_IF

machine.connectionCleaning.drive.StageEnd:=NOT CIP_BypassCleaning_stage;

machine.connectionCleaning.drive(
	volumeMeasureBuffertank:= rVolumeMeasureBuffertank_L, 
	rSetPressure:= WORD_TO_REAL (wMB_EmptyingPointPressureMeasureBuffertank)/100,
	xAlarm:= xMBErr_FAULT OR xTank_MBErr_FAULT,
	iNrNozzlesInMachine:=machine.config.iNozzleNumbers,
	param:= machine.connectionCleaning.param, 
	vA_MainInletValve:= machine.vA_MainInletValve,
	vD_tankInletDrain:= machine.vD_inletDrainValve,	
	vF_TankDrainValve:= machine.vF_TankDrainValve,
	vH_sprayBolls:= machine.vH_sprayBollsValve,
	vJ1_collectorDrainValve:= machine.vJ1_collectorDrainValve,
	vJ2_collectorDrainValve:= machine.vJ2_collectorDrainValve,
	vN_ManifoldValve:=machine.vN_ManifoldValve,
	vO_ManifoldValve:= machine.vO_ManifoldValve,
	vP_ManifoldValve:= machine.vP_ManifoldValve,
	vR_ManifoldValve:= machine.vR_ManifoldValve,
	vS_ManifoldValve:= machine.vS_ManifoldValve,
	vK_cleaningValve:= machine.vK_cleaningValve,
	tankPressure:= machine.tankPressure,
	nozzles:= fillerMachine.nozzles,  
	CIP_input:=CIP_Inputs,
	CIP_output:=CIP_Outputs,
	state=> machine.connectionCleaning.state);
	
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF (NOT xMBParam_CleaningParamLatch) THEN
	machine.tankCleaning.param.timeAfterEmptying			:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
	machine.tankCleaning.param.sprayballDuration			:= WORD_TO_REAL(wMB_TankClean_SprayballCleanTime);
	machine.tankCleaning.param.sprayballBreakDuration		:= WORD_TO_REAL(wMB_TankClean_SprayballCleanIdleTime);
	machine.tankCleaning.param.nrSprayballCycles			:= WORD_TO_INT (wMB_TankClean_SprayballCleanRepeat);
	machine.tankCleaning.param.setTankLvlMax				:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;
	machine.tankCleaning.param.setTankLvlMin				:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;
ELSE
	machine.tankCleaning.param.timeAfterEmptying			:= machine.param.cleaning_param.tankCleaning_timeAfterEmptying;
	machine.tankCleaning.param.sprayballDuration			:= machine.param.cleaning_param.tankCleaning_sprayballDuration;
	machine.tankCleaning.param.sprayballBreakDuration		:= machine.param.cleaning_param.tankCleaning_sprayballBreakDuration;
	machine.tankCleaning.param.nrSprayballCycles			:= machine.param.cleaning_param.tankCleaning_nrSprayballCycles;
	machine.tankCleaning.param.setTankLvlMax				:= machine.param.cleaning_param.tankCleaning_setTankLvlMax;
	machine.tankCleaning.param.setTankLvlMin				:= machine.param.cleaning_param.nozzlesCleaning_setTankLvlMin;
END_IF

machine.tankCleaning.drive.StageEnd:=NOT CIP_TankCleaning_stage;

machine.tankCleaning.drive(
	volumeMeasureBuffertank:= rVolumeMeasureBuffertank_L, 
	rSetPressure:= WORD_TO_REAL (wMB_EmptyingPointPressureMeasureBuffertank)/100,
	xAlarm:= xMBErr_FAULT OR xTank_MBErr_FAULT,
	iNrNozzlesInMachine:=machine.config.iNozzleNumbers,
	param:= machine.tankCleaning.param, 
	vA_MainInletValve:= machine.vA_MainInletValve,
	vD_tankInletDrain:= machine.vD_inletDrainValve,	
	vF_TankDrainValve:= machine.vF_TankDrainValve,
	vE_inletDrainValve:= machine.vD_inletDrainValve,
	vH_sprayBolls:= machine.vH_sprayBollsValve,
	vI_sprayBolls:= machine.vI_sprayBollsValve,
	vJ1_collectorDrainValve:= machine.vJ1_collectorDrainValve,
	vJ2_collectorDrainValve:= machine.vJ2_collectorDrainValve,
	vK_cleaningValve:= machine.vK_cleaningValve,
	vN_ManifoldValve:=machine.vN_ManifoldValve,
	vT_CIPValve := machine.vT_CIPValve,
	tankPressure:= machine.tankPressure,
	nozzles:= fillerMachine.nozzles,  
	CIP_input:=CIP_Inputs,
	CIP_output:=CIP_Outputs,
	state=> machine.tankCleaning.state);
	
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBPar_NozzleCleaningBy8:=wMBPar_Options3.6;

IF (NOT xMBParam_CleaningParamLatch) THEN
	machine.nozzlesCleaning.param.timeAfterEmptying		:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
	machine.nozzlesCleaning.param.iCntNozzleCycleClean	:= WORD_TO_INT(wMB_CntNozzleCycleClean);
	machine.nozzlesCleaning.param.timeNozzlesOpen		:= WORD_TO_REAL(wMB_NozzleCleanTime);
	machine.nozzlesCleaning.param.timeNozzleDelayClose	:= 0.5;
	machine.nozzlesCleaning.param.timeManifoldCleaning	:= WORD_TO_REAL(wMB_ManifoldCleaningTime);
	machine.nozzlesCleaning.param.setTankLvlMax			:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;
	machine.nozzlesCleaning.param.setTankLvlMin			:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;
	machine.nozzlesCleaning.param.CleaningNozzlesGroup	:= wMB_NozzleCleanGroup;
ELSE
	machine.nozzlesCleaning.param.timeAfterEmptying		:= machine.param.cleaning_param.nozzlesCleaning_timeAfterEmptying;
	machine.nozzlesCleaning.param.iCntNozzleCycleClean	:= machine.param.cleaning_param.nozzlesCleaning_iCntNozzleCycleClean;
	machine.nozzlesCleaning.param.timeNozzlesOpen		:= machine.param.cleaning_param.nozzlesCleaning_timeNozzlesOpen;
	machine.nozzlesCleaning.param.timeNozzleDelayClose	:= machine.param.cleaning_param.nozzlesCleaning_timeNozzleDelayClose;
	machine.nozzlesCleaning.param.timeManifoldCleaning	:= machine.param.cleaning_param.nozzlesCleaning_timeManifoldCleaning;
	machine.nozzlesCleaning.param.setTankLvlMax			:= machine.param.cleaning_param.nozzlesCleaning_setTankLvlMax;
	machine.nozzlesCleaning.param.setTankLvlMin			:= machine.param.cleaning_param.nozzlesCleaning_setTankLvlMin;
	machine.nozzlesCleaning.param.CleaningNozzlesGroup	:= wMB_NozzleCleanGroup;
END_IF

machine.nozzlesCleaning.drive.StageEnd:=NOT CIP_NozzlesCleaning_stage;

machine.nozzlesCleaning.drive(
	volumeMeasureBuffertank:= rVolumeMeasureBuffertank_L, 
	rSetPressure:= WORD_TO_REAL (wMB_EmptyingPointPressureMeasureBuffertank)/100,
	xAlarm:= xMBErr_FAULT OR xTank_MBErr_FAULT,
	xEmergencyOk:= machine.state.emergencyDelayed,
	iNrNozzlesInMachine:=machine.config.iNozzleNumbers,
	param:= machine.nozzlesCleaning.param, 
	vA_MainInletValve:= machine.vA_MainInletValve,
	vD_tankInletDrain:= machine.vD_inletDrainValve,	
	vF_TankDrainValve:= machine.vF_TankDrainValve,
	vE_inletDrainValve:= machine.vD_inletDrainValve,
	vH_sprayBolls:= machine.vH_sprayBollsValve,
	vJ1_collectorDrainValve:= machine.vJ1_collectorDrainValve,
	vJ2_collectorDrainValve:= machine.vJ2_collectorDrainValve,
	vN_ManifoldValve:= machine.vN_ManifoldValve,
	vO_ManifoldValve:= machine.vO_ManifoldValve,
	vP_ManifoldValve:= machine.vP_ManifoldValve,
	vR_ManifoldValve:= machine.vR_ManifoldValve,
	vS_ManifoldValve:= machine.vS_ManifoldValve,
	vK_cleaningValve:= machine.vK_cleaningValve,
	tankPressure:= machine.tankPressure,
	tankVolume:=machine.tankVolume,
	nozzles:= fillerMachine.nozzles,  
	CIP_input:=CIP_Inputs,
	CIP_output:=CIP_Outputs,
	state=> machine.nozzlesCleaning.state);

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF xMB_OilFlush THEN
	machine.nozzlesBlowing.param.timeAfterEmptying		:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
	machine.nozzlesBlowing.param.iCntNozzleCycleBlow	:= 1;
	machine.nozzlesBlowing.param.timeNozzlesOpen		:= 10;	
	machine.nozzlesBlowing.param.timeManifoldBlow		:= 5;
	machine.nozzlesBlowing.param.timeTankBlowClose		:= 10;
	machine.nozzlesBlowing.param.timeTankBlowOpen		:= 60;
	machine.nozzlesBlowing.param.iCntTankCycleBlow		:= 1;
ELSE
	IF (NOT xMBParam_CleaningParamLatch) THEN
		machine.nozzlesBlowing.param.timeAfterEmptying		:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
		machine.nozzlesBlowing.param.iCntNozzleCycleBlow	:= WORD_TO_INT(wMB_BlowingReapeatCycle);
		machine.nozzlesBlowing.param.timeNozzlesOpen		:= WORD_TO_REAL(wMB_BlowingTimeOpenNozzle);	
		machine.nozzlesBlowing.param.timeManifoldBlow		:= WORD_TO_REAL(wMB_CleaingManifoldBlow);
		machine.nozzlesBlowing.param.timeTankBlowClose		:= WORD_TO_REAL(wMB_CleaingTankBlowClose);
		machine.nozzlesBlowing.param.timeTankBlowOpen		:= WORD_TO_REAL(wMB_CleaingTankBlowOpen);
		machine.nozzlesBlowing.param.iCntTankCycleBlow		:= WORD_TO_INT(wMB_CleaingTankBlowCycles);
	ELSE
		machine.nozzlesBlowing.param.timeAfterEmptying		:= machine.param.cleaning_param.nozzlesBlowing_timeAfterEmptying;
		machine.nozzlesBlowing.param.iCntNozzleCycleBlow	:= machine.param.cleaning_param.nozzlesBlowing_iCntNozzleCycleBlow;
		machine.nozzlesBlowing.param.timeNozzlesOpen		:= machine.param.cleaning_param.nozzlesBlowing_timeNozzlesOpen;	
		machine.nozzlesBlowing.param.timeManifoldBlow		:= machine.param.cleaning_param.nozzlesBlowing_timeManifoldBlow;
		machine.nozzlesBlowing.param.timeTankBlowClose		:= machine.param.cleaning_param.nozzlesBlowing_timeTankBlowClose;
		machine.nozzlesBlowing.param.timeTankBlowOpen		:= machine.param.cleaning_param.nozzlesBlowing_timeTankBlowOpen;
		machine.nozzlesBlowing.param.iCntTankCycleBlow		:= machine.param.cleaning_param.nozzlesBlowing_iCntTankCycleBlow;
	END_IF
END_IF

machine.nozzlesBlowing.drive(
	volumeMeasureBuffertank:= rVolumeMeasureBuffertank_L, 
	rSetPressure:= WORD_TO_REAL (wMB_BlowingPointPressureMeasureBuffertank)/100,
	xAlarm:= xMBErr_FAULT OR xTank_MBErr_FAULT,
	iNrNozzlesInMachine:=machine.config.iNozzleNumbers,
	param:= machine.nozzlesBlowing.param, 
	vA_MainInletValve:= machine.vA_MainInletValve,
	vD_tankDirectInput:= machine.vD_inletDrainValve,	
	vF_TankDrainValve:= machine.vF_TankDrainValve,
	vH_sprayBolls:= machine.vH_sprayBollsValve,
	vI_sprayBolls:= machine.vI_sprayBollsValve,
	vT_CIPValve:= machine.vT_CIPValve,
	vJ1_collectorDrainValve:= machine.vJ1_collectorDrainValve,
	vJ2_collectorDrainValve:= machine.vJ2_collectorDrainValve,
	vN_ManifoldValve:= machine.vN_ManifoldValve,
	vO_ManifoldValve:= machine.vO_ManifoldValve,
	vP_ManifoldValve:= machine.vP_ManifoldValve,
	vR_ManifoldValve:= machine.vR_ManifoldValve,
	vS_ManifoldValve:= machine.vS_ManifoldValve,
	vK_cleaningValve:= machine.vK_cleaningValve,
	tankPressure:= machine.tankPressure,
	nozzles:= fillerMachine.nozzles,  
	CIP_input:=CIP_Inputs,
	CIP_output:=CIP_Outputs,
	state=> machine.nozzlesBlowing.state);
	
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ##################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
