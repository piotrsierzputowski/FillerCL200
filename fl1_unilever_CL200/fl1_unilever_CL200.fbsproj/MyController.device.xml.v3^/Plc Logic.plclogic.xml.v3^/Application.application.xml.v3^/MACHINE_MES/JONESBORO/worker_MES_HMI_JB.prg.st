__METADATA__
{
  "v3Meta": {
    "objectGuid": "7186fac5-5e56-4ed7-be93-d07da7fa0d23",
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
PROGRAM worker_MES_HMI_JB
VAR
	Refr_508: BIT_AS_WORD;
	xBool1: BOOL;
	xBool2: BOOL;
	

END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
wCurrentFlushStage:=DINT_TO_WORD(FillerProcessCom.Command.CurrentFlushStage);

diRelayTankSelectedProductLevel:= FillerProcessCom.Command.RelayTankSelectedProductLevel;
wRelayTankSelectedProductLevel_L:= DINT_TO_WORD (diRelayTankSelectedProductLevel);
wRelayTankSelectedProductLevel_H:= DINT_TO_WORD (diRelayTankSelectedProductLevel/16#FFFF);

diProductTransferRelayTank:= FillerProcessCom.Command.ProductTransferRelayTankSelected;
wProductTransferRelayTank_L:= DINT_TO_WORD (diProductTransferRelayTank);
wProductTransferRelayTank_H:= DINT_TO_WORD (diProductTransferRelayTank/16#FFFF);

diCurrentCIPStage:= FillerProcessCom.Command.CurrentCIPStage;
wCurrentCIPStage_L:= DINT_TO_WORD (diCurrentCIPStage);
wCurrentCIPStage_H:= DINT_TO_WORD (diCurrentCIPStage/16#FFFF);

diTimeRemainingInCIP:= FillerProcessCom.Command.TimeRemainingInCIP;
wTimeRemainingInCIP_L:= DINT_TO_WORD (diTimeRemainingInCIP);
wTimeRemainingInCIP_H:= DINT_TO_WORD (diTimeRemainingInCIP/16#FFFF);

diCIPDestination:= FillerProcessCom.Command.CIPDestination;
wCIPDestination_L:= DINT_TO_WORD (diCIPDestination);
wCIPDestination_H:= DINT_TO_WORD (diCIPDestination/16#FFFF);

diCIPProcessState:= FillerProcessCom.Command.CIPProcessState;
wCIPProcessState_L:= DINT_TO_WORD (diCIPProcessState);
wCIPProcessState_H:= DINT_TO_WORD (diCIPProcessState/16#FFFF);

diFlushingProcessState:= FillerProcessCom.Command.FlushingProcessState;
wFlushingProcessState_L:= DINT_TO_WORD (diFlushingProcessState);
wFlushingProcessState_H:= DINT_TO_WORD (diFlushingProcessState/16#FFFF);

diPiggingProcessState:= FillerProcessCom.Command.PiggingProcessState;
wPiggingProcessState_L:= DINT_TO_WORD (diPiggingProcessState);
wPiggingProcessState_H:= DINT_TO_WORD (diPiggingProcessState/16#FFFF);

diFeedPumpSpeed:= FillerProcessCom.Command.FeedPumpSpeed;
wFeedPumpSpeed_L:= DINT_TO_WORD (diFeedPumpSpeed);
wFeedPumpSpeed_H:= DINT_TO_WORD (diFeedPumpSpeed/16#FFFF);

diPigwWaterSideSelected:= FillerProcessCom.Command.PigwWaterSideSelected;
wPigwWaterSideSelected_L:= DINT_TO_WORD (diPigwWaterSideSelected);
wPigwWaterSideSelected_H:= DINT_TO_WORD (diPigwWaterSideSelected/16#FFFF);

diTimeRemainingFlushing:= FillerProcessCom.Command.TotalFlushStageTime- FillerProcessCom.Command.TimeRemainingFlushing;
wTimeRemainingFlushing_L:= DINT_TO_WORD (diTimeRemainingFlushing);
wTimeRemainingFlushing_H:= DINT_TO_WORD (diTimeRemainingFlushing/16#FFFF);

diTimeRemainingPigging:= FillerProcessCom.Command.TimeRemainingPigging;
wTimeRemainingPigging_L:= DINT_TO_WORD (diTimeRemainingPigging);
wTimeRemainingPigging_H:= DINT_TO_WORD (diTimeRemainingPigging/16#FFFF);

diDischargePressure:= FillerProcessCom.Command.DischargePressure;
wDischargePressure_L:= DINT_TO_WORD (diDischargePressure);
wDischargePressure_H:= DINT_TO_WORD (diDischargePressure/16#FFFF);

diFlushDestination:= FillerProcessCom.Command.FlushDestination;
wFlushDestination_L:= DINT_TO_WORD (diFlushDestination);
wFlushDestination_H:= DINT_TO_WORD (diFlushDestination/16#FFFF);

diProductCode:= FillerProcessCom.Command.ProductCodeTagRead;
wProductCode_L:= DINT_TO_WORD (diProductCode);
wProductCode_H:= DINT_TO_WORD (diProductCode/16#FFFF);

(* ############################################################ *)
(* 40018 *)
Refr_508(
	B00:= FillerProcessCom.Command.RequestToCIP, 
	B01:= FillerProcessCom.Command.RequestToFlush, 
	B02:= FillerProcessCom.Command.RequestToPig,  
	B03:= FillerProcessCom.Status.FillerReadyForFlush, 
	B04:= FillerProcessCom.Command.FeedPumpRun, 
	B05:= FillerProcessCom.Command.FeedPumpFault, 
	B06:= FillerProcessCom.Command.PurgeToToteFillerRequestAcknowledged, 
	B07:= FillerProcessCom.Status.RequestToPurgeToTote, 
	B08:= FillerProcessCom.Command.PigInProgress, 
	B09:= FALSE, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= FALSE, 
	B15:= FALSE, 
	W=> R40508);
