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
(*
	Purpose     : Handles HMI manual buffer tank commands: pressure release, drain valve and product feeding valve toggling.
	Called from : POU_Tank_Manual
*)
VAR
	FTRIG_xPressureContinuousRelease: F_TRIG;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_TankPressure_OFF:= wMBRun_TankOptions.2;
(* ##################################################################################### *)
IF xMBRun_TankPressure_OFF AND (NOT xTank_Flag_RUN) THEN
	xMB_TankPressure_OFF:= TRUE;
	machine.tankPressure.drive.stop ();
	machine.tankPressure.drive.releasePressure();
	(* *!!!!*) 
	xTANK_Send_MFILL_TankMinLevel:= FALSE;
	xMB_TankVolumeMin_EndCycleMode:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
	wMBRun_TankOptions.2 := FALSE;
ELSIF xMBRun_TankPressure_OFF AND (xTank_Flag_RUN) THEN
	wMBRun_TankOptions.2 := FALSE;
END_IF

IF xMB_TankPressure_OFF OR xPressureContinuousRelease THEN
	xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
	xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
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
xMBRun_FF_DrainValveBuffertank:= wMBRun_TankOptions.3;

xMB_FF_DrainValveBuffertank:= machine.tankEmptying.state.drain;
(* ##################################################################################### *)
IF xMBRun_FF_DrainValveBuffertank AND xMB_FF_DrainValveBuffertank THEN
	xMBRun_FF_DrainValveBuffertank:= FALSE;
	machine.vF_V4_TankDrainValve.fastStop ();
	wMBRun_TankOptions.3 := FALSE;
END_IF
IF xMBRun_FF_DrainValveBuffertank AND (NOT xMB_FF_DrainValveBuffertank) THEN
	xMBRun_FF_DrainValveBuffertank:= FALSE;
	machine.vF_V4_TankDrainValve.fastStart ();
	wMBRun_TankOptions.3 := FALSE;
END_IF
(* ###################################################################################################################### *)
xMBRun_FF_ProductFeedingBuffertank:= wMBRun_TankOptions.4;

xMB_FF_ProductFeedingBuffertank:= machine.tankVolume.state.outProductFeeding;
(* ##################################################################################### *)
IF xMBRun_FF_ProductFeedingBuffertank AND xMB_FF_ProductFeedingBuffertank THEN
	xMBRun_FF_ProductFeedingBuffertank:= FALSE;
	machine.tankVolume.drive.closeInputValve ();
	wMBRun_TankOptions.4 := FALSE;
END_IF
IF xMBRun_FF_ProductFeedingBuffertank AND (NOT xMB_FF_ProductFeedingBuffertank) THEN
	xMBRun_FF_ProductFeedingBuffertank:= FALSE;
	machine.tankVolume.drive.openInputValve ();
	wMBRun_TankOptions.4 := FALSE;
END_IF

(* ##################################################################################### *)
xMBRun_ProductFeedingBuffertank:= wMBRun_BufferValves.0;
xMBStop_ProductFeedingBuffertank:= wMBStop_BufferValves.0;
(* ##################################################################################### *)
(* Tank filling in manual mode *)
IF xMBRun_ProductFeedingBuffertank AND (NOT xTank_Flag_RUN) THEN
	machine.tankVolume.drive.openInputValve ();
	wMBRun_BufferValves.0 := FALSE;
ELSIF xMBRun_ProductFeedingBuffertank AND xTank_Flag_RUN THEN
	wMBRun_BufferValves.0 := FALSE;
END_IF
IF xMBStop_ProductFeedingBuffertank THEN
	machine.tankVolume.drive.closeInputValve ();
	wMBStop_BufferValves.0 := FALSE;
END_IF
(* ###################################################################################################################### *)
xMBRun_FF_U_V5_AirpressureFeedingBuffertank:= wMBRun_TankOptions.5;

xMB_FF_U_V5_AirpressureFeedingBuffertank:= machine.io.out.U_V5_AirpressureFeedingBuffertank;
(* ##################################################################################### *)
IF xMBRun_FF_U_V5_AirpressureFeedingBuffertank AND xMB_FF_U_V5_AirpressureFeedingBuffertank THEN
	xMBRun_FF_U_V5_AirpressureFeedingBuffertank:= FALSE;
	machine.io.out.U_V5_AirpressureFeedingBuffertank:= FALSE;
	wMBRun_TankOptions.5 := FALSE;
END_IF
IF xMBRun_FF_U_V5_AirpressureFeedingBuffertank AND (NOT xMB_FF_U_V5_AirpressureFeedingBuffertank) THEN
	xMBRun_FF_U_V5_AirpressureFeedingBuffertank:= FALSE;
	machine.io.out.U_V5_AirpressureFeedingBuffertank:= TRUE;
	wMBRun_TankOptions.5 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_AirpressureFeedingWaterpump:= wMBRun_TankManual.1;
xMBStop_AirpressureFeedingWaterpump:= wMBStop_TankManual.1;
(* ##################################################################################### *)
IF xMBRun_AirpressureFeedingWaterpump THEN
	machine.io.out.AirpressureFeedingWaterpump:= TRUE;
	wMBRun_TankManual.1 := FALSE;
END_IF
IF xMBStop_AirpressureFeedingWaterpump THEN
	machine.io.out.AirpressureFeedingWaterpump:= FALSE;
	wMBStop_TankManual.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_U_V5_AirpressureFeedingBuffertank:= wMBRun_TankManual.5;
xMBStop_U_V5_AirpressureFeedingBuffertank:= wMBStop_TankManual.5;
(* ##################################################################################### *)
IF xMBRun_U_V5_AirpressureFeedingBuffertank THEN
	machine.io.out.U_V5_AirpressureFeedingBuffertank:= TRUE;
	xMan_U_V5_AirpressureFeedingBuffertank:=TRUE;
	wMBRun_TankManual.5 := FALSE;
END_IF
IF xMBStop_U_V5_AirpressureFeedingBuffertank THEN
	machine.io.out.U_V5_AirpressureFeedingBuffertank:= FALSE;
	xMan_U_V5_AirpressureFeedingBuffertank:=FALSE;
	wMBStop_TankManual.5 := FALSE;
END_IF

IF NOT machine.state.manualMode OR NOT machine.tankPressure.state.safety THEN
	xMan_U_V5_AirpressureFeedingBuffertank:=FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
xMBRun_DrainValveBuffertank:= wMBRun_BufferValves.1;
xMBStop_DrainValveBuffertank:= wMBStop_BufferValves.1;

(* ##################################################################################### *)
IF xMBRun_DrainValveBuffertank THEN
	xMBRun_DrainValveBuffertank:= FALSE;
	IF (wPressureMeasureBuffertank_Bar < 10) AND (NOT xMB_TankPressure_OFF) THEN
		machine.vF_V4_TankDrainValve.fastStart ();
	ELSE
		xMB_TankPressure_OFF:= TRUE;
		machine.tankPressure.drive.stop ();
		machine.tankPressure.drive.releasePressure();
	END_IF
	wMBRun_BufferValves.1 := FALSE;
END_IF
IF xMBStop_DrainValveBuffertank THEN
	machine.vF_V4_TankDrainValve.fastStop ();
	wMBStop_BufferValves.1 := FALSE;
END_IF


(* ###################################################################################################################### *)
xMBRun_ManDrainValveBuffertank:= wMBRun_BufferValves.7;
xMBStop_ManDrainValveBuffertank:= wMBStop_BufferValves.7;

(* ##################################################################################### *)



(* ###################################################################################################################### *)
xMBRun_SimEndBatch:= wMBRun_BufferValves.8;
xMBStop_SimEndBatch:= wMBStop_BufferValves.8;

(* ##################################################################################### *)
IF xMBRun_SimEndBatch THEN
	xMBRun_SimEndBatch:= FALSE;
	xMB_SimEndBatch:= TRUE;
	wMBRun_BufferValves.8 := FALSE;
END_IF
IF xMBStop_SimEndBatch THEN
	xMBStop_SimEndBatch:= FALSE;
	xMB_SimEndBatch:= FALSE;
	wMBStop_BufferValves.8 := FALSE;
END_IF


(* ###################################################################################################################### *)
xMBRun_CollectorDrainValve_J1_V10:= wMBRun_BufferValves.9;
xMBStop_CollectorDrainValve_J1_V10:= wMBStop_BufferValves.9;

xMB_CollectorDrainValve_J1_V10:=  machine.vJ1_V10_collectorDrainValve.state.out;

(* ##################################################################################### *)
IF xMBRun_CollectorDrainValve_J1_V10 THEN
	xMBRun_CollectorDrainValve_J1_V10:= FALSE;
	IF (wPressureMeasureBuffertank_Bar < 10) AND (NOT xMB_TankPressure_OFF) THEN
		machine.vJ1_V10_collectorDrainValve.fastStart ();
	ELSE
		xMB_TankPressure_OFF:= TRUE;
		machine.tankPressure.drive.stop ();
		machine.tankPressure.drive.releasePressure();
	END_IF
	wMBRun_BufferValves.9 := FALSE;
END_IF
IF xMBStop_CollectorDrainValve_J1_V10 THEN
	machine.vJ1_V10_collectorDrainValve.fastStop ();
	xMBStop_CollectorDrainValve_J1_V10:= FALSE;
	wMBStop_BufferValves.9 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SafetyValveCleaning:= wMBRun_BufferValves.2;
xMBStop_SafetyValveCleaning:= wMBStop_BufferValves.2;

(* ##################################################################################### *)
IF xMBRun_SafetyValveCleaning THEN
	machine.vK_V9_cleaningValve.fastStart ();
	wMBRun_BufferValves.2 := FALSE;
END_IF
IF xMBStop_SafetyValveCleaning THEN
	machine.vK_V9_cleaningValve.fastStop ();
	wMBStop_BufferValves.2 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_RefillPumpValve		:= wMBRun_TankAuxValves.1;
xMBStop_RefillPumpValve		:= wMBStop_TankAuxValves.1;

xMB_RefillPumpValve:= machine.io.out.RefillingPump;
(* ##################################################################################### *)
IF xMBRun_RefillPumpValve THEN
	xMBRun_RefillPumpValve:= FALSE;
	machine.io.out.RefillingPump:= TRUE;
	wMBRun_TankAuxValves.1 := FALSE;
END_IF
IF xMBStop_RefillPumpValve THEN
	xMBStop_RefillPumpValve:= FALSE;
	machine.io.out.RefillingPump:= FALSE;
	wMBStop_TankAuxValves.1 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_PropCleaningValve	:= wMBRun_TankAuxValves.3;
xMBStop_PropCleaningValve	:= wMBStop_TankAuxValves.3;

xMB_PropCleaningValve:= machine.vK_V9_cleaningValve.state.out;
(* ##################################################################################### *)
IF xMBRun_PropCleaningValve THEN
	xMBRun_PropCleaningValve:= FALSE;
	machine.vK_V9_cleaningValve.fastStart ();
	wMBRun_TankAuxValves.3 := FALSE;
END_IF
IF xMBStop_PropCleaningValve THEN
	xMBStop_PropCleaningValve:= FALSE;
	machine.vK_V9_cleaningValve.fastStop ();
	wMBStop_TankAuxValves.3 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
