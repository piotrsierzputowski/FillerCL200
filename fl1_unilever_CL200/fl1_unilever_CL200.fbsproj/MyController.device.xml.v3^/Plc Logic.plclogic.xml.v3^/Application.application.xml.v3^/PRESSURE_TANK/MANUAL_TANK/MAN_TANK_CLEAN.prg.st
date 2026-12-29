__METADATA__
{
  "v3Meta": {
    "objectGuid": "57e9b307-ae3d-4d59-a730-0dec39f9a3ee",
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
PROGRAM MAN_TANK_CLEAN
(*
	Purpose     : Manual buffer tank product feeding sequence: relieves pressure, opens inlet or cleaning valve, stops at target volume or overpressure.
	Called from : POU_Tank_Main
*)
VAR
	
	distep_ManTank_ProductFeeding: DINT:= 0;
	rSetPointMAX_CLEAN_VolumeMeasureBuffertank_Target: REAL;
	TON_WaitForPumpStart: TON;
END_VAR
VAR_INPUT
	g_W_ValveMode: WORD;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Tank filling in manual mode *)
IF xMBRun_ProductFeedingBuffertank AND (NOT xTank_Flag_RUN) THEN
	xFlag_ProductFeedingBuffertank:= TRUE;
	g_W_ValveMode:= 30;
	wMBRun_BufferValves.0 := FALSE;
ELSIF xMBRun_ProductFeedingBuffertank AND xTank_Flag_RUN THEN
	wMBRun_BufferValves.0 := FALSE;
END_IF
IF xMBStop_ProductFeedingBuffertank THEN
	xFlag_ProductFeedingBuffertank:= FALSE;
	wMBStop_BufferValves.0 := FALSE;
END_IF

(* ###################################################################################################################### *)

(* ####################################################################### *)
(* ####################################################################### *)
CASE distep_ManTank_ProductFeeding OF

(* ###################################### *)
0:
IF xFlag_ProductFeedingBuffertank THEN
	distep_ManTank_ProductFeeding:= 10;	
END_IF

(* ###################################### *)
10:
IF (wPressureMeasureBuffertank_Bar > 10) THEN
	distep_ManTank_ProductFeeding:= 20;
ELSE
	distep_ManTank_ProductFeeding:= 200;
END_IF 

(* ###################################### *)
20:
xAdjValvePressureControlBuffertank_ControlViaHMI:= FALSE;
xAdjValvePressureControlBuffertank_ControlViaPLC:= TRUE;
rSetPointPLC_AdjValvePressureControlBuffertank:= INT_TO_REAL (iMax_AdjValvePressureControlBuffertank);
IF (wPressureMeasureBuffertank_Bar < 10) THEN
	rSetPointPLC_AdjValvePressureControlBuffertank:= 0;
	distep_ManTank_ProductFeeding:= 30;
ELSIF (NOT xFlag_ProductFeedingBuffertank) THEN
	rSetPointPLC_AdjValvePressureControlBuffertank:= 0;
	distep_ManTank_ProductFeeding:= 0;
END_IF

(* ###################################### *)
30:
distep_ManTank_ProductFeeding:= 200;


(* ###################################### *)
200:
CASE g_W_ValveMode OF
10:	
	machine.tankVolume.drive.openInputValve ();
	rSetPointMAX_CLEAN_VolumeMeasureBuffertank_Target:= rSetPointMAX_CLEAN_VolumeMeasureBuffertank*0.2;
20: 
	machine.vK_V9_cleaningValve.fastStart ();
	rSetPointMAX_CLEAN_VolumeMeasureBuffertank_Target:= rSetPointMAX_CLEAN_VolumeMeasureBuffertank;
30: 
	machine.tankVolume.drive.openInputValve ();
	rSetPointMAX_CLEAN_VolumeMeasureBuffertank_Target:= rSetPointMAX_CLEAN_VolumeMeasureBuffertank;
ELSE 
	machine.tankVolume.drive.openInputValve ();
	rSetPointMAX_CLEAN_VolumeMeasureBuffertank_Target:= rSetPointMAX_CLEAN_VolumeMeasureBuffertank;
END_CASE
distep_ManTank_ProductFeeding:= 210;

(* ###################################### *)
210:
TON_WaitForPumpStart(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForPumpStart.Q) THEN
	distep_ManTank_ProductFeeding:= 220;
END_IF

(* ###################################### *)
220:
TON_WaitForPumpStart(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_WaitForPumpStart.Q THEN
	distep_ManTank_ProductFeeding:= 230;
END_IF

(* ###################################### *)
230:
IF (rVolumeMeasureBuffertank_L > rSetPointMAX_CLEAN_VolumeMeasureBuffertank_Target)  THEN
	distep_ManTank_ProductFeeding:= 240;
ELSIF (NOT xFlag_ProductFeedingBuffertank) THEN
	distep_ManTank_ProductFeeding:= 240;
ELSIF (wPressureMeasureBuffertank_Bar > 100) THEN
	distep_ManTank_ProductFeeding:= 240;
END_IF

(* ###################################### *)
240:
machine.tankVolume.drive.closeInputValve ();
machine.vK_V9_cleaningValve.fastStop ();
xFlag_ProductFeedingBuffertank:= FALSE;
distep_ManTank_ProductFeeding:= 0;


END_CASE

(* ###################################################################################################################### *)
