__METADATA__
{
  "v3Meta": {
    "objectGuid": "de1fa1d4-c862-46fe-8af3-cec334c912ae",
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
PROGRAM MAN_TANK
VAR
	FTRIG_xPressureContinuousRelease: F_TRIG;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_TankPressure_OFF:= R403057.2;
(* ##################################################################################### *)
IF xMBRun_TankPressure_OFF AND (NOT xTank_Zn_PRACA) THEN
	xMB_TankPressure_OFF:= TRUE;
	machine.tankPressure.drive.stop ();
	machine.tankPressure.drive.releasePressure();
	(* *!!!!*) 
	xTANK_Send_MFILL_TankMinLevel:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
	R403057:= R403057 AND ( 2#1111_1111_1111_1011);
ELSIF xMBRun_TankPressure_OFF AND (xTank_Zn_PRACA) THEN
	R403057:= R403057 AND ( 2#1111_1111_1111_1011);
END_IF

IF xMB_TankPressure_OFF OR xPressureContinuousRelease THEN
	xAdjValvePressureControlBuffertank_SteringViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_SteringViaPLC:= TRUE;
	rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMax_AdjValvePressureControlBuffertank);
END_IF
FTRIG_xPressureContinuousRelease(CLK:=xPressureContinuousRelease);
IF FTRIG_xPressureContinuousRelease.Q THEN
	rSetPointPLC_AdjValvePressureControlBuffertank:= 0;
END_IF
IF xMB_TankPressure_OFF  AND (wPressureMeasureBuffertank_Bar < 10) THEN
	rSetPointPLC_AdjValvePressureControlBuffertank:= 0;
	xMB_TankPressure_OFF:= FALSE;	
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_FF_DrainValveBuffertank:= R403057.3;

xMB_FF_DrainValveBuffertank:= machine.tankEmpting.state.drain;
(* ##################################################################################### *)
IF xMBRun_FF_DrainValveBuffertank AND xMB_FF_DrainValveBuffertank THEN
	xMBRun_FF_DrainValveBuffertank:= FALSE;
	machine.vF_TankDrainValve.fastStop ();
	R403057:= R403057 AND ( 2#1111_1111_1111_0111);
END_IF
IF xMBRun_FF_DrainValveBuffertank AND (NOT xMB_FF_DrainValveBuffertank) THEN
	xMBRun_FF_DrainValveBuffertank:= FALSE;
	machine.vF_TankDrainValve.fastStart ();
	R403057:= R403057 AND ( 2#1111_1111_1111_0111);
END_IF
(* ###################################################################################################################### *)
xMBRun_FF_ProductFeedingBuffertank:= R403057.4;

xMB_FF_ProductFeedingBuffertank:= machine.tankVolume.state.outProductFeeding;
(* ##################################################################################### *)
IF xMBRun_FF_ProductFeedingBuffertank AND xMB_FF_ProductFeedingBuffertank THEN
	xMBRun_FF_ProductFeedingBuffertank:= FALSE;
	machine.tankVolume.drive.closeInputValve ();
	R403057:= R403057 AND ( 2#1111_1111_1110_1111);
END_IF
IF xMBRun_FF_ProductFeedingBuffertank AND (NOT xMB_FF_ProductFeedingBuffertank) THEN
	xMBRun_FF_ProductFeedingBuffertank:= FALSE;
	machine.tankVolume.drive.openInputValve ();
	R403057:= R403057 AND ( 2#1111_1111_1110_1111);
END_IF

(* ##################################################################################### *)
xMBRun_ProductFeedingBuffertank:= R403070.0;
xMBStop_ProductFeedingBuffertank:= R403071.0;
(* ##################################################################################### *)
(* Napelnianie zbiornika w trybie recznym *)
IF xMBRun_ProductFeedingBuffertank AND (NOT xTank_Zn_PRACA) THEN
	machine.tankVolume.drive.openInputValve ();
	//xZn_ProductFeedingBuffertank:= TRUE;
	R403070:= R403070 AND ( 2#1111_1111_1111_1110);
ELSIF xMBRun_ProductFeedingBuffertank AND xTank_Zn_PRACA THEN
	R403070:= R403070 AND ( 2#1111_1111_1111_1110);
END_IF
IF xMBStop_ProductFeedingBuffertank THEN
	machine.tankVolume.drive.closeInputValve ();
	//xZn_ProductFeedingBuffertank:= FALSE;
	R403071:= R403071 AND ( 2#1111_1111_1111_1110);
END_IF
(* ###################################################################################################################### *)
xMBRun_FF_AirpressureFeedingBuffertank:= R403057.5;

xMB_FF_AirpressureFeedingBuffertank:= xOut_AirpressureFeedingBuffertank;
(* ##################################################################################### *)
IF xMBRun_FF_AirpressureFeedingBuffertank AND xMB_FF_AirpressureFeedingBuffertank THEN
	xMBRun_FF_AirpressureFeedingBuffertank:= FALSE;
	xOut_AirpressureFeedingBuffertank:= FALSE;
	R403057:= R403057 AND ( 2#1111_1111_1101_1111);
END_IF
IF xMBRun_FF_AirpressureFeedingBuffertank AND (NOT xMB_FF_AirpressureFeedingBuffertank) THEN
	xMBRun_FF_AirpressureFeedingBuffertank:= FALSE;
	xOut_AirpressureFeedingBuffertank:= TRUE;
	R403057:= R403057 AND ( 2#1111_1111_1101_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AirpressureFeedingWaterpump:= R403055.1;
xMBStop_AirpressureFeedingWaterpump:= R403056.1;
(* ##################################################################################### *)
IF xMBRun_AirpressureFeedingWaterpump THEN
	xOut_AirpressureFeedingWaterpump:= TRUE;
	R403055:= R403055 AND ( 2#1111_1111_1111_1101);
END_IF
IF xMBStop_AirpressureFeedingWaterpump THEN
	xOut_AirpressureFeedingWaterpump:= FALSE;
	R403056:= R403056 AND ( 2#1111_1111_1111_1101);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AirpressureFeedingBuffertank:= R403055.5;
xMBStop_AirpressureFeedingBuffertank:= R403056.5;
(* ##################################################################################### *)
IF xMBRun_AirpressureFeedingBuffertank THEN
	xOut_AirpressureFeedingBuffertank:= TRUE;
	xMan_AirpressureFeedingBuffertank:=TRUE;
	R403055:= R403055 AND ( 2#1111_1111_1101_1111);
END_IF
IF xMBStop_AirpressureFeedingBuffertank THEN
	xOut_AirpressureFeedingBuffertank:= FALSE;
	xMan_AirpressureFeedingBuffertank:=FALSE;
	R403056:= R403056 AND ( 2#1111_1111_1101_1111);
END_IF

IF NOT machine.state.manualMode OR NOT machine.tankPressure.state.safety THEN
	xMan_AirpressureFeedingBuffertank:=FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
xMBRun_DrainValveBuffertank:= R403070.1;
xMBStop_DrainValveBuffertank:= R403071.1;

(* ##################################################################################### *)
IF xMBRun_DrainValveBuffertank THEN
	xMBRun_DrainValveBuffertank:= FALSE;
	IF (wPressureMeasureBuffertank_Bar < 10) AND (NOT xMB_TankPressure_OFF) THEN
		machine.vF_TankDrainValve.fastStart ();
	ELSE
		xMB_TankPressure_OFF:= TRUE;
		machine.tankPressure.drive.stop ();
		machine.tankPressure.drive.releasePressure();
	END_IF
	R403070:= R403070 AND ( 2#1111_1111_1111_1101);
END_IF
IF xMBStop_DrainValveBuffertank THEN
	machine.vF_TankDrainValve.fastStop ();
	R403071:= R403071 AND ( 2#1111_1111_1111_1101);
END_IF


(* ###################################################################################################################### *)
xMBRun_ManDrainValveBuffertank:= R403070.7;
xMBStop_ManDrainValveBuffertank:= R403071.7;

//xMB_ManDrainValveBuffertank:=  machine.drainManualValve.state.out;

(* ##################################################################################### *)



(* ###################################################################################################################### *)
xMBRun_SimEndBatch:= R403070.8;
xMBStop_SimEndBatch:= R403071.8;

(* ##################################################################################### *)
IF xMBRun_SimEndBatch THEN
	xMBRun_SimEndBatch:= FALSE;
	xMB_SimEndBatch:= TRUE;
	R403070:= R403070 AND ( 2#1111_1110_1111_1111);
END_IF
IF xMBStop_SimEndBatch THEN
	xMBStop_SimEndBatch:= FALSE;
	xMB_SimEndBatch:= FALSE;
	R403071:= R403071 AND ( 2#1111_1110_1111_1111);
END_IF


(* ###################################################################################################################### *)
xMBRun_ColectorDrainValve:= R403070.9;
xMBStop_ColectorDrainValve:= R403071.9;

xMB_ColectorDrainValve:=  machine.vJ1_colectorDrainValve.state.out;

(* ##################################################################################### *)
IF xMBRun_ColectorDrainValve THEN
	xMBRun_ColectorDrainValve:= FALSE;
	IF (wPressureMeasureBuffertank_Bar < 10) AND (NOT xMB_TankPressure_OFF) THEN
		machine.vJ1_colectorDrainValve.fastStart ();
	ELSE
		xMB_TankPressure_OFF:= TRUE;
		machine.tankPressure.drive.stop ();
		machine.tankPressure.drive.releasePressure();
	END_IF
	R403070:= R403070 AND ( 2#1111_1101_1111_1111);
END_IF
IF xMBStop_ColectorDrainValve THEN
	machine.vJ1_colectorDrainValve.fastStop ();
	xMBStop_ColectorDrainValve:= FALSE;
	R403071:= R403071 AND ( 2#1111_1101_1111_1111);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SafteyValveCleaning:= R403070.2;
xMBStop_SafteyValveCleaning:= R403071.2;

(* ##################################################################################### *)
IF xMBRun_SafteyValveCleaning THEN
	machine.vK_cleaningValve.fastStart ();
	R403070:= R403070 AND ( 2#1111_1111_1111_1011);
END_IF
IF xMBStop_SafteyValveCleaning THEN
	machine.vK_cleaningValve.fastStop ();
	R403071:= R403071 AND ( 2#1111_1111_1111_1011);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SanitationSproeibol:= R403070.5;
xMBStop_SanitationSproeibol:= R403071.5;

(* ##################################################################################### *)
IF xMBRun_SanitationSproeibol THEN
	machine.vH_sprayBollsValve.fastStart ();
	R403070:= R403070 AND ( 2#1111_1111_1101_1111);
END_IF
IF xMBStop_SanitationSproeibol THEN
	machine.vH_sprayBollsValve.fastStop ();
	R403071:= R403071 AND ( 2#1111_1111_1101_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_RefillPumpValve		:= R403076.1;
xMBStop_RefillPumpValve		:= R403077.1;

xMB_RefillPumpValve:= xOut_RefillingPump;
(* ##################################################################################### *)
IF xMBRun_RefillPumpValve THEN
	xMBRun_RefillPumpValve:= FALSE;
	xOut_RefillingPump:= TRUE;
	R403076:= R403076 AND ( 2#1111_1111_1111_1101);
END_IF
IF xMBStop_RefillPumpValve THEN
	xMBStop_RefillPumpValve:= FALSE;
	xOut_RefillingPump:= FALSE;
	R403077:= R403077 AND ( 2#1111_1111_1111_1101);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_WashingPearValve		:= R403076.2;
xMBStop_WashingPearValve	:= R403077.2;

xMB_WashingPearValve:= machine.vH_sprayBollsValve.state.out;
(* ##################################################################################### *)
IF xMBRun_WashingPearValve THEN
	xMBRun_WashingPearValve:= FALSE;
	machine.vH_sprayBollsValve.fastStart ();
	R403076:= R403076 AND ( 2#1111_1111_1111_1011);
END_IF
IF xMBStop_WashingPearValve THEN
	xMBStop_WashingPearValve:= FALSE;
	machine.vH_sprayBollsValve.fastStop ();
	R403077:= R403077 AND ( 2#1111_1111_1111_1011);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_PropCleaningValve	:= R403076.3;
xMBStop_PropCleaningValve	:= R403077.3;

xMB_PropCleaningValve:= machine.vK_cleaningValve.state.out;
(* ##################################################################################### *)
IF xMBRun_PropCleaningValve THEN
	xMBRun_PropCleaningValve:= FALSE;
	machine.vK_cleaningValve.fastStart ();
	R403076:= R403076 AND ( 2#1111_1111_1111_0111);
END_IF
IF xMBStop_PropCleaningValve THEN
	xMBStop_PropCleaningValve:= FALSE;
	machine.vK_cleaningValve.fastStop ();
	R403077:= R403077 AND ( 2#1111_1111_1111_0111);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
