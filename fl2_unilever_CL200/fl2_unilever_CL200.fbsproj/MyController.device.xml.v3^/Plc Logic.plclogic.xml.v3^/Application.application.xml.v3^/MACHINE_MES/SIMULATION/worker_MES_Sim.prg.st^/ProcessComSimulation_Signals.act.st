__METADATA__
{
  "v3Meta": {
    "objectGuid": "2a499aa6-e9d0-4420-b46f-83a1786b407f",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF machine.tankVolume.state.tankActlevel > rSetPointHighMAX_VolumeMeasureBuffertank THEN
	FillerProcessCom.Status.SideBowlLevelHiHi := FALSE;
ELSE
	FillerProcessCom.Status.SideBowlLevelHiHi := TRUE;
END_IF

FillerProcessCom.Status.SpeedBPM:=REAL_TO_DINT(machine.preformanceFiller.status.tenCycles);

IF (*machine.tankVolume.state.outProductFeeding AND*) FillerProcessCom.Command.RequestToPig THEN
	FillerProcessCom.Status.FillerReadyForPig:=TRUE;
ELSE
	FillerProcessCom.Status.FillerReadyForPig:=FALSE;
END_IF

FillerProcessCom.Status.FillerReadyForProduct:= machine.tankVolume.state.outProductFeeding AND
												machine.vA_MainInletValve.state.out AND machine.vA_MainInletValve.state.outOK;

FillerProcessCom.Status.EStopActive:=machine.safetyStatus.fillerRDY;

xMBParam_TestCyclesOnlyVenting:=R40416.3;
CIP_DrainValveOpen := TRUE;
(* ########################################################################### *)

(*xMBStr_ProductCodeAcknowledged:=R40050.8;

IF FillerProcessCom.Command.ConfirmationCodeRequest THEN
	xMB_ProductCodeAck:=TRUE;//visibility for HMI popup = TRUE
ELSE
	xMB_ProductCodeAck:=FALSE;
	FillerProcessCom.Status.ConfirmationCodeRequestAcknowledged := FALSE;
END_IF

IF xMBStr_ProductCodeAcknowledged THEN //popup accept
	xMB_ProductCodeAck:=FALSE; //visibility fot HMI popup = FALSE
	FillerProcessCom.Status.ConfirmationCodeRequestAcknowledged := TRUE;
	xMBStr_ProductCodeAcknowledged:=FALSE;
	R40050:= R40050 AND ( 2#1111_1110_1111_1111);
END_IF

(* ############################################################################ *)
xMBParam_Venting_Way1:=R40416.0;
xMBParam_Venting_Way2:=R40416.1;
xMBParam_Venting_Drain:=R40416.2;

IF FillerProcessCom.Status.RequestToPurgeToTote THEN
	IF wMB_DrainWay=0 THEN//xMBParam_Venting_Way1 THEN
		FillerProcessCom.Status.VentingWay1:=TRUE;
		FillerProcessCom.Status.VentingWay2:=FALSE;
		FillerProcessCom.Status.VentingDrain:=FALSE;
	ELSIF wMB_DrainWay=1 THEN//xMBParam_Venting_Way2 THEN
		FillerProcessCom.Status.VentingWay1:=FALSE;
		FillerProcessCom.Status.VentingWay2:=TRUE;
		FillerProcessCom.Status.VentingDrain:=FALSE;
	ELSIF wMB_DrainWay=2 THEN//xMBParam_Venting_Drain THEN
		FillerProcessCom.Status.VentingWay1:=FALSE;
		FillerProcessCom.Status.VentingWay2:=FALSE;
		FillerProcessCom.Status.VentingDrain:=TRUE;
	END_IF
	
	IF machine.fillerAutoVenting.state.flushing THEN
		FillerProcessCom.Status.VentingWay1:=FALSE;
		FillerProcessCom.Status.VentingWay2:=FALSE;
		FillerProcessCom.Status.VentingDrain:=TRUE;
	END_IF
ELSE
	FillerProcessCom.Status.VentingWay1:=FALSE;
	FillerProcessCom.Status.VentingWay2:=FALSE;
	FillerProcessCom.Status.VentingDrain:=FALSE;
END_IF*)

(* ###################################################################################################################### *)
FillerProcessCom.Command.CIPDestination := 1;
IF FillerProcessCom.Command.CIPDestination = 1 OR FillerProcessCom.Command.FlushDestination = 1 THEN
	CIP_Inputs.CIP_Ready:=TRUE;
ELSE
	CIP_Inputs.CIP_Ready:=FALSE;
END_IF

FillerProcessCom.Command.HotCIP_Bypass := 3000; //30%
FillerProcessCom.Command.HotCIP_Sprayballs := 4000; //40%
FillerProcessCom.Command.ColdCIP_Bypass := 3000; //30%
FillerProcessCom.Command.ColdCIP_Sprayballs := 4000; //40%
FillerProcessCom.Command.TotalCIPStageTime := 1000;
IF NOT CIP_Outputs.CIP_ready THEN
	stepStage := 0;
END_IF

FillerProcessCom.Command.CIPInProgress := TRUE;

CASE stepStage OF
	
	0:
		
		IF CIP_Outputs.CIP_ready THEN
			TON_SimCleaning(In:=FALSE);
			stepStage := 10;
		END_IF
		
	10:
		FillerProcessCom.Command.CurrentCIPStage := 2; //Wet stage
		stepStage := 20;
		
	20: 
		FillerProcessCom.Command.CurrentCIPStage := 2;
		FillerProcessCom.Command.TimeRemainingInCIP := 750;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		CIP_BypassCleaning_stage:=TRUE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=FALSE;
		//Bypass cleaning
		TON_SimCleaning(In:=TRUE, PT:=T#1M);
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(In:=FALSE);
			stepStage := 30;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
	30: 
		FillerProcessCom.Command.CurrentCIPStage := 2;
		FillerProcessCom.Command.TimeRemainingInCIP := 450;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=TRUE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=FALSE;
		//Tank(Sprayball) cleaning
		TON_SimCleaning(In:=TRUE, PT:=T#1M);
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(In:=FALSE);
			stepStage := 40;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
	40: 
		FillerProcessCom.Command.CurrentCIPStage := 2;
		FillerProcessCom.Command.TimeRemainingInCIP := 100;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=TRUE;
		CIP_Drain_Stage:=FALSE;
		//Nozzle cleaning
		TON_SimCleaning(In:=TRUE, PT:=T#2M);
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(In:=FALSE);
			stepStage := 50;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
	50:
		//Finish 3 phases: bypass cleaning, Spayball cleaning, nozzle cleaning
		FillerProcessCom.Command.TimeRemainingInCIP := 0;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		//Delay switching between two phases
		TON_SimCleaningDelay(IN:=TRUE, PT:=T#2S);
		IF TON_SimCleaningDelay.Q THEN
			TON_SimCleaningDelay(IN:=FALSE);
			stepStage := 110;//60;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaningDelay(In:=FALSE);
		END_IF
		
	60: 
		FillerProcessCom.Command.CurrentCIPStage := 4;
		FillerProcessCom.Command.TimeRemainingInCIP := 750;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		//Bypass cleaning
		TON_SimCleaning(In:=TRUE, PT:=T#1M);
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(In:=FALSE);
			stepStage := 70;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
	70: 
		FillerProcessCom.Command.CurrentCIPStage := 4;
		FillerProcessCom.Command.TimeRemainingInCIP := 450;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		//Tank(Sprayball) cleaning
		TON_SimCleaning(In:=TRUE, PT:=T#1M);
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(In:=FALSE);
			stepStage := 80;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
	80: 
		FillerProcessCom.Command.CurrentCIPStage := 4;
		FillerProcessCom.Command.TimeRemainingInCIP := 100;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		//Nozzle cleaning
		TON_SimCleaning(In:=TRUE, PT:=T#2M);
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(In:=FALSE);
			stepStage := 90;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
	90:
		//Finish 3 phases: bypass cleaning, Spayball cleaning, nozzle cleaning
		FillerProcessCom.Command.TimeRemainingInCIP := 0;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		//Delay switching between two phases
		TON_SimCleaningDelay(IN:=TRUE, PT:=T#2S);
		IF TON_SimCleaningDelay.Q THEN
			TON_SimCleaningDelay(IN:=FALSE);
			stepStage := 110;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaningDelay(In:=FALSE);
		END_IF	
		
	110:
		FillerProcessCom.Command.CurrentCIPStage := 6; //Drain
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=TRUE;
		stepStage := 120;
		
	120:
		FillerProcessCom.Command.CurrentCIPStage := 6; //Drain
		FillerProcessCom.Command.TimeRemainingInCIP := 1000;
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		TON_SimCleaning(IN:=TRUE, Pt:=T#1M);
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=TRUE;
		
		IF TON_SimCleaning.Q THEN
			TON_SimCleaning(IN:=FALSE);
			stepStage := 210;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
	210:
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=FALSE;
		
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		FillerProcessCom.Command.CurrentCIPStage := 7; //Blowing
		stepStage := 220;
		
	220:
		FillerProcessCom.Command.CIPProcessState := 4; //CIP Running
		FillerProcessCom.Command.CurrentCIPStage := 7; //Blowing
		IF machine.nozzlesBlowing.state.done THEN
			FillerProcessCom.Command.CIPProcessState := 1;
			stepStage := 230;
		END_IF
	
	230:
		FillerProcessCom.Command.CIPProcessState := 1;
		FillerProcessCom.Command.FlushingProcessState := 1;
		TON_SimCleaningDelay(IN:=TRUE, PT:=T#15S);
		IF TON_SimCleaningDelay.Q THEN
			TON_SimCleaningDelay(IN:=FALSE);
			stepStage := 0;
		END_IF
		IF (machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.stopped) THEN
			TON_SimCleaning(In:=FALSE);
		END_IF
		
END_CASE


IF CIP_Inputs.CIP_remaining_time_stage<=1 OR FillerProcessCom.Command.CurrentCIPStage = 6 (*(FillerProcessCom.Command.TimeRemainingFlushing = 0 AND FillerProcessCom.Command.TimeRemainingInCIP = 0) AND (*NOT CIP_Inputs.CIP_running*)*)
	THEN//(FillerProcessCom.Command.CIPProcessState <> 4 AND FillerProcessCom.Command.FlushingProcessState <> 4) THEN
	CIP_Inputs.CIP_End:=TRUE;
ELSIF NOT machine.nozzlesCleaning.state.running THEN
	CIP_Inputs.CIP_End:=FALSE;
END_IF
CIP_Inputs.CIP_Purge_ready := TRUE;
CIP_Inputs.CIP_running:= TRUE;(*(FillerProcessCom.Command.CIPInProgress AND FillerProcessCom.Command.CurrentCIPStage > 0)
							OR (FillerProcessCom.Command.FlushInProgress AND
							(FillerProcessCom.Command.CurrentFlushStage = 1 
							OR  FillerProcessCom.Command.CurrentFlushStage = 3
							OR  FillerProcessCom.Command.CurrentFlushStage = 5));*)
CIP_Inputs.CIP_Return_pump_running:=TRUE; //CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING
CIP_Inputs.CIP_Route_ok:=TRUE; //CIP_TKR_TO_FLL_1.RT_ROUTE_OK
CIP_Inputs.CIP_State := FillerProcessCom.Command.CIPProcessState;
(*
IF FillerProcessCom.Command.CIPInProgress AND FillerProcessCom.Command.TotalCIPStageTime > 0 THEN
	CIP_Inputs.CIP_total_time:=FillerProcessCom.Command.TotalCIPStageTime;
	CIP_Inputs.CIP_remaining_time_stage:=FillerProcessCom.Command.TimeRemainingInCIP;//FillerProcessCom.Command.TotalCIPStageTime-FillerProcessCom.Command.TimeRemainingInCIP;
ELSIF FillerProcessCom.Command.FlushInProgress AND FillerProcessCom.Command.TotalFlushStageTime > 0 THEN
	CIP_Inputs.CIP_total_time:=FillerProcessCom.Command.TotalFlushStageTime;
	CIP_Inputs.CIP_remaining_time_stage:=FillerProcessCom.Command.TotalFlushStageTime-FillerProcessCom.Command.TimeRemainingFlushing;
ELSE*)
	CIP_Inputs.CIP_total_time:=FillerProcessCom.Command.TotalCIPStageTime;
	CIP_Inputs.CIP_remaining_time_stage:=FillerProcessCom.Command.TimeRemainingInCIP;
(*END_IF
*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

FillerProcessCom.Status.FillerReadyForCIP:= CIP_Outputs.CIP_ready;
FillerProcessCom.Status.FillerReadyForFlush:= CIP_Outputs.CIP_ready;
FillerProcessCom.Status.RequestToPurgeToTote:= CIP_Outputs.CIP_purge_request;
FillerProcessCom.Status.RequestToOpenDrainValve:= CIP_Outputs.CIP_open_drain;

FillerProcessCom.Status.RunPermissive := (machine.tankVolume.state.outProductFeeding AND 
											machine.vA_MainInletValve.state.out AND	machine.vA_MainInletValve.state.outOK) OR
												CIP_Outputs.CIP_Ready;

FillerProcessCom.Status.TankLevel := REAL_TO_DINT(machine.tankVolume.state.tankActlevel);

FillerProcessCom.Status.ProductionSetpoint:=REAL_TO_DINT(rSetPointMIN_VolumeMeasureBuffertank)*100;//REAL_TO_DINT((rSetPointMIN_VolumeMeasureBuffertank+rSetPointMAX_VolumeMeasureBuffertank)*100/2);
(* ###################################################################################################################### *)

FillerProcessCom.Status.InletDrainValveOpen:=machine.vD_inletDrainValve.state.outOK;
FillerProcessCom.Status.InletDrainValveClosed:=machine.vD_inletDrainValve.state.inOK;
FillerProcessCom.Status.InletDrainValveFaulted:=machine.vD_inletDrainValve.state.inErr OR machine.vD_inletDrainValve.state.outErr ;

FillerProcessCom.Status.MainInletValveOpen:=machine.vA_MainInletValve.state.outOK;
FillerProcessCom.Status.MainInletValveClosed:=machine.vA_MainInletValve.state.inOK;
FillerProcessCom.Status.MainInletValveFaulted:=machine.vA_MainInletValve.state.inErr OR machine.vA_MainInletValve.state.outErr ;

FillerProcessCom.Status.SideSprayballValveOpen:=machine.vI_sprayBollsValve.state.outOK;
FillerProcessCom.Status.SideSprayballValveClosed:=machine.vI_sprayBollsValve.state.inOK;
FillerProcessCom.Status.SideSprayballValveFaulted:=machine.vI_sprayBollsValve.state.inErr OR machine.vI_sprayBollsValve.state.outErr ;

FillerProcessCom.Status.SprayballValveOpen:=machine.vH_sprayBollsValve.state.outOK;
FillerProcessCom.Status.SprayballValveClosed:=machine.vH_sprayBollsValve.state.inOK;
FillerProcessCom.Status.SprayballValveFaulted:=machine.vH_sprayBollsValve.state.inErr OR machine.vH_sprayBollsValve.state.outErr ;

FillerProcessCom.Status.CIPValveOpen:=machine.vT_CIPValve.state.outOK;
FillerProcessCom.Status.CIPValveClosed:=machine.vT_CIPValve.state.inOK;
FillerProcessCom.Status.CIPValveFaulted:=machine.vT_CIPValve.state.inErr OR machine.vT_CIPValve.state.outErr ;

//CIP_FLL_1_TO_TKR.FM_CIP_REQUEST:=CIP_Outputs.CIP_request;
//CIP_FLL_1_TO_TKR.FM_RETURN_COMMAND:=CIP_Outputs.CIP_return_pump_cmd;
//CIP_FLL_1_TO_TKR.FM_SUPPLY_COMMAND:=CIP_Outputs.CIP_supply;
//CIP_FLL_1_TO_TKR.FM_RETURN_SPEED:=CIP_Outputs.CIP_return_pump_speed;
//CIP_FLL_1_TO_TKR.FM_SUPPLY_SPEED:=CIP_Outputs.CIP_pump_speed
