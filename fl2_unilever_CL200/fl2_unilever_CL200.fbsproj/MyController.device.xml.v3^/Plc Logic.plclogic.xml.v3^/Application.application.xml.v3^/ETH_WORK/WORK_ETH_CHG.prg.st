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
(*
	Purpose     : Publishes filler status, watchdog and push/centring PSE data on Ethernet to capper, MC, PDP and the other filler.
	Task        : ETH_CHG (cyclic)
*)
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
ETH_FLToCap1.work									:= TRUE;
ETH_FLToCap1.watchdog								:= xWatchdog;
ETH_FLToCap1.ready								:= machine.state.initializationStatus OR machine.state.active;
ETH_FLToCap1.manualMode							:= machine.state.manualMode;
ETH_FLToCap1.firstRun								:= machine.state.firstRun;
ETH_FLToCap1.active								:= machine.state.active;
ETH_FLToCap1.initializationRunning				:= machine.state.initializationRunning;
ETH_FLToCap1.initializationStatus					:= machine.state.initializationStatus;
ETH_FLToCap1.globalAlarm							:= machine.state.globalAlarm;
ETH_FLToCap1.alarmStopNextMachine					:= machine.state.alarmStopNextMachine;
ETH_FLToCap1.estopStatus							:= machine.io.in.Estop_OK;
ETH_FLToCap1.guardStatus							:= machine.io.in.Guard_OK;

ETH_FLToCap1.stoping								:= machine.state.stoping;
ETH_FLToCap1.clearing								:= machine.state.clearing;
ETH_FLToCap1.finishProduction						:= machine.state.finishProduction;
ETH_FLToCap1.transparentMode						:= machine.state.transparentMode;


ETH_FLToCap1.keyReset								:= machine.io.in.KeyReset;
ETH_FLToCap1.keyStart								:= machine.io.in.KeyStart;
ETH_FLToCap1.keyStop								:= machine.io.in.KeyStop;

ETH_FLToCap1.recepNr								:= 1;

(* ######################################################################################################### *)
(* ######################################################################################################### *)
ETH_FLToCDP:= ETH_FLToCap1;

(* ######################################################################################################### *)
(* ######################################################################################################### *)
ETH_FLToMC:= ETH_FLToCap1;

ETH_FLToOut:= ETH_FLToCap1;	 

(* ######################################################################################################### *)
ETH_FL2ToFL1:= ETH_FLToCap1;

ETH_FL2ToFL1_PushActPos:= machine.MovePos_P1.state.actPos;
ETH_FL2ToFL1_PushRuning:= machine.MovePos_P1.state.runing;
ETH_FL2ToFL1_PushValid			:= MOTIONS_P1_GUARD.xPosValid;	// FIL-74
ETH_FL2ToFL1_PushReach			:= MOTIONS_P1_GUARD.rReach;		// FIL-74
ETH_FL2ToFL1_StartDosingPump:=FALSE;

ETH_FL2ToFL1_NozzleH_WaitPos	:= machine.state.nozzleH_CleaningPos;
ETH_FL2ToFL1_NozzleH_FillingPos	:= machine.state.nozzleH_FillingPos;


ETH_FL2ToFL1_Cnt:= ETH_FL2ToFL1_Cnt + 1;

ETH_FL2ToFL1_State.workMode		:= machine.packML_u2.state.workMode;
ETH_FL2ToFL1_State.workState	:= machine.packML_u2.state.workState;

(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ######################################################################################################### *)

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
ETH_FLToPDP.work									:= TRUE;
ETH_FLToPDP.watchdog								:= xWatchdog;
ETH_FLToPDP.ready									:= machine.state.initializationStatus OR machine.state.active;
ETH_FLToPDP.manualMode								:= machine.state.manualMode;
ETH_FLToPDP.firstRun								:= machine.state.firstRun;
ETH_FLToPDP.active									:= machine.state.active;
ETH_FLToPDP.initializationRunning					:= machine.state.initializationRunning;
ETH_FLToPDP.initializationStatus					:= machine.state.initializationStatus;
ETH_FLToPDP.globalAlarm								:= machine.state.globalAlarm;
ETH_FLToPDP.estopStatus								:= machine.io.in.Estop_OK;
ETH_FLToPDP.guardStatus								:= machine.io.in.Guard_OK;

ETH_FLToPDP.stoping									:= machine.state.stoping;
ETH_FLToPDP.clearing								:= machine.state.clearing;
ETH_FLToPDP.finishProduction						:= machine.state.finishProduction;
ETH_FLToPDP.transparentMode							:= machine.state.transparentMode;

ETH_FLToPDP.keyReset								:= machine.io.in.KeyReset;
ETH_FLToPDP.keyStart								:= machine.io.in.KeyStart;
ETH_FLToPDP.keyStop									:= machine.io.in.KeyStop;

ETH_FLToPDP.recepNr									:= 1;

ETH_FL2ToFL1_UserCounter	:= userCounter;
ETH_FL2ToFL1_wFillerPerformance := g_W_Performance_ALL;
ETH_FL2ToFL1_ManualMode		:= machine.state.manualMode;	// "Go" of the centring drives in FL1 (worker_pse_motors)
ETH_FL2ToFL1_Active			:= machine.state.active;

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (NOT machine.param.fl2_production) THEN
	machine.io.in.TrayInSens			:= TRUE;
ELSE
	machine.io.in.TrayInSens			:= ETH_FL1ToFL2_TrayInOk;	
END_IF

machine.io.in.CentrOpenSensor		:= ETH_FL1ToFL2_CentrOpenSens;;
machine.io.in.CentrCloseSensor	:= ETH_FL1ToFL2_CentrCloseSens;


worker_Filler_mapping();

