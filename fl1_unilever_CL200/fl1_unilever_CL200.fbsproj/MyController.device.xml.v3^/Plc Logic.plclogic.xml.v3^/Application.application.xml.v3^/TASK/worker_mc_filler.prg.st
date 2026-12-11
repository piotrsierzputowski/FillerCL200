__METADATA__
{
  "v3Meta": {
    "objectGuid": "dfcebdef-62d6-48a7-8b68-e2b85d326d94",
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
PROGRAM worker_mc_filler
VAR
	xNozzleSafetyPos : BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################## *)
ETH_FLToMC_Active		   	:= TRUE;

ETH_FLToMC_SDI_Out.ProductOk:= machine.state.fillerToMC_SDI_Out.ProductOk;

ETH_FLToMC_SDI_Out.Done[0]	:= machine.filler_data_station.StationOut.Done[0];
ETH_FLToMC_SDI_Out.Done[1]	:= machine.filler_data_station.StationOut.Done[1];
ETH_FLToMC_SDI_Out.Done[2]	:= machine.filler_data_station.StationOut.Done[2];

ETH_FLToMC_SDI_Out.xSafeToMoveCarriers:=  xIn_CentrOpenSensor AND xNozzleSafetyPos;//xIn_CentrOpenSensor 

IF fl_production THEN
	IF N1_Axis.Axis.lrPosition <= (fillerMachine.fillerModule.param.NozzlesPos_Wait + 10) OR 
		(machine.packML_u2.state.workMode.cleaning AND machine.state.nozzleH_CleaningPos) THEN
		xNozzleSafetyPos:= TRUE;
	ELSE
		xNozzleSafetyPos:= FALSE;
	END_IF
ELSE
	IF machine.state.nozzleH_CleaningPos THEN
		xNozzleSafetyPos:= TRUE;
	ELSE
		xNozzleSafetyPos:= FALSE;
	END_IF	
END_IF


(* ######################################################################################################################### *)
(* ######################################################################################################################### *)
machine.watchdog_FL.param.timeout:=5*1000;
machine.watchdog_FL.param.watchdog_type:=2;
machine.watchdog_FL.param.watchdog_bool:=ETH_FL2ToFL1.watchdog;
machine.watchdog_FL.param.watchdog_cnt:=ETH_FL2ToFL1_Cnt;
machine.watchdog_FL(
	param:=machine.watchdog_FL.param);
	
IF	machine.watchdog_FL.state.error THEN
	xMBErr_CommErrorFL1:=TRUE;
END_IF

(* ######################################################################################################################### *)
machine.watchdog_PDP.param.timeout:=5*1000;
machine.watchdog_PDP.param.watchdog_type:=1;
machine.watchdog_PDP.param.watchdog_bool:=ETH_PDPToFL1.watchdog;
machine.watchdog_PDP(
	param:=machine.watchdog_PDP.param);

IF	machine.watchdog_PDP.state.error THEN
	xMBErr_CommErrorPDP:=TRUE;
END_IF
	
(* ######################################################################################################################### *)
machine.watchdog_MC.param.timeout:=5*1000;
machine.watchdog_MC.param.watchdog_type:=1;
machine.watchdog_MC.param.watchdog_bool:=ETH_MCToFl.watchdog;
machine.watchdog_MC(
	param:=machine.watchdog_MC.param);

IF	machine.watchdog_MC.state.error THEN
	xMBErr_CommErrorMC:=TRUE;
END_IF
	
(* ######################################################################################################################### *)
(*
machine.watchdog_CAP1.param.timeout:=5*1000;
machine.watchdog_CAP1.param.watchdog_type:=1;
machine.watchdog_CAP1.param.watchdog_bool:=ETH_MCToFL1.watchdog;
machine.watchdog_CAP1(
	param:=machine.watchdog_CAP1.param);

IF	machine.watchdog_CAP1.state.error THEN
	xMBErr_CommErrorCAP1:= TRUE;
END_IF
*)

(* ######################################################################################################################### *)
//xMBPar_fillerMCSimulation	:= R40490.0;
//xMBPar_fillerMCInterface	:= R40490.1;
xMBRun_fillerMCSimulation			:= R40053.8;
xMBStop_fillerMCSimulation			:= R40054.8;

IF xMBRun_fillerMCSimulation THEN
	xMBRun_fillerMCSimulation:= FALSE;
	machine.state.pickPlaceMCInterface:= FALSE;
	machine.state.pickPlaceMCSimulation:= TRUE;	
	R40053:= R40053 AND ( 2#1111_1110_1111_1111);
END_IF

IF xMBStop_fillerMCSimulation THEN
	xMBStop_fillerMCSimulation:= FALSE;
	machine.state.pickPlaceMCSimulation:= FALSE;	
	machine.state.pickPlaceMCInterface:= FALSE;
	R40054:= R40054 AND ( 2#1111_1110_1111_1111);
END_IF

(* ######################################################################################################################### *)
xMBRun_fillerMCInterface			:= R40053.9;
xMBStop_fillerMCInterface			:= R40054.9;

IF xMBRun_fillerMCInterface THEN
	xMBRun_fillerMCInterface:= FALSE;
	machine.state.pickPlaceMCSimulation:= FALSE;
	machine.state.pickPlaceMCInterface:= TRUE;
	R40053:= R40053 AND ( 2#1111_1101_1111_1111);
END_IF

IF xMBStop_fillerMCInterface THEN
	xMBStop_fillerMCInterface:= FALSE;
	machine.state.pickPlaceMCSimulation:= FALSE;	
	machine.state.pickPlaceMCInterface:= FALSE;
	R40054:= R40054 AND ( 2#1111_1101_1111_1111);
END_IF

(* ######################################################################################################################### *)
(* ######################################################################################################################### *)
ETH_FLToMC_fillerMCSimulation	:= machine.state.pickPlaceMCSimulation;
ETH_FLToMC_fillerMCInterface	:= machine.state.pickPlaceMCInterface;

(* ######################################################################################################################### *)
(*
machine.filler_station.param.xStation			:= 1;
machine.filler_station.param.udiStationNumber	:= 5;
machine.filler_station.param.faster				:= TRUE;

machine.filler_station.drive(
	active:= machine.state.active OR (machine.state.pickPlaceMCInterface AND xMBSt_FillerDemoMode),
	dosing:= machine.state.pickPlaceMCInterface, 
	param:= machine.filler_station.param, 
	state=> machine.filler_station.state, 
	stationDataInterface:= machine.filler_data_station,
	readyForPlace:= machine.state.readyForPickPlace, 
	placeRuning:= machine.state.pickPlaceRuning, 
	placeDone:= machine.state.pickPlaceDone, 
	safePlaceZone:= machine.state.safePickPlaceZone,
	center:= machine.center
	);
*)
	
(* ######################################################################################################################### *)
machine.filler_station1.param.xStation			:= 1;
machine.filler_station1.param.udiStationNumber	:= 5;
machine.filler_station1.param.faster			:= TRUE;

machine.filler_station1.drive(
	active:= machine.state.active OR (machine.state.pickPlaceMCInterface AND xMBSt_FillerDemoMode) OR machine.state.stoping, 
	fillerON:= machine.state.pickPlaceMCInterface,
	alarm:= machine.state.globalAlarm,
 	dosingStart:= fillerMachine.fillerModule.state.dosingRun,
	nozzleOnDownPos:= fillerMachine.fillerModule.state.nozzleOnDownPos,
	param:= machine.filler_station1.param,
	state=> machine.filler_station1.state, 
	stationDataInterface:= machine.filler_data_station, 
	readyForFilling:= machine.state.readyForFilling, 
	startFilling:= machine.state.startFilling, 
	endFilling:= machine.state.endFilling, 
	safePlaceZone:= machine.state.safePickPlaceZone, 
	center:= machine.center
);

	
	
	
//robi[1].state.gripperClosed:= machine.robi1_station.state.gripperClosed;	
	
(* ######################################################################################################################### *)
machine.filler_mcSim.param.placeMCSimulation	:= machine.state.pickPlaceMCSimulation;
machine.filler_mcSim.param.placeMCInterface	:= machine.state.pickPlaceMCInterface;

machine.filler_mcSim.drive(
	run:= machine.state.active OR (machine.state.pickPlaceMCInterface AND xMBSt_FillerDemoMode),
 	mc_SDI_In:= ETH_MCToFl_SDI_In,
	param:= machine.filler_mcSim.param, 
	dataInterface:= machine.filler_data_station, 
	readyForPlace:= machine.state.readyForPickPlace, 
	placeRuning:= machine.state.pickPlaceRuning, 
	placeDone:= machine.state.pickPlaceDone, 
	safePlaceZone:= machine.state.pickPlaceDone,
	state=>  machine.filler_mcSim.state);

	
(* ######################################################################################################################### *)
