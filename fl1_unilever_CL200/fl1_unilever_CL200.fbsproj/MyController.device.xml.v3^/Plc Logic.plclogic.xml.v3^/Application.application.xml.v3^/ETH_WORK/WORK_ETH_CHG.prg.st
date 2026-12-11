__METADATA__
{
  "v3Meta": {
    "objectGuid": "a9aa5113-41d8-45e0-b80f-ab9320376f6c",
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
PROGRAM WORK_ETH_CHG
VAR
	BLINK_FillerToCapper: BLINK;
	xWatchdog: BOOL;

	TON_ClrCounter: TON;
	cageConvFull: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
BLINK_FillerToCapper (ENABLE:= TRUE, TIMELOW:= T#300MS, TIMEHIGH:= T#300MS, OUT=> xWatchdog);

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ######################################################################################################### *)
(* ######################################################################################################### *)
ETH_FLToCap1.work									:= TRUE;
ETH_FLToCap1.watchdog								:= xWatchdog;
ETH_FLToCap1.ready									:= machine.state.initializationStatus OR machine.state.active;
ETH_FLToCap1.manualMode							:= machine.state.manualMode;
ETH_FLToCap1.firstRun								:= machine.state.firstRun;
ETH_FLToCap1.active								:= machine.state.active;
ETH_FLToCap1.initializationRunning					:= machine.state.initializationRunning;
ETH_FLToCap1.initializationStatus					:= machine.state.initializationStatus;
ETH_FLToCap1.globalAlarm							:= machine.state.globalAlarm;
ETH_FLToCap1.alarmStopNextMachine					:= machine.state.alarmStopNextMachine;
ETH_FLToCap1.estopStatus							:= xIn_Estop_OK;
ETH_FLToCap1.guardStatus							:= xIn_Guard_OK;

ETH_FLToCap1.stoping								:= machine.state.stoping;
ETH_FLToCap1.clearing								:= machine.state.clearing;
ETH_FLToCap1.finishProduction						:= machine.state.finishProduction;
ETH_FLToCap1.transparentMode						:= machine.state.transparentMode;


ETH_FLToCap1.keyReset								:= xIn_KeyReset;
ETH_FLToCap1.keyStart								:= xIn_KeyStart;
ETH_FLToCap1.keyStop								:= xIn_KeyStop;

ETH_FLToCap1.recepNr								:= 1;


(* ######################################################################################################### *)
ETH_FLToCDP:= ETH_FLToCap1;

(* ######################################################################################################### *)
(* ######################################################################################################### *)
ETH_FLToMC:= ETH_FLToCap1;

ETH_FLToOut:= ETH_FLToCap1;	 


ETH_FL1ToFL2:= ETH_FLToCap1;


ETH_FL1ToFL2_PushActPos			:= machine.MovePos_P1.state.actPos;
ETH_FL1ToFL2_PushRuning			:= machine.MovePos_P1.state.runing;

ETH_FL1ToFL2_TrayInOk 			:= (xIn_TrayOpen1 AND xIn_TrayOpen2 AND xIn_TrayOpen3 AND xIn_TrayOpen4 AND xIn_TrayOpen5 AND xIn_TrayOpen6) OR (NOT machine.config.trayCheckEn);

ETH_FL1ToFL2_CentrOpenSens		:= xIn_CentrOpenSensor;
ETH_FL1ToFL2_CentrCloseSens		:= xIn_CentrCloseSensor;


ETH_FL1ToFL2_CenterPSEActPos	:= machine.pseCentrFiller.state.actualPos_mm;
ETH_FL1ToFL2_CenterPSEPos		:= machine.pseCentrFiller.param.targetPos;
ETH_FL1ToFL2_CenterPSEHomePos	:= machine.pseCentrFiller.param.homePos;

ETH_FL1ToFL2_CenterPSERuning	:= machine.pseCentrFiller.state.runing;
ETH_FL1ToFL2_CenterPSEDone		:= machine.pseCentrFiller.state.done;
ETH_FL1ToFL2_CenterPSEError		:= machine.pseCentrFiller.state.err;

ETH_FL1ToFL2_NozzleH_WaitPos	:= machine.state.nozzleH_CleaningPos;
ETH_FL1ToFL2_NozzleH_FillingPos	:= machine.state.nozzleH_FillingPos;

ETH_FL1ToFL2_CenterPseSafetyPos	:= machine.state.centerPseSafetyPos;


ETH_FL1ToFL2_Cnt				:= ETH_FL1ToFL2_Cnt + 1;
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
ETH_FillerToPDP.work									:= TRUE;
ETH_FillerToPDP.watchdog								:= xWatchdog;
ETH_FillerToPDP.ready									:= machine.state.initializationStatus OR machine.state.active;
ETH_FillerToPDP.manualMode								:= machine.state.manualMode;
ETH_FillerToPDP.firstRun								:= machine.state.firstRun;
ETH_FillerToPDP.active									:= machine.state.active;
ETH_FillerToPDP.initializationRunning					:= machine.state.initializationRunning;
ETH_FillerToPDP.initializationStatus					:= machine.state.initializationStatus;
ETH_FillerToPDP.globalAlarm								:= machine.state.globalAlarm;
ETH_FillerToPDP.estopStatus								:= xIn_Estop_OK;
ETH_FillerToPDP.guardStatus								:= xIn_Guard_OK;

//ETH_FillerToPDP.conveyor								:= xOut_FlexStart;
ETH_FillerToPDP.stoping									:= machine.state.stoping;
ETH_FillerToPDP.clearing								:= machine.state.clearing;
ETH_FillerToPDP.finishProduction						:= machine.state.finishProduction;
ETH_FillerToPDP.transparentMode							:= machine.state.transparentMode;

ETH_FillerToPDP.keyReset								:= xIn_KeyReset;
ETH_FillerToPDP.keyStart								:= xIn_KeyStart;
ETH_FillerToPDP.keyStop									:= xIn_KeyStop;

//ETH_FillerToPDP.recepNr								:= g_W_ACT_RecepNR;.
ETH_FillerToPDP.recepNr									:= 1;

ETH_FL1ToOutfeed_Outfeed_Command := Outfeed_Command;
Outfeed_Admin := ETH_OutfeedToFL1_Outfeed_Admin;
Outfeed_Status := ETH_OutfeedToFL1_Outfeed_Status;

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
ETH_FL1ToFL2_ClnVentActive:= xMB_EmptyingTankAutoClean OR xMB_AutoVentingStart OR xMB_AutoCleaning OR xMB_OilFlush;
	

worker_Filler_mapping();
