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
(*
	Purpose     : Sequences each dosing cycle: first-cycle confirmation, filler module start/finish, package data marking and abort handling.
	Called from : MOTIONS_MAIN
*)
VAR
	distep_WorkDosing		: E_DosingSeqStep:= E_DosingSeqStep.IDLE;
	TON_DosingTime			: TON;
	ix 						: INT;
	
	oldFirstCarrier			: WORD;
	oldLastCarrier			: WORD;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
xMBRun_VentingRequest_Confirm	:= wMBRun_Confirm.4;
xMBRun_VentingRequest_Skip		:= wMBRun_Confirm.5;

(* ############################################################################################################## *)
xMBRun_FirstCycle_Ok	:= wMBRun_Confirm.8;
xMBRun_FirstCycle_Pax	:= wMBRun_Confirm.9;
xMBRun_FirstCycle_Skip	:= wMBRun_Confirm.10;

xMBRun_FirstPush_Ok		:= wMBRun_Confirm.11;
xMBRun_FirstPush_Skip	:= wMBRun_Confirm.13;


(* ############################################################################################################## *)
IF xMBRun_VentingRequest_Confirm THEN
	xMBRun_VentingRequest_Confirm:= FALSE;
	xMBRun_VentingRequest_Skip:= FALSE;
	xMB_VentingRequest:= FALSE;	
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1111_1100_1111);
END_IF

IF xMBRun_VentingRequest_Skip THEN
	xMBRun_VentingRequest_Confirm:= FALSE;
	xMBRun_VentingRequest_Skip:= FALSE;
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1111_1100_1111);
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
CASE distep_WorkDosing OF
	
(* ########################################### *)
E_DosingSeqStep.IDLE:
IF machine.state.active AND (NOT machine.state.globalAlarm) AND (NOT machine.state.stoping) THEN
	fillerMachine.fillerModule.drive.init ();
	distep_WorkDosing:= E_DosingSeqStep.WAIT_START_DOSING;	
END_IF


(* ########################################### *)
E_DosingSeqStep.WAIT_START_DOSING:
IF machine.state.startDosing OR machine.state.endProductionTankCancel THEN
	distep_WorkDosing:= E_DosingSeqStep.CHECK_FIRST_CYCLE;
ELSIF (NOT machine.state.active) OR machine.state.globalAlarm THEN
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
END_IF

(* ########################################### *)
E_DosingSeqStep.WAIT_VENTING_DONE:
IF (NOT xMB_VentingRequest) THEN
	distep_WorkDosing:= E_DosingSeqStep.CHECK_FIRST_CYCLE;	
ELSIF ((NOT machine.state.active) AND (NOT machine.state.transparentMode) AND (NOT machine.state.paxChangingMode)) OR machine.state.stoping OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	xMBRun_FirstCycle_Ok:= FALSE;
	xMBRun_FirstCycle_Pax:= FALSE;
	xMBRun_FirstCycle_Skip:= FALSE;	
	xMBRun_VentingRequest_Confirm:= FALSE;
	xMBRun_VentingRequest_Skip:= FALSE;
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1111_1100_1111);
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
END_IF

(* ########################################### *)
E_DosingSeqStep.CHECK_FIRST_CYCLE:
IF machine.state.firstCycle THEN
	distep_WorkDosing:= E_DosingSeqStep.FIRST_CYCLE_WAIT_READY;	
ELSE
	distep_WorkDosing:= E_DosingSeqStep.START_FILLER;
END_IF


(* ########################################### *)
E_DosingSeqStep.FIRST_CYCLE_WAIT_READY:
IF machine.state.startDosing AND machine.state.readyForFilling THEN
	xMB_FirstCycle:= TRUE;
	distep_WorkDosing:= E_DosingSeqStep.FIRST_CYCLE_WAIT_DECISION;
ELSIF ((NOT machine.state.active) AND (NOT machine.state.transparentMode) AND (NOT machine.state.paxChangingMode)) OR machine.state.stoping OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	xMBRun_FirstCycle_Ok:= FALSE;
	xMBRun_FirstCycle_Pax:= FALSE;
	xMBRun_FirstCycle_Skip:= FALSE;	
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
END_IF


(* ########################################### *)
E_DosingSeqStep.FIRST_CYCLE_WAIT_DECISION:
(* Waiting for decision *)
IF xMBRun_FirstCycle_Ok THEN
	xMBRun_FirstCycle_Ok:= FALSE;
	xMBRun_FirstCycle_Pax:= FALSE;
	xMBRun_FirstCycle_Skip:= FALSE;	
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	IF (NOT machine.state.dosingStarted) THEN
		oldFirstCarrier:= ETH_PackMLToFl_FirstCarrierNr+1;
		oldLastCarrier:= ETH_PackMLToFl_LastCarrierNr+1;
	END_IF
	distep_WorkDosing:= E_DosingSeqStep.FIRST_CYCLE_OK;
ELSIF xMBRun_FirstCycle_Skip THEN
	xMBRun_FirstCycle_Ok:= FALSE;
	xMBRun_FirstCycle_Pax:= FALSE;
	xMBRun_FirstCycle_Skip:= FALSE;	
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1000_1111_1111);
	machine.state.pushMoveBackDisable:= FALSE;
	xMB_FirstCycle:= FALSE;
	machine.center.fastStop ();
	FOR ix:=1 TO MAX_NR_NOZZLES DO
		machine.state.fillerToMC_SDI_Out.ProductOk[ix]:=EN_ProductOk.NOT_OK;
		fl_ProductOk[ix]:=FALSE;
	END_FOR
	distep_WorkDosing:= E_DosingSeqStep.SET_PACKAGE_DATA;
ELSIF ((NOT machine.state.active) AND (NOT machine.state.transparentMode) AND (NOT machine.state.paxChangingMode)) OR machine.state.stoping OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	xMBRun_FirstCycle_Ok:= FALSE;
	xMBRun_FirstCycle_Pax:= FALSE;
	xMBRun_FirstCycle_Skip:= FALSE;	
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
ELSIF (NOT machine.state.readyForFilling) THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	xMBRun_FirstCycle_Ok:= FALSE;
	xMBRun_FirstCycle_Pax:= FALSE;
	xMBRun_FirstCycle_Skip:= FALSE;	
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	distep_WorkDosing:= E_DosingSeqStep.ABORT;		
END_IF

(* ########################################### *)
E_DosingSeqStep.FIRST_CYCLE_OK:
distep_WorkDosing:= E_DosingSeqStep.START_FILLER;

(* ########################################### *)
E_DosingSeqStep.START_FILLER:
IF (NOT machine.actOrderParam.trigEndBatch) AND (NOT machine.state.endProductionTankCancel) THEN
	IF (ETH_PackMLToFl_FirstCarrierNr <> oldFirstCarrier) AND (ETH_PackMLToFl_FirstCarrierNr > 0) AND
			(ETH_PackMLToFl_LastCarrierNr <> oldLastCarrier) AND (ETH_PackMLToFl_LastCarrierNr > 0) THEN
		fillerMachine.fillerModule.drive.start ();
		oldFirstCarrier:= ETH_PackMLToFl_FirstCarrierNr;
		oldLastCarrier:= ETH_PackMLToFl_LastCarrierNr;
		machine.state.dosingStarted:= FALSE;
		distep_WorkDosing:= E_DosingSeqStep.WAIT_FILLER_RUNNING;
	ELSE
		distep_WorkDosing:= E_DosingSeqStep.SET_PACKAGE_DATA;
	END_IF
ELSIF machine.state.endProductionTankCancel THEN
	distep_WorkDosing:= E_DosingSeqStep.SET_PACKAGE_DATA;
ELSIF (NOT machine.state.active) OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
END_IF


(* ########################################### *)
E_DosingSeqStep.WAIT_FILLER_RUNNING:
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
	distep_WorkDosing:= E_DosingSeqStep.WAIT_FILLER_DONE;
ELSIF fillerMachine.fillerModule.state.done THEN
	distep_WorkDosing:= E_DosingSeqStep.WAIT_FILLER_DONE;
ELSIF (NOT machine.state.active) OR machine.state.globalAlarm THEN
	machine.state.startDosing:= FALSE;
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
END_IF

(* ########################################### *)
E_DosingSeqStep.WAIT_FILLER_DONE:
IF machine.center.state.out OR machine.state.endProductionTankCancel THEN
	machine.state.pushMoveBackDisable:= FALSE;
END_IF

IF fillerMachine.fillerModule.state.nozzleOnDownPos THEN
	oldFirstCarrier:= ETH_PackMLToFl_FirstCarrierNr;
	oldLastCarrier:= ETH_PackMLToFl_LastCarrierNr;
	machine.state.dosingStarted:= TRUE;
END_IF

IF fillerMachine.fillerModule.state.done OR machine.state.endProductionTankCancel THEN
	machine.state.firstCycle:= FALSE;
	distep_WorkDosing:= E_DosingSeqStep.SET_PACKAGE_DATA;	
ELSIF fillerMachine.fillerModule.state.error THEN
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	machine.state.startDosing:= FALSE;
	distep_WorkDosing:= E_DosingSeqStep.ABORT;
ELSIF (NOT machine.state.initializationStatus) THEN
	fillerMachine.fillerModule.drive.stop ();
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
ELSIF machine.state.initializationRunning THEN
	fillerMachine.fillerModule.drive.stop ();
	machine.state.runningDosing:= FALSE;
	machine.state.doneDosing:= FALSE;	
	machine.state.startDosing:= FALSE;
	distep_WorkDosing:= E_DosingSeqStep.ABORT;	
END_IF

(* ########################################### *)
E_DosingSeqStep.SET_PACKAGE_DATA:
package.xPax:= TRUE;
IF fillerMachine.fillerModule.state.noDosing THEN
	machine.state.cycleCountAfterFinish:= machine.state.cycleCountAfterFinish + 1;
	package.xFilled:= FALSE;	
ELSE
	package.xFilled:= TRUE;
END_IF
package.xCapped:= FALSE;
package.xPackage:= TRUE;
distep_WorkDosing:= E_DosingSeqStep.DOSING_DONE;

(* ########################################### *)
E_DosingSeqStep.DOSING_DONE:
machine.state.runningDosing:= FALSE;
machine.state.doneDosing:= TRUE;	
machine.state.startDosing:= FALSE;
distep_WorkDosing:= E_DosingSeqStep.DOSING_DONE_END;

(* ################################################# *)
E_DosingSeqStep.DOSING_DONE_END:
distep_WorkDosing:= E_DosingSeqStep.WAIT_START_DOSING;






(* ########################################### *)
E_DosingSeqStep.ABORT:
fillerMachine.fillerModule.drive.init ();
distep_WorkDosing:= E_DosingSeqStep.ABORT_MARK_PACKAGES;

(* ########################################### *)
E_DosingSeqStep.ABORT_MARK_PACKAGES:
package.xPax:= TRUE;
package.xFilled:= FALSE;
package.xCapped:= FALSE;
package.xPackage:= TRUE;
FOR ix:= 1 TO machine.config.iNozzleNumbers DO
	fillerMachine.fillingPlate[ix]:= package;
END_FOR
distep_WorkDosing:= E_DosingSeqStep.ABORT_WAIT_ALARM_RESET;

(* ########################################### *)
E_DosingSeqStep.ABORT_WAIT_ALARM_RESET:
IF (NOT machine.state.globalAlarm) THEN
	fillerMachine.fillerModule.drive.init ();
	xMBRun_FirstCycle_Ok:= FALSE;
	xMBRun_FirstCycle_Pax:= FALSE;
	xMBRun_FirstCycle_Skip:= FALSE;	
	wMBRun_Confirm:= wMBRun_Confirm AND ( 2#1111_1000_1111_1111);
	xMB_FirstCycle:= FALSE;
	
	distep_WorkDosing:= E_DosingSeqStep.IDLE;	
END_IF



END_CASE

(* ############################################################################################################## *)
(* ############################################################################################################## *)

