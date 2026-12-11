__METADATA__
{
  "v3Meta": {
    "objectGuid": "090ee05c-cb1c-4cb9-8a64-f53e9b9adf16",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.param.fl1_workMode:= wMB_Filler1_Mode;
machine.param.fl2_workMode:= wMB_Filler2_Mode;

ETH_FL1ToFL2_fl1_FillingMode:= wMB_Filler1_Mode;
ETH_FL1ToFL2_fl2_FillingMode:= wMB_Filler2_Mode;
(* ############################################################################################################## *)
IF (wMB_Filler1_Mode = 0) THEN
	machine.param.fl1_production	:= TRUE;
	machine.param.fl1_cleaning		:= FALSE;
	machine.param.fl1_venting		:= FALSE;
	machine.param.fl1_stop			:= FALSE;
ELSIF (wMB_Filler1_Mode = 1) THEN
	machine.param.fl1_production	:= FALSE;
	machine.param.fl1_cleaning		:= TRUE;
	machine.param.fl1_venting		:= FALSE;
	machine.param.fl1_stop			:= FALSE;
ELSIF (wMB_Filler1_Mode = 2) THEN
	machine.param.fl1_production	:= FALSE;
	machine.param.fl1_cleaning		:= FALSE;
	machine.param.fl1_venting		:= TRUE;
	machine.param.fl1_stop			:= FALSE;
ELSIF (wMB_Filler1_Mode = 3) THEN
	machine.param.fl1_production	:= FALSE;
	machine.param.fl1_cleaning		:= FALSE;
	machine.param.fl1_venting		:= FALSE;
	machine.param.fl1_stop			:= TRUE;
ELSE
	machine.param.fl1_production	:= FALSE;
	machine.param.fl1_cleaning		:= FALSE;
	machine.param.fl1_venting		:= FALSE;
	machine.param.fl1_stop			:= TRUE;
END_IF

(* ############################################################################################################## *)
IF (wMB_Filler2_Mode = 0) THEN
	machine.param.fl2_production	:= TRUE;
	machine.param.fl2_cleaning		:= FALSE;
	machine.param.fl2_venting		:= FALSE;
	machine.param.fl2_stop			:= FALSE;
ELSIF (wMB_Filler2_Mode = 1) THEN
	machine.param.fl2_production	:= FALSE;
	machine.param.fl2_cleaning		:= TRUE;
	machine.param.fl2_venting		:= FALSE;
	machine.param.fl2_stop			:= FALSE;
ELSIF (wMB_Filler2_Mode = 2) THEN
	machine.param.fl2_production	:= FALSE;
	machine.param.fl2_cleaning		:= FALSE;
	machine.param.fl2_venting		:= TRUE;
	machine.param.fl2_stop			:= FALSE;
ELSIF (wMB_Filler2_Mode = 3) THEN
	machine.param.fl2_production	:= FALSE;
	machine.param.fl2_cleaning		:= FALSE;
	machine.param.fl2_venting		:= FALSE;
	machine.param.fl2_stop			:= TRUE;
ELSE
	machine.param.fl2_production	:= FALSE;
	machine.param.fl2_cleaning		:= FALSE;
	machine.param.fl2_venting		:= FALSE;
	machine.param.fl2_stop			:= TRUE;
END_IF

 
(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.config.safetySim				:= FALSE;
machine.config.festoEn					:= TRUE;
machine.config.burkertEn				:= TRUE;

machine.config.iNozzleNumbers			:= 32;//32;
machine.config.axisF1En					:= FALSE;
machine.config.axisP1En					:= TRUE;
machine.config.axisC1En					:= FALSE;
machine.config.axisN1En					:= TRUE;
machine.config.axisMB1En				:= FALSE;
machine.config.axisMB2En				:= FALSE;

machine.config.axisN1Home				:= TRUE;
machine.config.axisP1Home				:= TRUE;

(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.config.airCheckEn				:= TRUE;
machine.config.trayCheckEn				:= TRUE;
machine.config.nozzleBarierEn			:= TRUE;

(* ############################################################################################################## *)
machine.config.paxChangerEn				:= FALSE;

machine.config.fp60ModeEn				:= FALSE;
machine.config.mc12ModeEn				:= TRUE;

(* ############################################################################################################## *)
machine.config.packML					:= TRUE;

(* ############################################################################################################## *)
machine.config.xATVConveyorInput1		:= FALSE;
machine.config.xATVConveyorInput2		:= FALSE;
machine.config.xATVConveyorVerif		:= FALSE;
machine.config.xATVConveyorBack			:= FALSE;
machine.config.xATVPushMotor			:= FALSE;
machine.config.xATVPackagePutConveyor	:= FALSE;

machine.config.xATVConveyorLabeller		:= TRUE;
machine.config.xATVConveyorReject		:= TRUE;

machine.config.xATVInputTable			:= TRUE;
machine.config.xATVConveyorInput		:= TRUE;
machine.config.xATVrotatorVacumPump		:= TRUE;

(* ############################################################################################################## *)
machine.config.capperStart				:= FALSE;
machine.config.cdpStart					:= TRUE;
machine.config.capperStop				:= FALSE;
machine.config.cdpStop					:= TRUE;

machine.config.startFromCdp				:= TRUE;
machine.config.startFromCapper			:= TRUE;

machine.config.fp60Mode					:= FALSE;
machine.config.capperEn					:= FALSE;

machine.config.containerEn				:= FALSE;

machine.config.centerDownDuringHMove	:= FALSE;

	
(* ############################################################################################################## *)
(* ############################################################################################################## *)
