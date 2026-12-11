__METADATA__
{
  "v3Meta": {
    "objectGuid": "0f02ca0e-c562-4c9f-b8eb-cd67964631bf",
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

FillerProcessCom.Status.SpeedBPM := REAL_TO_DINT(rGlobalFillerPerformance);

IF (*machine.tankVolume.state.outProductFeeding AND*) FillerProcessCom.Command.RequestToPig THEN
	FillerProcessCom.Status.FillerReadyForPig:=TRUE;
ELSE
	FillerProcessCom.Status.FillerReadyForPig:=FALSE;
END_IF

FillerProcessCom.Status.FillerReadyForProduct:= machine.tankVolume.state.outProductFeeding AND
												machine.vA_MainInletValve.state.out AND machine.vA_MainInletValve.state.outOK;

FillerProcessCom.Status.EStopActive:=machine.safetyStatus.fillerRDY;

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
END_IF*)

(* ############################################################################ *)
(*xMBParam_Venting_Way1:=R40416.0;
xMBParam_Venting_Way2:=R40416.1;
xMBParam_Venting_Drain:=R40416.2;
xMBParam_TestCyclesOnlyVenting:=R40416.3;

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

//IF FillerProcessCom.Command.CIPDestination = 1 OR FillerProcessCom.Command.FlushDestination = 1 THEN
IF FillerProcessCom.Command.RequestToCIP OR FillerProcessCom.Command.RequestToFlush THEN
	CIP_Inputs.CIP_Ready:=TRUE;
ELSE
	CIP_Inputs.CIP_Ready:=FALSE;
END_IF

IF FillerProcessCom.Command.RequestToCIP THEN
	CIP_or_Flush := TRUE;
END_IF
IF FillerProcessCom.Command.RequestToFlush THEN
	CIP_or_Flush := FALSE;
END_IF

IF FillerProcessCom.Command.RequestToCIP OR FillerProcessCom.Command.RequestToFlush THEN
	CIP_Flush_started := TRUE;
END_IF
CIP_END_TON(IN:=CIP_Flush_started AND( 
		(CIP_or_Flush AND 
			(NOT FillerProcessCom.Command.CIPInProgress AND FillerProcessCom.Command.CIPProcessState = 10))
 		OR 
		(NOT CIP_or_Flush AND 
			(NOT FillerProcessCom.Command.FlushInProgress AND (FillerProcessCom.Command.FlushingProcessState = 10 OR FillerProcessCom.Command.CurrentFlushStage = 199)))
			), PT:=T#5S);
CIP_End_trg(CLK:=CIP_END_TON.Q);
IF CIP_End_trg.Q THEN
	CIP_Inputs.CIP_End:=TRUE;
ELSIF machine.nozzlesBlowing.state.running OR NOT xMB_AutoCleaning THEN
	CIP_Flush_started := FALSE;
	CIP_Inputs.CIP_End:=FALSE;
END_IF

CIP_Inputs.CIP_Purge_ready := TRUE;//FillerProcessCom.Command.PurgeToToteFillerRequestAcknowledged;
CIP_Inputs.CIP_running:= (FillerProcessCom.Command.CIPInProgress AND 
							(FillerProcessCom.Command.CurrentCIPStage > 0 OR FillerProcessCom.Command.CurrentCIPStage = 4))
							OR (FillerProcessCom.Command.FlushInProgress AND
							(FillerProcessCom.Command.CurrentFlushStage >0 OR FillerProcessCom.Command.CurrentFlushStage = 4));
CIP_Inputs.CIP_Return_pump_running:=TRUE; //CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING
CIP_Inputs.CIP_Route_ok:=TRUE; //CIP_TKR_TO_FLL_1.RT_ROUTE_OK
CIP_Inputs.CIP_State := FillerProcessCom.Command.CIPProcessState;
CIP_Inputs.CIP_Stage := FillerProcessCom.Command.CurrentCIPStage;
CIP_DrainValveOpen:=TRUE;
CIP_Inputs.CIP_BlowReady:=TRUE;

IF FillerProcessCom.Command.CIPInProgress AND FillerProcessCom.Command.TotalCIPStageTime > 0 THEN
	CIP_Inputs.CIP_total_time:=FillerProcessCom.Command.TotalCIPStageTime;
	CIP_Inputs.CIP_remaining_time_stage:=FillerProcessCom.Command.TimeRemainingInCIP;//FillerProcessCom.Command.TotalCIPStageTime-FillerProcessCom.Command.TimeRemainingInCIP;
ELSIF FillerProcessCom.Command.FlushInProgress AND FillerProcessCom.Command.TotalFlushStageTime > 0 THEN
	CIP_Inputs.CIP_total_time:=FillerProcessCom.Command.TotalFlushStageTime;
	CIP_Inputs.CIP_remaining_time_stage:=FillerProcessCom.Command.TimeRemainingFlushing;//FillerProcessCom.Command.TotalFlushStageTime-FillerProcessCom.Command.TimeRemainingFlushing;
ELSE
	CIP_Inputs.CIP_total_time:=0;
	CIP_Inputs.CIP_remaining_time_stage:=0;
END_IF


(* ###################################################################################################################### *)
IF FillerProcessCom.Command.RequestToCIP THEN// CIPInProgress THEN
	IF FillerProcessCom.Command.CurrentCIPStage = 112 OR FillerProcessCom.Command.CurrentCIPStage = 27 OR FillerProcessCom.Command.CurrentCIPStage = 29 OR
		 FillerProcessCom.Command.CurrentCIPStage = 23 OR FillerProcessCom.Command.CurrentCIPStage = 43 OR FillerProcessCom.Command.CurrentCIPStage = 54 OR
		  FillerProcessCom.Command.CurrentCIPStage = 55 OR FillerProcessCom.Command.CurrentCIPStage = 80 OR FillerProcessCom.Command.CurrentCIPStage = 71 OR
		   FillerProcessCom.Command.CurrentCIPStage = 74 OR FillerProcessCom.Command.CurrentCIPStage = 6 OR FillerProcessCom.Command.CurrentCIPStage = 9 OR
		    FillerProcessCom.Command.CurrentCIPStage = 11 OR FillerProcessCom.Command.CurrentCIPStage = 16 OR FillerProcessCom.Command.CurrentCIPStage = 57 OR
			 FillerProcessCom.Command.CurrentCIPStage = 60 OR FillerProcessCom.Command.CurrentCIPStage = 61 OR FillerProcessCom.Command.CurrentCIPStage = 62 OR
			  FillerProcessCom.Command.CurrentCIPStage = 63 OR FillerProcessCom.Command.CurrentCIPStage = 64 THEN
		CIP_BypassCleaning_stage:=TRUE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=FALSE;	
	ELSIF FillerProcessCom.Command.CurrentCIPStage = 31 OR FillerProcessCom.Command.CurrentCIPStage = 75 OR FillerProcessCom.Command.CurrentCIPStage = 7 OR
		 FillerProcessCom.Command.CurrentCIPStage = 66 THEN
		CIP_BypassCleaning_stage:=FALSE;
		IF FillerProcessCom.Command.TimeRemainingInCIP > FillerProcessCom.Command.TotalCIPStageTime/2 AND //5 sec delay for opening sprayballs
			FillerProcessCom.Command.TimeRemainingInCIP < FillerProcessCom.Command.TotalCIPStageTime-5 THEN
			CIP_TankCleaning_stage:=TRUE;
			CIP_NozzlesCleaning_stage:=FALSE;
		ELSIF FillerProcessCom.Command.TimeRemainingInCIP < FillerProcessCom.Command.TotalCIPStageTime/2 THEN
			CIP_TankCleaning_stage:=FALSE;
			CIP_NozzlesCleaning_stage:=TRUE;
		ELSE
			CIP_TankCleaning_stage:=FALSE;
			CIP_NozzlesCleaning_stage:=FALSE;
		END_IF
		CIP_Drain_Stage:=FALSE;
	ELSIF FillerProcessCom.Command.CurrentCIPStage = 58 OR FillerProcessCom.Command.CurrentCIPStage = 198 THEN
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=TRUE;
	ELSE
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=FALSE;	
	END_IF
ELSIF FillerProcessCom.Command.RequestToFlush THEN // FlushInProgress THEN
	IF FillerProcessCom.Command.CurrentFlushStage = 112 OR FillerProcessCom.Command.CurrentFlushStage = 27 OR FillerProcessCom.Command.CurrentFlushStage = 29 OR
		 FillerProcessCom.Command.CurrentFlushStage = 23 OR FillerProcessCom.Command.CurrentFlushStage = 43 OR FillerProcessCom.Command.CurrentFlushStage = 54 OR
		  FillerProcessCom.Command.CurrentFlushStage = 55 OR FillerProcessCom.Command.CurrentFlushStage = 80 OR FillerProcessCom.Command.CurrentFlushStage = 71 OR
		   FillerProcessCom.Command.CurrentFlushStage = 74 OR FillerProcessCom.Command.CurrentFlushStage = 6 OR FillerProcessCom.Command.CurrentFlushStage = 9 OR
		    FillerProcessCom.Command.CurrentFlushStage = 11 OR FillerProcessCom.Command.CurrentFlushStage = 16 OR FillerProcessCom.Command.CurrentFlushStage = 57 OR
			 FillerProcessCom.Command.CurrentFlushStage = 60 OR FillerProcessCom.Command.CurrentFlushStage = 61 OR FillerProcessCom.Command.CurrentFlushStage = 62 OR
			  FillerProcessCom.Command.CurrentFlushStage = 63 OR FillerProcessCom.Command.CurrentFlushStage = 64 THEN
		CIP_BypassCleaning_stage:=TRUE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=FALSE;	
	ELSIF FillerProcessCom.Command.CurrentFlushStage = 31 OR FillerProcessCom.Command.CurrentFlushStage = 75 OR FillerProcessCom.Command.CurrentFlushStage = 7 OR
		 FillerProcessCom.Command.CurrentFlushStage = 66 THEN
		CIP_BypassCleaning_stage:=FALSE;
		IF FillerProcessCom.Command.TimeRemainingFlushing > FillerProcessCom.Command.TotalFlushStageTime/2 AND //5 sec delay for opening sprayballs
			FillerProcessCom.Command.TimeRemainingFlushing < FillerProcessCom.Command.TotalFlushStageTime-5 THEN
			CIP_TankCleaning_stage:=TRUE;
			CIP_NozzlesCleaning_stage:=FALSE;
		ELSIF FillerProcessCom.Command.TimeRemainingFlushing < FillerProcessCom.Command.TotalFlushStageTime/2 THEN
			CIP_TankCleaning_stage:=FALSE;
			CIP_NozzlesCleaning_stage:=TRUE;
		ELSE
			CIP_TankCleaning_stage:=FALSE;
			CIP_NozzlesCleaning_stage:=FALSE;
		END_IF
		CIP_Drain_Stage:=FALSE;
	ELSIF FillerProcessCom.Command.CurrentFlushStage = 58 OR FillerProcessCom.Command.CurrentFlushStage = 198 THEN
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=TRUE;
	ELSE
		CIP_BypassCleaning_stage:=FALSE;
		CIP_TankCleaning_stage:=FALSE;
		CIP_NozzlesCleaning_stage:=FALSE;
		CIP_Drain_Stage:=FALSE;	
	END_IF
ELSE
	CIP_BypassCleaning_stage:=FALSE;
	CIP_TankCleaning_stage:=FALSE;
	CIP_NozzlesCleaning_stage:=FALSE;
	CIP_Drain_Stage:=FALSE;
END_IF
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
FillerProcessCom.Status.OilFlushInProgress:=CIP_Outputs.CIP_Ready_for_OilFlush;
FillerProcessCom.Status.OilFlushComplete:=CIP_Outputs.CIP_OilFlush_Completed;
FillerProcessCom.Status.OilFlush_Drain:=CIP_outputs.CIP_blow_request;
CIP_Inputs.CIP_OilFlushStarted:=FillerProcessCom.Command.OilFlushReadyToStart;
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
