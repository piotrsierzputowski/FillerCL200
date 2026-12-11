__METADATA__
{
  "v3Meta": {
    "objectGuid": "0b6f7c06-61ab-4962-be84-863268bb5079",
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
PROGRAM MOTIONS_DOSING
VAR
	distep_WorkDosing		: DINT:= 0;
	TON_DosingTime			: TON;
	ix 						: INT;
	
	oldFirstCarrier			: WORD;
	oldLastCarrier			: WORD;

END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
xMBRun_VentingRequest_Confirm	:= R40061.4;
xMBRun_VentingRequest_Skip		:= R40061.5;

(* ############################################################################################################## *)
xMBRun_FirstCylce_Ok	:= R40061.8;
xMBRun_FirstCylce_Pax	:= R40061.9;
xMBRun_FirstCylce_Skip	:= R40061.10;

xMBRun_FirstPush_Ok		:= R40061.11;
xMBRun_FirstPush_Skip	:= R40061.13;


(* ############################################################################################################## *)
IF xMBRun_VentingRequest_Confirm THEN
	xMBRun_VentingRequest_Confirm:= FALSE;
	xMBRun_VentingRequest_Skip:= FALSE;
	xMB_VentingRequest:= FALSE;	
	R40061:= R40061 AND ( 2#1111_1111_1100_1111);
END_IF

IF xMBRun_VentingRequest_Skip THEN
	xMBRun_VentingRequest_Confirm:= FALSE;
	xMBRun_VentingRequest_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1100_1111);
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
CASE distep_WorkDosing OF
	
(* ########################################### *)
0:
IF machine.state.active AND (NOT machine.state.globalAlarm) AND (NOT machine.state.stoping) THEN
	fillerMachine.fillerModule.drive.init ();
	distep_WorkDosing:= 10;	
END_IF


(* ########################################### *)
10:
IF machine.state.startDosing OR machine.state.endProductionTankCancel THEN
	distep_WorkDosing:= 30;
ELSIF (NOT machine.state.active) OR machine.state.globalAlarm THEN
	distep_WorkDosing:= 500;	
END_IF

(* ########################################### *)
20:
IF (NOT xMB_VentingRequest) THEN
	distep_WorkDosing:= 30;	
ELSIF ((NOT machine.state.active) AND (NOT machine.state.transparentMode) AND (NOT machine.state.paxChangingMode)) OR machine.state.stoping OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	//machine.center.fastStop ();
	xMBRun_FirstCylce_Ok:= FALSE;
	xMBRun_FirstCylce_Pax:= FALSE;
	xMBRun_FirstCylce_Skip:= FALSE;	
	xMBRun_VentingRequest_Confirm:= FALSE;
	xMBRun_VentingRequest_Skip:= FALSE;
	R40061:= R40061 AND ( 2#1111_1111_1100_1111);
	R40061:= R40061 AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= 500;	
END_IF

(* ########################################### *)
30:
IF machine.state.firstCycle THEN
	distep_WorkDosing:= 40;	
ELSE
	distep_WorkDosing:= 230;
END_IF


(* ########################################### *)
40:
IF machine.state.startDosing AND machine.state.readyForFilling THEN
	xMB_FirstCycle:= TRUE;
	distep_WorkDosing:= 50;
ELSIF ((NOT machine.state.active) AND (NOT machine.state.transparentMode) AND (NOT machine.state.paxChangingMode)) OR machine.state.stoping OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	//machine.center.fastStop ();
	xMBRun_FirstCylce_Ok:= FALSE;
	xMBRun_FirstCylce_Pax:= FALSE;
	xMBRun_FirstCylce_Skip:= FALSE;	
	R40061:= R40061 AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= 500;	
END_IF

(* ########################################### *)
(* ########################################### *)
50:
(* Oczekiwanie na decyzje *)
IF xMBRun_FirstCylce_Ok THEN
	xMBRun_FirstCylce_Ok:= FALSE;
	xMBRun_FirstCylce_Pax:= FALSE;
	xMBRun_FirstCylce_Skip:= FALSE;	
	R40061:= R40061 AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	IF (NOT machine.state.dosingStarted) THEN
		oldFirstCarrier:= ETH_PackMLToFl_FirstCarrierNr+1;
		oldLastCarrier:= ETH_PackMLToFl_LastCarrierNr+1;
	END_IF
	distep_WorkDosing:= 60;
ELSIF xMBRun_FirstCylce_Skip THEN
	xMBRun_FirstCylce_Ok:= FALSE;
	xMBRun_FirstCylce_Pax:= FALSE;
	xMBRun_FirstCylce_Skip:= FALSE;	
	R40061:= R40061 AND ( 2#1111_1000_1111_1111);
	machine.state.pushMoveBackDisable:= FALSE;
	xMB_FirstCycle:= FALSE;
	machine.center.fastStop ();
	distep_WorkDosing:= 260;
ELSIF ((NOT machine.state.active) AND (NOT machine.state.transparentMode) AND (NOT machine.state.paxChangingMode)) OR machine.state.stoping OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	//machine.center.fastStop ();
	xMBRun_FirstCylce_Ok:= FALSE;
	xMBRun_FirstCylce_Pax:= FALSE;
	xMBRun_FirstCylce_Skip:= FALSE;	
	R40061:= R40061 AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= 500;	
ELSIF (NOT machine.state.readyForFilling) THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	//machine.center.fastStop ();
	xMBRun_FirstCylce_Ok:= FALSE;
	xMBRun_FirstCylce_Pax:= FALSE;
	xMBRun_FirstCylce_Skip:= FALSE;	
	R40061:= R40061 AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= 500;		
END_IF

(* ########################################### *)
60:
distep_WorkDosing:= 230;

(* ########################################### *)
230:
IF (NOT machine.actOrderParam.trigEndBatch) AND (NOT machine.state.endProductionTankCancel) THEN
	IF (ETH_PackMLToFl_FirstCarrierNr <> oldFirstCarrier) AND (ETH_PackMLToFl_FirstCarrierNr > 0) AND
			(ETH_PackMLToFl_LastCarrierNr <> oldLastCarrier) AND (ETH_PackMLToFl_LastCarrierNr > 0) THEN
		fillerMachine.fillerModule.drive.start ();
		oldFirstCarrier:= ETH_PackMLToFl_FirstCarrierNr;
		oldLastCarrier:= ETH_PackMLToFl_LastCarrierNr;
		machine.state.dosingStarted:= FALSE;
		distep_WorkDosing:= 240;
	ELSE
		distep_WorkDosing:= 260;
	END_IF
ELSIF machine.state.endProductionTankCancel THEN
	distep_WorkDosing:= 260;
ELSIF (NOT machine.state.active) OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	distep_WorkDosing:= 500;	
END_IF


(* ########################################### *)
240:
IF machine.center.state.out OR machine.state.endProductionTankCancel THEN
	machine.state.pushMoveBackDisable:= FALSE;
END_IF

IF fillerMachine.fillerModule.state.nozzleOnDownPos THEN
	oldFirstCarrier:= ETH_PackMLToFl_FirstCarrierNr;
	oldLastCarrier:= ETH_PackMLToFl_LastCarrierNr;
	machine.state.dosingStarted:= TRUE;
END_IF

IF (NOT fillerMachine.fillerModule.state.runing) AND (NOT fillerMachine.fillerModule.state.done) AND (NOT machine.state.endProductionTankCancel) THEN
	fillerMachine.fillerModule.drive.start ();	
END_IF
IF fillerMachine.fillerModule.state.runing OR machine.state.endProductionTankCancel THEN
	machine.state.runningDosing:= TRUE;
	distep_WorkDosing:= 250;
ELSIF fillerMachine.fillerModule.state.done THEN
	distep_WorkDosing:= 250;
ELSIF (NOT machine.state.active) OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	distep_WorkDosing:= 500;	
END_IF

(* ########################################### *)
250:
IF machine.center.state.out OR machine.state.endProductionTankCancel THEN
	machine.state.pushMoveBackDisable:= FALSE;
END_IF

IF fillerMachine.fillerModule.state.nozzleOnDownPos THEN
	oldFirstCarrier:= ETH_PackMLToFl_FirstCarrierNr;
	oldLastCarrier:= ETH_PackMLToFl_LastCarrierNr;
	machine.state.dosingStarted:= TRUE;
END_IF

IF fillerMachine.fillerModule.state.done OR machine.state.endProductionTankCancel THEN
	//machine.fillerModule.drive.clrDone ();
	machine.state.firstCycle:= FALSE;
	distep_WorkDosing:= 260;	
ELSIF fillerMachine.fillerModule.state.error THEN
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	machine.state.startDosing:= FALSE;
	distep_WorkDosing:= 500;
(*ELSIF machine.state.globalAlarm THEN
	machine.fillerModule.drive.stop ();
	distep_WorkDosing:= 500;*)
ELSIF (NOT machine.state.initializationStatus) THEN
	fillerMachine.fillerModule.drive.stop ();
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	distep_WorkDosing:= 500;	
ELSIF machine.state.initializationRunning THEN
	fillerMachine.fillerModule.drive.stop ();
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	machine.state.startDosing:= FALSE;
	distep_WorkDosing:= 500;	
END_IF

(* ########################################### *)
260:
package.xPax:= TRUE;
IF fillerMachine.fillerModule.state.noDosing THEN
	machine.state.cycleCountAfterFinish:= machine.state.cycleCountAfterFinish + 1;
	package.xFilled:= FALSE;	
ELSE
	package.xFilled:= TRUE;
END_IF
package.xCapped:= FALSE;
package.xPackage:= TRUE;
distep_WorkDosing:= 270;

(* ########################################### *)
270:
machine.state.runningDosing:= FALSE;
machine.state.doneDosing:= TRUE;	
machine.state.startDosing:= FALSE;
distep_WorkDosing:= 280;

(* ################################################# *)
280:
distep_WorkDosing:= 10;






(* ########################################### *)
500:
fillerMachine.fillerModule.drive.init ();
distep_WorkDosing:= 510;

(* ########################################### *)
510:
package.xPax:= TRUE;
package.xFilled:= FALSE;
package.xCapped:= FALSE;
package.xPackage:= TRUE;
FOR ix:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.fillingPlate[ix]:= package;
END_FOR
distep_WorkDosing:= 520;

(* ########################################### *)
520:
IF (NOT machine.state.globalAlarm) THEN
	fillerMachine.fillerModule.drive.init ();
	xMBRun_FirstCylce_Ok:= FALSE;
	xMBRun_FirstCylce_Pax:= FALSE;
	xMBRun_FirstCylce_Skip:= FALSE;	
	R40061:= R40061 AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	
	distep_WorkDosing:= 0;	
END_IF



END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)

