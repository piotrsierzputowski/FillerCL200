__METADATA__
{
  "v3Meta": {
    "objectGuid": "88a7a9e0-f078-41cf-aa08-c12d968af18a",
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
PROGRAM worker_autoCleaning
VAR
	distep_AutoCleaning			: DINT:= 0;	
	TON_NozzleOpenDelay			: TON;
	TON_NozzleCloseDelay		: TON;
	TON_EndBlowingTime			: TON;
	TON_WaitForEndDrain: TON;
	TON_PumpBlowTime			: TON;
	xTestFeed: BOOL;
	inx				: INT;
	
	idxPumpBlowCycle : INT:=0;
	
	TON_WaitForPressureOff   : TON;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
machine.state.clearing:= xMB_EmptyingTankAutoClean OR xMB_PressureTankAutoClean OR xMB_NozzlesAutoClean OR xMB_AutoCleaning; 
machine.state.autocleaning_step:=DINT_TO_INT(distep_AutoCleaning);
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AutoCleaning				:= R40081.5;
xMBStop_AutoCleaning			:= R40082.5;

IF xMBRun_AutoCleaning THEN
	xMB_NozzlesAutoVenting:= FALSE;
	xMB_AutoCleaning:= TRUE;
	xMBRun_AutoCleaning:= FALSE;
	R40081:= R40081 AND ( 2#1111_1111_1101_1111);
END_IF

IF xMBStop_AutoCleaning THEN
	xMB_NozzlesAutoVenting:= FALSE;
	xMB_AutoCleaning:= FALSE;
	xMBStop_AutoCleaning:= FALSE;
	distep_AutoCleaning:= 3000;
	R40082:= R40082 AND ( 2#1111_1111_1101_1111);
END_IF

IF distep_AutoCleaning = 600 THEN
	xMB_DrainAutoClean:= TRUE;
ELSE
	xMB_DrainAutoClean:=FALSE;
END_IF

xMB_NozzlesState:=FALSE;
FOR inx:=1 TO 32 DO
	IF fillerMachine.nozzles[inx].opened THEN
		xMB_NozzlesState:=TRUE;
	END_IF
END_FOR
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

IF xMB_AutoCleaning AND 
	(distep_AutoCleaning > 50) AND
	(distep_AutoCleaning < 2000) AND
	(NOT machine.state.nozzleOnCleaningPos) THEN
	distep_AutoCleaning:= 3000;		
END_IF



IF machine.tankPressure.state.xStart AND NOT machine.tankPressure.state.xPressureValueOk AND
	(xMB_AutoCleaning OR xMB_AutoVentingStart OR xMBRun_EmptyingTankAutoClean) THEN
	xMB_PressureNotOk := TRUE;
ELSE
	xMB_PressureNotOk := FALSE;
END_IF

IF distep_AutoCleaning = 0 OR distep_AutoCleaning = 60 OR distep_AutoCleaning = 504 OR distep_AutoCleaning = 505 OR distep_AutoCleaning = 600 OR distep_AutoCleaning = 605 THEN
	CIP_Outputs.CIP_ready_next_stage:=TRUE;
ELSE
	//CIP_Outputs.CIP_ready_next_stage:=FALSE;
END_IF
(* ################################################# *)
(* ################################################# *)
CASE distep_AutoCleaning OF

(* ####################################################################################### *)
(* ################################################# *)
0:
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;

IF xMB_AutoCleaning THEN
	//??
	xTank_Zn_PRACA:= FALSE;
	xTANK_Send_MFILL_TankMinLevel:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xTank_MBStr_STOP:= FALSE;
	xMB_TankAirpressureFeedingWaterpump_MaxTime:= FALSE;
	xZn_MaxTime_Pump_STOP:= FALSE;
	xTank_Zn_MANUAL:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
	machine.vA_MainInletValve.faststop();


	xStopTank:= TRUE;
	xMB_TankPressure_OFF:= FALSE;
	machine.tankPressure.drive.stop ();
	machine.tankPressure.drive.releasePressure();
	xCleaningProcedureDone:= FALSE;
	distep_AutoCleaning:= 10;	
END_IF

(* ################################################# *)
10:
machine.nozzlePosCleaning.drive.init ();
distep_AutoCleaning:= 20;

(* ################################################# *)
20:
machine.nozzlePosCleaning.drive.start ();
distep_AutoCleaning:= 30;

(* ################################################# *)
30:
IF machine.nozzlePosCleaning.state.done THEN
	distep_AutoCleaning:= 50;
ELSIF machine.nozzlePosCleaning.state.error THEN
	distep_AutoCleaning:= 5000;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;	
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
50:
IF machine.state.nozzleOnCleaningPos THEN
	CIP_Outputs.CIP_ready := TRUE;
	distep_AutoCleaning:= 60;//200;//100;
ELSE
	distep_AutoCleaning:= 3000;
END_IF

(* ################################################# *)
60:
IF FillerProcessCom.Command.RequestToCIP AND FillerProcessCom.Command.TimeRemainingInCIP >0 THEN
	IF CIP_BypassCleaning_stage THEN
		distep_AutoCleaning := 200;
	ELSIF CIP_TankCleaning_stage THEN 
		distep_AutoCleaning:= 300;
	ELSIF CIP_NozzlesCleaning_stage THEN 
		distep_AutoCleaning:= 400;
	ELSIF CIP_Drain_Stage THEN
		distep_AutoCleaning:= 600;
	END_IF
			
ELSIF FillerProcessCom.Command.RequestToFlush AND (FillerProcessCom.Command.TimeRemainingFlushing) >0 THEN
	IF CIP_BypassCleaning_stage THEN
		distep_AutoCleaning := 200;
	ELSIF CIP_TankCleaning_stage THEN 
		distep_AutoCleaning:= 300;
	ELSIF CIP_NozzlesCleaning_stage THEN 
		distep_AutoCleaning:= 400;
	ELSIF CIP_Drain_Stage THEN
		distep_AutoCleaning:= 600;
	END_IF
ELSIF CIP_Inputs.CIP_End THEN
	distep_AutoCleaning:= 510;
ELSE
// 	distep_AutoCleaning:= 200; // nie otwieramy domyslnie zadnej drogi
END_IF

IF (NOT xMB_AutoCleaning) THEN
		distep_AutoCleaning:= 3000;
	ELSIF (NOT machine.state.emergencyDelayed) THEN
		distep_AutoCleaning:= 5000;
	ELSIF machine.state.globalAlarm THEN
		distep_AutoCleaning:= 5000;	
END_IF

(* #################################################################### *)
(* ################################################# *)
100:
 //Opróżnianie zbiornika
////xMB_EmptyingTankAutoClean:= TRUE;
distep_AutoCleaning:= 110;

(* ################################################# *)
110:
machine.tankEmpting.drive.startEmptying ();
IF machine.tankEmpting.state.running THEN
	distep_AutoCleaning:= 120;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
120:
IF machine.tankEmpting.state.done THEN
	distep_AutoCleaning:= 130;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
130:
machine.tankEmpting.drive.stop ();
distep_AutoCleaning:= 200;

(* #################################################################### *)
(* ################################################# *)
200:
// Mycie przyłącza zasilania zbiornika
distep_AutoCleaning:= 210;

(* ################################################# *)
210:
machine.connectionCleaning.drive.startClean ();
IF machine.connectionCleaning.state.running THEN
	distep_AutoCleaning:= 220;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
220:
IF machine.connectionCleaning.state.done THEN
	distep_AutoCleaning:= 230;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
230:
machine.connectionCleaning.drive.stop ();
distep_AutoCleaning:= 60;//300;

(* #################################################################### *)
(* ################################################# *)
300:
// Mycie zbiornika 
//xMB_PressureTankAutoClean:= TRUE;
distep_AutoCleaning:= 310;

(* ################################################# *)
310:
machine.tankCleaning.drive.startClean();
IF machine.tankCleaning.state.running THEN
	distep_AutoCleaning:= 320;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
320:
IF machine.tankCleaning.state.done THEN
	distep_AutoCleaning:= 330;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
330:
machine.tankCleaning.drive.stop();
distep_AutoCleaning:= 60;//400;	

(* #################################################################### *)
(* ################################################# *)
400:// Mycie wylewek
//xMB_NozzlesAutoClean:= TRUE;
distep_AutoCleaning:= 410;

(* ################################################# *)
410:
machine.nozzlesCleaning.drive.startClean();
IF machine.nozzlesCleaning.state.running THEN
	distep_AutoCleaning:= 420;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
420:
IF machine.nozzlesCleaning.state.done THEN
	distep_AutoCleaning:= 430;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
430:
machine.nozzlesCleaning.drive.stop();
distep_AutoCleaning:= 60;//500;

(* #################################################################### *)
500:

IF FillerProcessCom.Command.TimeRemainingFlushing = 0 OR FillerProcessCom.Command.TimeRemainingInCIP = 0 THEN
	TON_WaitForEndDrain(IN:=FALSE);
	distep_AutoCleaning:= 503;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= 5000;	
END_IF

(* #################################################################### *)
503:
//delay for communication rrefresh
TON_WaitForEndDrain(IN:=TRUE,PT:=T#1200MS);
IF TON_WaitForEndDrain.Q THEN
	TON_WaitForEndDrain(IN:=FALSE);
	distep_AutoCleaning:= 504;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* #################################################################### *)
504:

IF FillerProcessCom.Command.TimeRemainingFlushing > 1 OR FillerProcessCom.Command.TimeRemainingInCIP > 1 THEN
	TON_WaitForEndDrain(IN:=FALSE);
	distep_AutoCleaning:= 505;
ELSIF FillerProcessCom.Command.CurrentFlushStage=5 OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.END_PROCESS THEN//OR FillerProcessCom.Command.CurrentCIPStage = 1 THEN//CIP_Inputs.CIP_End THEN //Flush Air blow

	distep_AutoCleaning:= 510;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= 5000;
END_IF

(* ################################################# *)
505:

IF (FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) AND
	(FillerProcessCom.Command.CIPProcessState <> 9 AND FillerProcessCom.Command.FlushingProcessState <> 9) AND
	(FillerProcessCom.Command.CIPProcessState <> 10 AND FillerProcessCom.Command.FlushingProcessState <> 10) THEN //Flush or CIP Stopped
	distep_AutoCleaning:= 3000;//510;
	CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE;
ELSIF FillerProcessCom.Command.CurrentFlushStage = 5 
		OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.END_PROCESS THEN//OR FillerProcessCom.Command.CurrentCIPStage = 1 THEN//CIP_Inputs.CIP_End THEN //Flush Air blow

	distep_AutoCleaning:= 510;
	//CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE;
(*ELSIF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage >0 THEN//(FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) THEN
	distep_AutoCleaning:= 200;*)
ELSIF FillerProcessCom.Command.CurrentFlushStage = 2 
		OR FillerProcessCom.Command.CurrentFlushStage = 4  
		OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.DRAIN THEN //Draning stages
			CIP_Outputs.CIP_open_drain:=TRUE;
			CIP_Outputs.CIP_blow_request:=FALSE;
	distep_AutoCleaning:= 600;
ELSIF FillerProcessCom.Command.CurrentFlushStage = 1 
		OR FillerProcessCom.Command.CurrentFlushStage = 3  
		OR (FillerProcessCom.Command.CurrentCIPStage >= FillerProcess_CIP_STAGE.AIR_BLOW AND FillerProcessCom.Command.CurrentCIPStage <= FillerProcess_CIP_STAGE.SANITIZE) THEN //Draning stages
			distep_AutoCleaning:= 60; // distep_AutoCleaning:= 200; 
//ELSIF (NOT xMB_ConnectionTankAutoClean) THEN
//	distep_AutoCleaning:= 5000;
//ELSIF (NOT machine.state.emergencyDelayed) THEN
//	distep_AutoCleaning:= 5000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF


//xMB_BlowingAutoClean:= TRUE;
//distep_AutoCleaning:= 510;

(* ################################################# *)
510: //BLOWING
machine.nozzlesBlowing.drive.startBlowing();
IF machine.nozzlesBlowing.state.running THEN
	distep_AutoCleaning:= 520;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
520:
IF machine.nozzlesBlowing.state.done THEN
	distep_AutoCleaning:= 530;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
530:
machine.nozzlesBlowing.drive.stop();
(*IF (FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) AND
	(FillerProcessCom.Command.CIPProcessState <> 9 AND FillerProcessCom.Command.FlushingProcessState <> 9) AND
	(FillerProcessCom.Command.CIPProcessState <> 10 AND FillerProcessCom.Command.FlushingProcessState <> 10)*)
	(*(FillerProcessCom.Command.CIPProcessState = 1 AND FillerProcessCom.Command.FlushingProcessState = 1) THEN*)
//	(FillerProcessCom.Command.CIPProcessState = 1) THEN
	distep_AutoCleaning:= 3000;

IF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= 5000;	
END_IF
//distep_AutoCleaning:= 3000;//600;

(* #################################################################### *)
600:
CIP_Outputs.CIP_ready:=TRUE;
machine.vF_TankDrainValve.fastStart();
machine.vD_inletDrainValve.fastStart();
machine.vN_ManifoldValve.fastStart();
machine.vO_ManifoldValve.fastStart();
machine.vP_ManifoldValve.fastStart();
machine.vR_ManifoldValve.fastStart();
machine.vS_ManifoldValve.fastStart();
machine.vJ1_colectorDrainValve.fastStart();
machine.vJ2_colectorDrainValve.fastStart();
machine.vA_MainInletValve.fastStart();
machine.vT_CIPValve.fastStart();
machine.vH_sprayBollsValve.fastStart();
machine.vI_sprayBollsValve.fastStart();
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= TRUE;
	fillerMachine.nozzles[inx].close:= FALSE;	
END_FOR

IF NOT CIP_Drain_Stage THEN
		distep_AutoCleaning:= 605;
(*ELSIF (FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) AND
	(FillerProcessCom.Command.CIPProcessState <> 9 AND FillerProcessCom.Command.FlushingProcessState <> 9) AND
	(FillerProcessCom.Command.CIPProcessState <> 10 AND FillerProcessCom.Command.FlushingProcessState <> 10) THEN //Flush or CIP Stopped
	distep_AutoCleaning:= 3000;
	CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE; *)
(*ELSIF FillerProcessCom.Command.CurrentFlushStage=1 
		OR FillerProcessCom.Command.CurrentFlushStage=3 
		OR FillerProcessCom.Command.CurrentFlushStage=5 
		OR FillerProcessCom.Command.CurrentCIPStage = 7 
		OR (FillerProcessCom.Command.CurrentCIPStage >= 1 AND FillerProcessCom.Command.CurrentCIPStage <= 5) THEN//CIP_Inputs.CIP_End THEN //Flush Air blow
	distep_AutoCleaning:= 605;
	//CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE;*)
//ELSIF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage >0 THEN//Flush/Cip next stage (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) THEN
//	distep_AutoCleaning:= 200;
ELSIF (NOT xMB_AutoCleaning) THEN
			distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= 5000;	
END_IF

(* #################################################################### *)
605:
machine.vF_TankDrainValve.fastStop();
//machine.vD_inletDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();
machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vJ1_colectorDrainValve.fastStop();
machine.vJ2_colectorDrainValve.fastStop();
machine.vA_MainInletValve.fastStop();
machine.vT_CIPValve.fastStop();
machine.vH_sprayBollsValve.fastStop();
machine.vI_sprayBollsValve.fastStop();
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

(*IF (FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) AND
	(FillerProcessCom.Command.CIPProcessState <> 9 AND FillerProcessCom.Command.FlushingProcessState <> 9) AND
	(FillerProcessCom.Command.CIPProcessState <> 10 AND FillerProcessCom.Command.FlushingProcessState <> 10) THEN //Flush or CIP Stopped
	distep_AutoCleaning:= 3000;
	CIP_Outputs.CIP_ready:=FALSE;
	CIP_Outputs.CIP_open_drain:=FALSE; 
ELS*)
IF NOT CIP_Drain_Stage THEN
		distep_AutoCleaning:= 60; //distep_AutoCleaning:= 200;
(*ELSIF FillerProcessCom.Command.CurrentFlushStage=5 OR FillerProcessCom.Command.CurrentCIPStage = FillerProcess_CIP_STAGE.END_PROCESS THEN

	distep_AutoCleaning:= 510;*)
(*ELSIF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage >0 THEN//Flush/Cip next stage (FillerProcessCom.Command.TimeRemainingFlushing > 0 OR FillerProcessCom.Command.TimeRemainingInCIP > 0) THEN
	distep_AutoCleaning:= 200;*)
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 3000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
(*600:
distep_AutoCleaning:= 610;

(* ################################################# *)
610:
machine.pumpBlowing.drive.startBlowing();
IF machine.pumpBlowing.state.running THEN
	distep_AutoCleaning:= 620;
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 2000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;
ELSIF machine.state.globalAlarm THEN
 	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
620:
IF machine.pumpBlowing.state.done THEN
	distep_AutoCleaning:= 630;	
ELSIF (NOT xMB_AutoCleaning) THEN
	distep_AutoCleaning:= 2000;
ELSIF (NOT xMB_In_DS_CipActive)  THEN
	distep_AutoCleaning:= 2000;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
630:
machine.pumpBlowing.drive.stop();
distep_AutoCleaning:= 700;

(* #################################################################### *)
(* ################################################# *)
700:
distep_AutoCleaning:= 3000;*)

///ToDo clean up everything under

(* #################################################################### *)
2000:
machine.tankPressure.drive.stop();
machine.tankPressure.drive.releasePressure();

CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;
CIP_Outputs.CIP_blow_request:=FALSE;

xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_ConnectionTankAutoClean	:= FALSE;
xMB_RefillingTank			:= FALSE;

machine.sealingCleanValve.fastStop ();

xCleaningProcedureDone:= TRUE;
machine.productFeedingValve.fastStop ();
machine.vA_MainInletValve.faststop();
machine.vD_inletDrainValve.faststop();
machine.vF_TankDrainValve.faststop();
machine.vH_sprayBollsValve.faststop();
machine.vI_sprayBollsValve.fastStop();
machine.vJ1_colectorDrainValve.faststop();
machine.vJ2_colectorDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();

machine.vK_cleaningValve.faststop();

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vT_CIPValve.fastStop();

machine.state.lastDraining:= FALSE;

machine.tankEmpting.drive.stop ();
machine.connectionCleaning.drive.stop ();
machine.tankCleaning.drive.stop ();
machine.nozzlesCleaning.drive.stop ();
machine.nozzlesBlowing.drive.stop ();

FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

xMB_In_DS_CipActive := FALSE;

distep_AutoCleaning:= 0;

(* #################################################################### *)
(* #################################################################### *)
(* ################################################# *)
3000:
machine.tankPressure.drive.stop();
machine.tankPressure.drive.releasePressure();

CIP_Outputs.CIP_purge_request:=FALSE;
CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;
CIP_Outputs.CIP_blow_request:=FALSE;

xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_ConnectionTankAutoClean	:= FALSE;
xMB_RefillingTank			:= FALSE;


machine.productFeedingValve.fastStop ();
machine.vA_MainInletValve.faststop();
machine.vD_inletDrainValve.faststop();
machine.vF_TankDrainValve.faststop();
machine.vH_sprayBollsValve.faststop();
machine.vI_sprayBollsValve.fastStop();
machine.vJ1_colectorDrainValve.faststop();
machine.vJ2_colectorDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();
machine.vK_cleaningValve.faststop();
machine.vT_CIPValve.fastStop();
machine.state.lastDraining:= FALSE;

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vT_CIPValve.fastStop();

machine.tankEmpting.drive.stop ();
machine.connectionCleaning.drive.stop ();
machine.tankCleaning.drive.stop ();
machine.nozzlesCleaning.drive.stop ();
machine.nozzlesBlowing.drive.stop ();

FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR
distep_AutoCleaning:= 3010;

(* ################################################# *)
3010:
TON_WaitForPressureOff (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForPressureOff.Q) THEN
	distep_AutoCleaning:= 3020;
END_IF

(* ################################################# *)
3020:
machine.vF_TankDrainValve.fastStart();
machine.vJ1_colectorDrainValve.fastStart();
machine.vJ2_colectorDrainValve.fastStart();
machine.vN_ManifoldValve.fastStart();

machine.vO_ManifoldValve.fastStart();
machine.vP_ManifoldValve.fastStart();
machine.vR_ManifoldValve.fastStart();
machine.vS_ManifoldValve.fastStart();

TON_WaitForPressureOff (IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF TON_WaitForPressureOff.Q THEN
	distep_AutoCleaning:= 3030;	
END_IF

(* ################################################# *)
3030:
machine.sealingCleanValve.fastStop ();
distep_AutoCleaning:= 3040;	


(* ################################################# *)
3040:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR
TON_NozzleCloseDelay(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_NozzleCloseDelay.Q) THEN
	distep_AutoCleaning:= 3050;	
END_IF

(* ################################################# *)
3050:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

TON_NozzleOpenDelay(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF TON_NozzleOpenDelay.Q THEN
	distep_AutoCleaning:= 3060;
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_AutoCleaning:= 5000;	
END_IF

(* ################################################# *)
3060:
FOR inx:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

machine.vF_TankDrainValve.fastStop();
machine.vJ1_colectorDrainValve.fastStop();
machine.vJ2_colectorDrainValve.fastStop();
machine.vN_ManifoldValve.fastStop();

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();

machine.nozzlePosCleaning.drive.init ();
distep_AutoCleaning:= 3070;

(* ################################################# *)
3070:
machine.nozzlePosCleaning.drive.back ();
distep_AutoCleaning:= 3080;

(* ################################################# *)
3080:
IF machine.nozzlePosCleaning.state.doneBack THEN
	distep_AutoCleaning:= 3090;	
ELSIF machine.state.globalAlarm THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoCleaning:= 5000;
ELSIF machine.state.initializationRunning THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoCleaning:= 5000;
ELSIF (NOT machine.state.initializationStatus) THEN
	machine.nozzlePosCleaning.drive.stop ();
	distep_AutoCleaning:= 5000;
END_IF

(* ################################################# *)
3090:
//machine.tray.fastStart ();
distep_AutoCleaning:= 0;



(* ################################################# *)
5000:
FOR inx:= 1 TO 32 DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR

xMB_EmptyingTankAutoClean	:= FALSE;
xMB_PressureTankAutoClean	:= FALSE;
xMB_NozzlesAutoClean		:= FALSE;
xMB_BlowingAutoClean		:= FALSE;
xMB_AutoCleaning			:= FALSE;
xMB_ConnectionTankAutoClean	:= FALSE;
xMB_RefillingTank			:= FALSE;

machine.productFeedingValve.fastStop ();
machine.productFeedingValve.fastStop ();
machine.vA_MainInletValve.faststop();
machine.vD_tankDirectInput.faststop();	
machine.vD_inletDrainValve.faststop();
machine.vF_TankDrainValve.faststop();
machine.vH_sprayBollsValve.faststop();
machine.vJ1_colectorDrainValve.faststop();
machine.vK_cleaningValve.faststop();
machine.sealingCleanValve.fastStop();

machine.vO_ManifoldValve.fastStop();
machine.vP_ManifoldValve.fastStop();
machine.vR_ManifoldValve.fastStop();
machine.vS_ManifoldValve.fastStop();
machine.vT_CIPValve.fastStop();

CIP_Outputs.CIP_ready:=FALSE;
CIP_Outputs.CIP_open_drain:=FALSE;
CIP_Outputs.CIP_blow_request:=FALSE;

machine.tankEmpting.drive.stop ();
machine.connectionCleaning.drive.stop ();
machine.tankCleaning.drive.stop ();
machine.nozzlesCleaning.drive.stop ();
machine.nozzlesBlowing.drive.stop ();

FOR inx:= 1 TO 32 DO
	fillerMachine.nozzles[inx].open:= FALSE;
	fillerMachine.nozzles[inx].close:= TRUE;	
END_FOR
distep_AutoCleaning:= 0;


END_CASE
