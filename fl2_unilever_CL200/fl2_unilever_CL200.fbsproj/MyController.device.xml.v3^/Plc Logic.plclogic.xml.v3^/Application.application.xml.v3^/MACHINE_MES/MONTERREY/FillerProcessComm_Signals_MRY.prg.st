__METADATA__
{
  "v3Meta": {
    "objectGuid": "0d61237a-3709-427f-84c0-30ec84221e7d",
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
PROGRAM FillerProcessComm_Signals_MRY
VAR
	distep_Monterey_process	: DINT;

	production_ID		:STRING(64);	
	production_ORDER	:STRING(64);

END_VAR
__IMPLEMENTATION__
(*Praca z pominieciem MES*)
xMBParam_WorkWithoutMES:=R40416.4;

(*Relay tank selection*)
IF ((machine.param.fl2_workMode = 0) OR (machine.param.fl2_workMode = 2)) THEN
	IF (wMB_RelayTank = 0) THEN
		FLL_1_TO_TKR.FM_RELAY_SELECTION := 1;
	ELSIF (wMB_RelayTank = 1) THEN
		FLL_1_TO_TKR.FM_RELAY_SELECTION := 2;
	ELSIF (wMB_RelayTank = 2) THEN
		FLL_1_TO_TKR.FM_RELAY_SELECTION := 4; (*4 is for portable tank in filler 2*)
	END_IF	
ELSE
	FLL_1_TO_TKR.FM_RELAY_SELECTION := 0;
END_IF
FLL_1_TO_TKR.FM_FILLER_OBJECT := 2;

IF machine.packML_u2.state.workMode.auto OR machine.packML_u2.state.workMode.venting THEN
	FLL_1_TO_TKR.FM_MODE := 1;
ELSIF machine.packML_u2.state.workMode.cleaning THEN
	FLL_1_TO_TKR.FM_MODE := 2;
END_IF

production_ID		:=TKR_TO_FLL_1.RT_PRODUCT_ID;	
production_ORDER	:=TKR_TO_FLL_1.RT_PRODUCTION_ORDER;


CASE distep_Monterey_process OF
	
	0:
		IF machine.tankVolume.state.running THEN

			distep_Monterey_process := 5;
		END_IF
		
(* ############################################################################################################## *)
	5:		
		FLL_1_TO_TKR.FM_WORK_WITHOUT_MES:=FALSE;
		FLL_1_TO_TKR.FM_LEVEL_LOW_ALARM:=FALSE;
		FLL_1_TO_TKR.FM_LEVEL_HIGH_ALARM:=FALSE;
		FLL_1_TO_TKR.FM_PRODUCT_REQUEST:=FALSE;
		FLL_1_TO_TKR.FM_SUPPLY_REQUEST:=FALSE;
		FLL_1_TO_TKR.FM_PUMP_SPEED := 0;
		IF machine.tankVolume.state.running AND TKR_TO_FLL_1.RT_TANK_1_READY AND NOT TKR_TO_FLL_1.RT_TANK_COMPLETION THEN
			
			distep_Monterey_process := 10;
		ELSIF NOT machine.tankVolume.state.running THEN
			distep_Monterey_process := 0;
		END_IF
	
(* ############################################################################################################## *)
	10:
		FLL_1_TO_TKR.FM_PRODUCT_REQUEST:=TRUE;
		FLL_1_TO_TKR.FM_PUMP_SPEED := wMB_RELAY_TANK_SPEED_HIGH;
		FLL_1_TO_TKR.FM_WORK_WITHOUT_MES:=xMBParam_WorkWithoutMES;
		
		IF TKR_TO_FLL_1.RT_ROUTE_OK  THEN
			
			distep_Monterey_process := 20;
		ELSIF NOT machine.tankVolume.state.running THEN
			
			distep_Monterey_process := 100;
		end_if
	

(* ############################################################################################################## *)
	20:
		FLL_1_TO_TKR.FM_WORK_WITHOUT_MES:=FALSE;
		IF TKR_TO_FLL_1.RT_TANK_1_READY THEN
			FLL_1_TO_TKR.FM_PRODUCT_REQUEST:=TRUE;
			FLL_1_TO_TKR.FM_LEVEL_HIGH_ALARM:=FALSE;
			FLL_1_TO_TKR.FM_SUPPLY_REQUEST:=machine.tankVolume.state.outProductFeeding;	
			FLL_1_TO_TKR.FM_LEVEL_LOW_ALARM:=machine.tankVolume.state.outProductFeeding;
			FLL_1_TO_TKR.FM_PUMP_SPEED := wMB_RELAY_TANK_SPEED_HIGH;
		END_IF
		
		IF 	TKR_TO_FLL_1.RT_PUMP_RUNNING AND TKR_TO_FLL_1.RT_PUMP_SPEED>=wMB_RELAY_TANK_SPEED_LOW THEN
			
			distep_Monterey_process := 30;
		
		ELSIF NOT machine.tankVolume.state.running OR TKR_TO_FLL_1.RT_TANK_COMPLETION THEN
			
			distep_Monterey_process := 100;
		end_if
(* ############################################################################################################## *)
	30:
		machine.vA_MainInletValve.fastStart();
		IF machine.vA_MainInletValve.state.outOK THEN
			distep_Monterey_process := 40;
		ELSIF machine.vA_MainInletValve.state.outErr THEN
			machine.tankVolume.drive.stopRefill();
			distep_Monterey_process := 100;
		ELSIF NOT machine.tankVolume.state.running THEN
			distep_Monterey_process := 100;
		end_if
(* ############################################################################################################## *)	
	
	40:	
		
		IF NOT machine.tankVolume.state.outProductFeeding THEN
			distep_Monterey_process := 50;
		ELSIF NOT machine.tankVolume.state.running OR TKR_TO_FLL_1.RT_TANK_COMPLETION THEN
			distep_Monterey_process := 100;
		end_if
	
		
(* ############################################################################################################## *)	
	
	50:	
		FLL_1_TO_TKR.FM_PUMP_SPEED := wMB_RELAY_TANK_SPEED_LOW; (*zwalnianie predkości pompy aby ograniczyć ciśnienie za zaworem A*)
		IF TKR_TO_FLL_1.RT_PUMP_SPEED<=wMB_RELAY_TANK_SPEED_LOW THEN
			machine.vA_MainInletValve.fastStop();
			FLL_1_TO_TKR.FM_LEVEL_HIGH_ALARM:=TRUE;
		END_IF
		IF NOT	TKR_TO_FLL_1.RT_PUMP_RUNNING AND machine.vA_MainInletValve.state.inOK THEN
			
			distep_Monterey_process := 20;
		
		ELSIF NOT machine.tankVolume.state.running OR TKR_TO_FLL_1.RT_TANK_COMPLETION THEN
			
			distep_Monterey_process := 100;
		end_if
	
	
	
(* ############################################################################################################## *)
	
	100:
		FLL_1_TO_TKR.FM_LEVEL_LOW_ALARM:=FALSE;
		FLL_1_TO_TKR.FM_LEVEL_HIGH_ALARM:=FALSE;
		FLL_1_TO_TKR.FM_PRODUCT_REQUEST:=FALSE;
		FLL_1_TO_TKR.FM_SUPPLY_REQUEST:=FALSE;
		FLL_1_TO_TKR.FM_PUMP_SPEED :=0;
		machine.vA_MainInletValve.fastStop();
		IF NOT TKR_TO_FLL_1.RT_PUMP_RUNNING AND NOT  TKR_TO_FLL_1.RT_ROUTE_OK THEN
				
				distep_Monterey_process := 200;
		END_IF
(* ############################################################################################################## *)	
	200:		
		distep_Monterey_process := 0;
			
END_CASE





//VALVES//
(* ###################################################################################################################### *)
xMBRun_SyncsDrain_6A		:= R403070.10;
xMBStop_SyncsDrain_6A		:= R403071.10;

xMB_SyncsDrain_6A:= 	CIP_TKR_TO_FLL_1.RT_DRAIN_ROUTE_OPENED;
(* ##################################################################################### *)
IF xMBRun_SyncsDrain_6A  AND NOT CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING THEN
	xMBRun_SyncsDrain_6A:= FALSE;
	CIP_FLL_1_TO_TKR.FM_DRAIN_REQUEST:=TRUE;
	R403070:= R403070 AND ( 2#1111_1011_1111_1111);
END_IF
IF xMBStop_SyncsDrain_6A THEN
	xMBStop_SyncsDrain_6A:= FALSE;
	CIP_FLL_1_TO_TKR.FM_DRAIN_REQUEST:=FALSE;
	R403071:= R403071 AND ( 2#1111_1011_1111_1111);
END_IF

(* ###################################################################################################################### *)








(*
(*Relay tank selection*)
IF ((machine.param.fl2_workMode = 0) OR (machine.param.fl2_workMode = 2)) THEN
	IF (wMB_RelayTank = 0) THEN
		FLL_2_TO_TKR.FM_RELAY_SELECTION := 1;
	ELSIF (wMB_RelayTank = 1) THEN
		FLL_2_TO_TKR.FM_RELAY_SELECTION := 2;
	END_IF	
ELSE
	FLL_2_TO_TKR.FM_RELAY_SELECTION := 0;
END_IF

FLL_2_TO_TKR.FM_SUPPLY_REQUEST := (machine.tankVolume.state.outProductFeeding AND
								machine.vA_MainInletValve.state.out AND machine.vA_MainInletValve.state.outOK AND
								NOT machine.tankVolume.state.errHighHigh) AND machine.tankVolume.state.running AND
								(NOT FLL_2_TO_TKR.FM_LEVEL_HIGH_ALARM AND machine.safetyStatus.fillerRDY) AND
								machine.packML_u2.state.workState.execute;

FLL_2_TO_TKR.FM_PRODUCT_REQUEST := (machine.tankVolume.state.outProductFeeding AND
								machine.vA_MainInletValve.state.out AND machine.vA_MainInletValve.state.outOK) AND
								machine.tankVolume.state.running AND
								(NOT FLL_2_TO_TKR.FM_LEVEL_HIGH_ALARM AND machine.safetyStatus.fillerRDY) AND
								machine.packML_u2.state.workState.execute;
								
FLL_2_TO_TKR.FM_LEVEL_HIGH_ALARM := machine.tankVolume.state.errHighHigh;
FLL_2_TO_TKR.FM_LEVEL_LOW_ALARM := machine.tankVolume.state.tankLowLevel;
FLL_2_TO_TKR.FM_FILLER_OBJECT := 2;
IF machine.packML_u2.state.workMode.auto THEN
	FLL_2_TO_TKR.FM_MODE := 1;
ELSIF machine.packML_u2.state.workMode.cleaning THEN
	FLL_2_TO_TKR.FM_MODE := 2;
END_IF

IF (FLL_2_TO_TKR.FM_SUPPLY_REQUEST AND FLL_2_TO_TKR.FM_PRODUCT_REQUEST) AND NOT FLL_2_TO_TKR.FM_LEVEL_HIGH_ALARM THEN
	IF (machine.tankVolume.drive.state.tankActlevel < machine.tankVolume.param.setPointMIN) AND TKR_TO_FLL_2.RT_ROUTE_OK THEN
		FLL_2_TO_TKR.FM_PUMP_SPEED := wMB_RELAY_TANK_SPEED_HIGH;
	ELSE
		FLL_2_TO_TKR.FM_PUMP_SPEED := 0;
	END_IF
	IF ((machine.tankVolume.drive.state.tankActlevel > machine.tankVolume.param.setPointMAX) OR (machine.tankVolume.drive.state.tankActlevel > rSetPointHighMAX_VolumeMeasureBuffertank) AND
		TKR_TO_FLL_2.RT_ROUTE_OK) THEN
		FLL_2_TO_TKR.FM_PUMP_SPEED := wMB_RELAY_TANK_SPEED_LOW;
	ELSE
		FLL_2_TO_TKR.FM_PUMP_SPEED := 0;
	END_IF
ELSE
	FLL_2_TO_TKR.FM_PUMP_SPEED := 0;
END_IF
*)
(* ################ CIP SIGNALS ################### *)
(* ################ CIP INPUTS ################### *)
(*
FillerProcessCom.Command.CIPDestination := 2;

CIP_Inputs.CIP_Ready:=CIP_TKR_TO_FLL_2.RT_CIP_READY;

CIP_Inputs.CIP_Purge_ready := CIP_TKR_TO_FLL_2.RT_READY_TO_PURGE;
CIP_Inputs.CIP_running:= CIP_TKR_TO_FLL_2.RT_CIP_RUNNING;
CIP_Inputs.CIP_Return_pump_running:=CIP_TKR_TO_FLL_2.RT_CIP_RETURN_PUMP_RUNNING;
CIP_Inputs.CIP_Route_ok:=CIP_TKR_TO_FLL_2.RT_ROUTE_OK;

CIP_Inputs.CIP_total_time:=CIP_TKR_TO_FLL_2.RT_TOTAL_TIME;
CIP_Inputs.CIP_remaining_time_stage:=CIP_TKR_TO_FLL_2.RT_TOTAL_TIME-CIP_TKR_TO_FLL_2.RT_CURRENT_TIME;

IF CIP_Inputs.CIP_remaining_time_stage=0 THEN
	CIP_Inputs.CIP_End:=TRUE;
ELSIF NOT machine.nozzlesCleaning.state.running THEN
	CIP_Inputs.CIP_End:=FALSE;
END_IF

FillerProcessCom.Command.CIPWash_Bypass:=30;//30% of total time - temporary set fixed value - to be changed or moved to HMI
FillerProcessCom.Command.CIPWash_Sprayballs:=40;//40% of total time - temporary set fixed value - to be changed or moved to HMI

IF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage < DINT_TO_REAL(CIP_Inputs.CIP_total_time)*DINT_TO_REAL(FillerProcessCom.Command.CIPWash_Bypass+FillerProcessCom.Command.CIPWash_Sprayballs)/100 THEN
	CIP_Inputs.CIP_BypassStage := FALSE;
	CIP_Inputs.CIP_TankStage := FALSE;
	CIP_Inputs.CIP_NozzlesStage := TRUE;
ELSIF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage < DINT_TO_REAL(CIP_Inputs.CIP_total_time)*DINT_TO_REAL(FillerProcessCom.Command.CIPWash_Bypass)/100 THEN
	CIP_Inputs.CIP_BypassStage := FALSE;
	CIP_Inputs.CIP_TankStage := TRUE;
	CIP_Inputs.CIP_NozzlesStage := FALSE;
ELSIF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage < DINT_TO_REAL(CIP_Inputs.CIP_total_time) THEN
	CIP_Inputs.CIP_BypassStage := TRUE;
	CIP_Inputs.CIP_TankStage := FALSE;
	CIP_Inputs.CIP_NozzlesStage := FALSE;
ELSE
	CIP_Inputs.CIP_BypassStage := TRUE;
	CIP_Inputs.CIP_TankStage := FALSE;
	CIP_Inputs.CIP_NozzlesStage := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ################ CIP OUTPUTS ################### *)

CIP_FLL_2_TO_TKR.FM_CIP_REQUEST:= CIP_Outputs.CIP_ready;
CIP_FLL_2_TO_TKR.FM_PURGE_REQUEST:= CIP_Outputs.CIP_purge_request;
CIP_FLL_2_TO_TKR.FM_DRAIN_REQUEST:= CIP_Outputs.CIP_open_drain;
CIP_FLL_2_TO_TKR.FM_RETURN_REQUEST;
CIP_FLL_2_TO_TKR.FM_SUPPLY_REQUEST;
CIP_FLL_2_TO_TKR.FM_DRAIN_IBC_WAY:=CIP_Outputs.CIP_purge_request; // No other option to purge - only drain/IBC
CIP_FLL_2_TO_TKR.FM_FILLER_OBJECT:=1;

IF machine.packML_u2.state.workMode.auto THEN
	CIP_FLL_2_TO_TKR.FM_MODE := 1;
ELSIF machine.packML_u2.state.workMode.cleaning THEN
	CIP_FLL_2_TO_TKR.FM_MODE := 2;
END_IF
*)
