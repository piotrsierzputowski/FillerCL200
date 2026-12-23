__METADATA__
{
  "v3Meta": {
    "objectGuid": "ca5d13af-3a2c-4fec-92fd-5f1883e45be9",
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
PROGRAM worker_cip_param
(*
	Purpose     : Copies HMI cleaning settings (emptying, sprayball, nozzle cleaning, blowing times) into cleaning parameters.
	Called from : worker_Filler_PML_station_ctrl
*)
VAR
END_VAR
VAR CONSTANT	// FIL-19
	DRAIN_BY_DRAIN_TIME		: REAL := 30.0;	// [s]
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.param.cleaning_param.tankEmptying_timeDrainingByNozzle					:= WORD_TO_REAL(wMB_TankClean_EmptyingNozzleTime);
machine.param.cleaning_param.tankEmptying_timeDrainingByDrain					:= DRAIN_BY_DRAIN_TIME;
machine.param.cleaning_param.tankEmptying_timeAfterEmptying						:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
machine.param.cleaning_param.tankEmptying_tankEmptyLevel							:= INT_TO_REAL(iTankZeroLevel);

machine.param.cleaning_param.connectionCleaning_timeAfterEmptying				:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
machine.param.cleaning_param.connectionCleaning_setTankLvlMax					:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;
machine.param.cleaning_param.connectionCleaning_inletDrainCleaningDuration		:= WORD_TO_REAL(wMB_TankClean_InletValveCleaningTime);

machine.param.cleaning_param.tankCleaning_timeAfterEmptying						:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
machine.param.cleaning_param.tankCleaning_sprayballDuration						:= WORD_TO_REAL(wMB_TankClean_SprayballCleanTime);
machine.param.cleaning_param.tankCleaning_sprayballBreakDuration				:= WORD_TO_REAL(wMB_TankClean_SprayballCleanIdleTime);
machine.param.cleaning_param.tankCleaning_nrSprayballCycles						:= WORD_TO_INT (wMB_TankClean_SprayballCleanRepeat);
machine.param.cleaning_param.tankCleaning_setTankLvlMax							:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;

machine.param.cleaning_param.nozzlesCleaning_timeAfterEmptying					:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
machine.param.cleaning_param.nozzlesCleaning_iCntNozzleCycleClean				:= WORD_TO_INT(wMB_CntNozzleCycleClean);
machine.param.cleaning_param.nozzlesCleaning_timeNozzlesOpen					:= WORD_TO_REAL(wMB_NozzleCleanTime);
machine.param.cleaning_param.nozzlesCleaning_timeNozzleDelayClose				:= 1;
machine.param.cleaning_param.nozzlesCleaning_timeManifoldCleaning				:= WORD_TO_REAL(wMB_ManifoldCleaningTime);
machine.param.cleaning_param.nozzlesCleaning_setTankLvlMax						:= wMB_SetPointMAX_CLEAN_VolumeMeasureBuffertank/10;
machine.param.cleaning_param.nozzlesCleaning_setTankLvlMin						:= wMB_SetPointMIN_CLEAN_VolumeMeasureBuffertank/10;

machine.param.cleaning_param.nozzlesBlowing_timeAfterEmptying					:= WORD_TO_REAL(wMB_TankClean_EmptyingTankTime);
machine.param.cleaning_param.nozzlesBlowing_iCntNozzleCycleBlow					:= WORD_TO_INT(wMB_BlowingReapeatCycle);
machine.param.cleaning_param.nozzlesBlowing_timeNozzlesOpen						:= WORD_TO_REAL(wMB_BlowingTimeOpenNozzle);	
machine.param.cleaning_param.nozzlesBlowing_timeManifoldBlow					:= WORD_TO_REAL(wMB_CleaingManifoldBlow);
machine.param.cleaning_param.nozzlesBlowing_timeTankBlowClose					:= WORD_TO_REAL(wMB_CleaingTankBlowClose);
machine.param.cleaning_param.nozzlesBlowing_timeTankBlowOpen					:= WORD_TO_REAL(wMB_CleaingTankBlowOpen);
machine.param.cleaning_param.nozzlesBlowing_iCntTankCycleBlow					:= WORD_TO_INT(wMB_CleaingTankBlowCycles);

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

