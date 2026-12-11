__METADATA__
{
  "v3Meta": {
    "objectGuid": "bdf26702-06ab-400c-a320-b9ede8b1ca16",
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
PROGRAM POU_Tank_Main
VAR
	distep_FeedingTank: DINT := 0;
	distep_FeedingTank1: DINT := 0;
	TON_DealyOffValve: TON;
	distep_FeedingTank2: DINT := 0;
	TON_DealyOffValve1: TON;
	
	F_TRIG_HH_TankLevSensor : F_TRIG;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.state.HH_TankLevSensor:= ETH_PDPToFl_HH_TankLevSensor;
(* ###################################################################################################################### *)
F_TRIG_HH_TankLevSensor (CLK:= machine.state.HH_TankLevSensor, Q=> );
IF F_TRIG_HH_TankLevSensor.Q THEN
	xMBErr_Tank_HHLevelSesnor:= TRUE;	
END_IF

IF machine.safetyStatus.globalReset AND (NOT machine.state.HH_TankLevSensor) THEN
	xMBErr_Tank_HHLevelSesnor:= TRUE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
IF (NOT machine.state.axisYhomed) OR (NOT machine.state.axisPhomed) THEN
	xMB_EmptyingTankAutoClean:= FALSE;
	xMB_PressureTankAutoClean:= FALSE;
	xMB_NozzlesAutoClean:= FALSE;
	xMB_AutoCleaning:= FALSE;
	xMB_AutoVentingStart:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


(* ###################################################################################################################### *)
CASE  distep_FeedingTank2 OF
	
0:
IF machine.productFeedingValve.state.out THEN
	xOut_ProductFeedingBuffertank:= TRUE;
	distep_FeedingTank2:= 10;
END_IF

10:
IF (machine.productFeedingValve.state.out) AND ((NOT xOut_ProductFeedingBuffertank)) THEN
	xOut_ProductFeedingBuffertank:= TRUE;
END_IF

IF (NOT machine.productFeedingValve.state.out)  THEN
	distep_FeedingTank2:= 20;	
END_IF


20:
TON_DealyOffValve1(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_DealyOffValve1.Q) THEN
	distep_FeedingTank2:= 30;	
END_IF

30:
//TON_DealyOffValve1(IN:= TRUE, PT:= T#15S, Q=> , ET=> );
TON_DealyOffValve1(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
//IF (NOT A10_FillerToPO_RequestLiquid) OR TON_DealyOffValve1.Q THEN
IF TON_DealyOffValve1.Q THEN	
	xOut_ProductFeedingBuffertank:= FALSE;
	distep_FeedingTank2:= 0;
END_IF

END_CASE
(* ###################################################################################################################### *)


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
WORK_TANK_DRIVES ();
worker_tank_valves ();
worker_tank_valves_AL_OP_RST ();
worker_tank_valves_sprayballs ();
worker_positioner_valves();
worker_ethip_params();

WORK_TANK_AUTO ();


//WORK_VOLUME_BUFFERTANK(START:= , DONE=> , ERR=> );
WORK_TANK_END_CYCLE ();

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
//WORK_AUTO_CLEAN_TANK_AND_NOZZLES ();
//WORK_AUTO_CLEAN_ONLY_TANK ();
MAN_TANK_CLEAN();

(* ###################################################################################################################### *)
worker_tank_emptying ();
worker_connection_cleaning ();
worker_nozzles_cleaning ();
worker_tank_cleaning ();
worker_blowing ();
worker_autoCleaning ();

worker_tank_oilFlush();

worker_nozzles_venting ();

worker_autoVenting ();

worker_tank_pressure ();
(* ###################################################################################################################### *)


IF (xMB_AutoCleaning OR xMB_AutoVentingStart OR xMB_EmptyingTankAutoClean) AND (NOT machine.state.globalAlarm) THEN 
	IF (NOT xIn_NozzlePresent[1]) THEN xMBErr_Nozzle01_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[2]) THEN xMBErr_Nozzle02_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[3]) THEN xMBErr_Nozzle03_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[4]) THEN xMBErr_Nozzle04_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[5]) THEN xMBErr_Nozzle05_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[6]) THEN xMBErr_Nozzle06_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[7]) THEN xMBErr_Nozzle07_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[8]) THEN xMBErr_Nozzle08_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[9]) THEN xMBErr_Nozzle09_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[10]) THEN xMBErr_Nozzle10_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[11]) THEN xMBErr_Nozzle11_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[12]) THEN xMBErr_Nozzle12_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[13]) THEN xMBErr_Nozzle13_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[14]) THEN xMBErr_Nozzle14_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[15]) THEN xMBErr_Nozzle15_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[16]) THEN xMBErr_Nozzle16_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[17]) THEN xMBErr_Nozzle17_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[18]) THEN xMBErr_Nozzle18_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[19]) THEN xMBErr_Nozzle19_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[20]) THEN xMBErr_Nozzle20_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[21]) THEN xMBErr_Nozzle21_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[22]) THEN xMBErr_Nozzle22_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[23]) THEN xMBErr_Nozzle23_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[24]) THEN xMBErr_Nozzle24_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[25]) THEN xMBErr_Nozzle25_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[26]) THEN xMBErr_Nozzle26_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[27]) THEN xMBErr_Nozzle27_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[28]) THEN xMBErr_Nozzle28_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[29]) THEN xMBErr_Nozzle29_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[30]) THEN xMBErr_Nozzle30_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[31]) THEN xMBErr_Nozzle31_Extended:= TRUE;	END_IF
	IF (NOT xIn_NozzlePresent[32]) THEN xMBErr_Nozzle32_Extended:= TRUE;	END_IF
END_IF
(* ###################################################################################################################### *)
