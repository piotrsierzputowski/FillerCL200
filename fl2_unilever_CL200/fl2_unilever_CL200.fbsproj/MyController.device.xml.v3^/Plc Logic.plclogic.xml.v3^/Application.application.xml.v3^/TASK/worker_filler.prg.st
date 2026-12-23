__METADATA__
{
  "v3Meta": {
    "objectGuid": "52795e1c-e007-49b0-a17a-ed69ffbf4582",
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
PROGRAM worker_filler
(*
	Purpose     : Calculates filler performance and cycle time, counts filled products and updates production counters.
	Called from : POU_Faster
*)
VAR
	TON_SpillwayDown				: TON;
	
	
	performanceFillerCycle			: PERFORMANCE_STATE;
	rPerformanceFillerCycle			: REAL;
	F_TRIG_FillerCycle				: F_TRIG;
	R_TRIG_FillerCycle				: R_TRIG;
	xFillerCycle					: BOOL;
	
	
	R_TRIG_FILLER					: R_TRIG;
	F_TRIG_FILLER					: F_TRIG;
	xw								: INT;
	rPerformanceFillerCycleAvr: REAL;
	R_TRIG_InputPaxSensor: R_TRIG;
	
	
	a1: BOOL;
	WDW_NS1							: WORD_AS_DWORD;
	WDW_NS2							: WORD_AS_DWORD;
	WDW_NS3							: WORD_AS_DWORD;
	WDW_NS4							: WORD_AS_DWORD;
	WDW_NS5							: WORD_AS_DWORD;
	WDW_NS6							: WORD_AS_DWORD;
	WDW_NS7							: WORD_AS_DWORD;
	WDW_NS8							: WORD_AS_DWORD;
	WDW_NS9							: WORD_AS_DWORD;
	WDW_NS10						: WORD_AS_DWORD;
	WDW_NS11						: WORD_AS_DWORD;
	WDW_NS12						: WORD_AS_DWORD;
	WDW_NS13						: WORD_AS_DWORD;
	WDW_NS14						: WORD_AS_DWORD;
	WDW_NS15						: WORD_AS_DWORD;
	WDW_NS16						: WORD_AS_DWORD;
	TON_EncdCycle: TON;
	TON_EndCycle: TON;

	rTotalDoseMin					: REAL;
	rTotalDoseMax					: REAL;

	
END_VAR

__IMPLEMENTATION__
(* ############################################################################################################## *)
a1:= FALSE;

(* ############################################################################################################## *)
machine.performanceFiller.main.timePerf3min:= 180;
machine.performanceFiller.main.timePerf5min:= 300;
machine.performanceFiller.main.timePerf15min:= 900;
machine.performanceFiller.main.timePerf1h:= 3600;
machine.performanceFiller.main (state=> performanceFillerCycle);

rPerformanceFillerCycle:= machine.performanceFiller.main.state.oneCycle;
rPerformanceFillerCycleAvr:= machine.performanceFiller.main.state.avr_OneCycle;

wFillerPerformance:= REAL_TO_WORD (rPerformanceFillerCycle * 1);
wFillerPerformanceAvr:= REAL_TO_WORD (rPerformanceFillerCycleAvr * 1);
IF R_TRIG_InputPaxSensor.Q THEN
	machine.performanceFiller.main.trig (machine.config.iNozzleNumbers);	
END_IF


IF machine.packML_u2.state.workState.execute OR machine.packML_u2.state.workState.starting OR 
	machine.packML_u2.state.workState.completing OR machine.packML_u2.state.workState.stopping OR 
		machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.suspended THEN
rGlobalFillerPerformance:= (rPerformanceFillerCycle * 1);
ELSE
	rGlobalFillerPerformance:= 0.0;
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)

(* ############################################################################################################## *)
(* ############################################################################################################## *)
machine.producesCheck(
	work:= machine.state.active, 
	differences:= 0.6, 
	working=> , 
	produces=> machine.state.produces, 
	cycleTime=> machine.state.cycleTime);

	
(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF xMBPar_DosingON THEN
	IF machine.state.transparentMode THEN
		R_TRIG_FILLER(CLK:= machine.state.startDosing, Q=> );
	ELSE
		R_TRIG_FILLER(CLK:= machine.state.startDosing, Q=> );	
	END_IF
	
	IF R_TRIG_FILLER.Q THEN
		xw:= xw + 1;
		machine.performanceFiller.main.trig (machine.config.iNozzleNumbers);
		machine.producesCheck.trig ();
		userCounter:= userCounter + machine.config.iNozzleNumbers;	
		constCounter:= constCounter + machine.config.iNozzleNumbers;
		totalCounter:= totalCounter + machine.config.iNozzleNumbers;
		constCounter:= constCounter + machine.config.iNozzleNumbers;
		filledCounter:= filledCounter + machine.config.iNozzleNumbers;
		machine.actOrderParam.diCnt_Produced:= machine.actOrderParam.diCnt_Produced + machine.config.iNozzleNumbers;
		machine.actOrderParam.diCnt_Filled:= machine.actOrderParam.diCnt_Filled + machine.config.iNozzleNumbers;
		
		machine.packML_u2.drive.triggProductsCount(infeed := INT_TO_DINT(machine.config.iNozzleNumbers), success := INT_TO_DINT(machine.config.iNozzleNumbers));
		
		
		IF (machine.actOrderParam.diCnt_ToProduce >= machine.config.iNozzleNumbers) THEN
			machine.actOrderParam.diCnt_ToProduce:= machine.actOrderParam.diCnt_ToProduce - machine.config.iNozzleNumbers;	
		END_IF
		machine.actOrderParam.xCheckEndBatch:= TRUE;
		IF machine.actOrderParam.enableCounterEndProduction THEN
			IF (machine.actOrderParam.iCycleCountEndProduction >= 1) THEN
				machine.actOrderParam.iCycleCountEndProduction:= machine.actOrderParam.iCycleCountEndProduction -1;
			END_IF
		END_IF
		
		machine.state.containerCmdSubLiquidCycle:=  TRUE;
		
	END_IF
ELSE
	IF machine.state.active OR machine.state.transparentMode THEN
		IF (NOT machine.state.transparentMode) THEN
			R_TRIG_FILLER(CLK:= fillerMachine.fillerModule.state.done, Q=> );
			IF R_TRIG_FILLER.Q THEN
				machine.performanceFiller.main.trig (machine.config.iNozzleNumbers);
				machine.producesCheck.trig ();
				userCounter:= userCounter + machine.config.iNozzleNumbers;			
				constCounter:= constCounter + machine.config.iNozzleNumbers;
				totalCounter:= totalCounter + machine.config.iNozzleNumbers;
				filledCounter:= filledCounter + machine.config.iNozzleNumbers;
			END_IF
		ELSE
			R_TRIG_FILLER(CLK:= fillerMachine.fillerModule.state.done, Q=> );
			IF R_TRIG_FILLER.Q THEN
				machine.performanceFiller.main.trig (machine.config.iNozzleNumbers);
				machine.producesCheck.trig ();
				userCounter:= userCounter + machine.config.iNozzleNumbers;			
				constCounter:= constCounter + machine.config.iNozzleNumbers;
				totalCounter:= totalCounter + machine.config.iNozzleNumbers;
				filledCounter:= filledCounter + machine.config.iNozzleNumbers;
			END_IF
		END_IF
	END_IF
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
xSpillwayPressureDownEN:= 	TRUE;

(* ############################################################################################################## *)


(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
rTotalDoseMin:= UDINT_TO_REAL(WORD_TO_UDINT(wMB_Plc_TotalDoseMin_L) + WORD_TO_UDINT(wMB_Plc_TotalDoseMin_H) * UDINT#65536);
rTotalDoseMax:= UDINT_TO_REAL(WORD_TO_UDINT(wMB_Plc_TotalDoseMax_L) + WORD_TO_UDINT(wMB_Plc_TotalDoseMax_H) * UDINT#65536);

(* ############################################################################################################## *)
fillerMachine.dosingModule.param.dosingON					:= xMBPar_DosingON;
fillerMachine.dosingModule.param.externalPump				:= xMB_ExtPump_ON;
fillerMachine.dosingModule.param.pumpStartStop			:= xMB_PumpStartStop;
fillerMachine.dosingModule.param.spillwayCloseCycle		:= xMB_OverflowCloseCycle;
fillerMachine.dosingModule.param.spillwayPressureDownEN	:= xSpillwayPressureDownEN;
fillerMachine.dosingModule.param.maxTimeCycle				:= WORD_TO_REAL(wMB_Plc_DosMaxTimeCycle)/100;

	
fillerMachine.dosingModule.param.firstDose				:= 0.1;
fillerMachine.dosingModule.param.totalDose				:= 0.9;
fillerMachine.dosingModule.param.simulateTimeCycle		:= 4.01;

fillerMachine.dosingModule.param.totalDoseMin			:= rTotalDoseMin/10;
fillerMachine.dosingModule.param.totalDoseMax			:= rTotalDoseMax/10;
fillerMachine.dosingModule.param.checkMinMax			:= TRUE;	// FIL-30a: dose outside min/max from the recipe = ProductOk NOT_OK, as in FL1


fillerMachine.dosingModule.param.numberOfNozzles := machine.config.iNozzleNumbers;

fillerMachine.dosingModule.drive(
	enable:= machine.state.emergencyDelayed, 
	dryState:= machine.pumpDryControl.state.dryState,
	trayInSensor:= machine.io.in.TrayInSens, 
	extError:= machine.state.globalAlarm, 
	initStatus:= machine.state.initializationStatus, 
	param:= fillerMachine.dosingModule.param, 
	tray:= machine.tray, 
	TankBuffer:= machine.TankBuffer, 
	xSpillwayPressureDownTrig:= xSpillwayPressureDownTrig, 
	plcNozzleDosing:=fillerMachine.nozzleDosing,
	fl_ProductOk:= fl_ProductOk,
	state=> fillerMachine.dosingModule.state);
	
// FIL-52: dosing cycle timeout is a warning - the cycle ends normally, unfinished nozzles get ProductOk NOT_OK
IF fillerMachine.dosingModule.state.warn_DosingCycle THEN
	xMBErr_DosingCycle:= TRUE;
	fillerMachine.dosingModule.drive.clr_error ();
END_IF

IF fillerMachine.dosingModule.state.error THEN
	IF fillerMachine.dosingModule.state.err_DosingCycle THEN
		xMBErr_DosingCycle:= TRUE;	
	END_IF
	IF fillerMachine.dosingModule.state.err_DosingModule THEN
		xMBErr_ModDoz_NOT_Rdy:= TRUE;
	END_IF
	IF fillerMachine.dosingModule.state.err_DryState THEN
		xMBErr_NoLiquid:= TRUE;
	END_IF
	IF fillerMachine.dosingModule.state.err_Tray THEN
		xMBErr_DripTray:= TRUE;
	END_IF
	fillerMachine.dosingModule.drive.clr_error ();
	machine.state.startDosing:= FALSE;
END_IF	
	
(* ############################################################################################################## *)
(* ############################################################################################################## *)
fillerMachine.fillerModule.param.fillerON							:= xMBPar_FillerON;

fillerMachine.fillerModule.param.dosingON							:= xMBPar_DosingON;
fillerMachine.fillerModule.param.pumpStartStop					:= xMB_PumpStartStop;
fillerMachine.fillerModule.param.spillwayCloseCycle				:= xMB_OverflowCloseCycle;
fillerMachine.fillerModule.param.spillwayPressureDownEN			:= xSpillwayPressureDownEN;
fillerMachine.fillerModule.param.externalPump						:= xMB_ExtPump_ON;

fillerMachine.fillerModule.param.centrON							:= xMB_CentringDevice;
fillerMachine.fillerModule.param.centrCtrlCloseON					:= xMBPar_CheckCentrClose;
fillerMachine.fillerModule.param.centrDelayOFF					:= TRUE;
fillerMachine.fillerModule.param.flowmetersON						:= TRUE;
fillerMachine.fillerModule.param.nozzlesCount						:= WORD_TO_INT (wMB_NozzleCount);

fillerMachine.fillerModule.param.delayCentrDown					:= 0.0;
fillerMachine.fillerModule.param.delayNozzlesDown					:= WORD_TO_REAL (wMB_Delay_NOZZLE_CENTR)/ 10;
fillerMachine.fillerModule.param.delayNozzlesUpAfterFirstDose		:= WORD_TO_REAL (wMB_DelayNozzleLiftBeforeCycle)/ 100;
fillerMachine.fillerModule.param.delayNozzlesUpAfterDosin			:= WORD_TO_REAL (wMB_DelayNozzleLift)/ 100;



fillerMachine.fillerModule.param.NozzlesPos_Wait					:= WORD_TO_REAL (wMB_NozzleMinPos);
fillerMachine.fillerModule.param.NozzlesPos_StartDosing			:= WORD_TO_REAL (wMB_NozzleMaxPos);
fillerMachine.fillerModule.param.NozzlesPos_SafeDown				:= WORD_TO_REAL (wMB_NozzleSafeDownPos);
fillerMachine.fillerModule.param.NozzlesPos_DosingTrigger			:= WORD_TO_REAL (wMB_NozzleDosingTriggerPos);
fillerMachine.fillerModule.param.NozzlesPos_ReleaseCarrier		:= WORD_TO_REAL (wMB_NozzleReleaseCarrierPos);
fillerMachine.fillerModule.param.NozzlesPos_InCycle1				:= WORD_TO_REAL (wMB_NozzleMiddlePos1);
fillerMachine.fillerModule.param.NozzlesPos_InCycle2				:= WORD_TO_REAL (wMB_NozzleMiddlePos2);
fillerMachine.fillerModule.param.NozzlesDownSpeed					:= WORD_TO_REAL (wMB_NozzleSpeed_Down);
fillerMachine.fillerModule.param.NozzlesUpSpeedInCycle1			:= WORD_TO_REAL (wMB_NozzleSpeedMainDose1);
fillerMachine.fillerModule.param.NozzlesUpSpeedInCycle2			:= WORD_TO_REAL (wMB_NozzleSpeedMainDose2);
fillerMachine.fillerModule.param.NozzlesUpSpeedAfterCycle			:= WORD_TO_REAL (wMB_NozzleSpeed_Up);

fillerMachine.fillerModule.param.centerCheckCycleCnt				:= 6;

fillerMachine.fillerModule.drive (
	enable:= machine.state.emergencyDelayed,
	work:= machine.state.active OR xMB_AutoFillerTest,
	extError:= machine.state.globalAlarm,	
	cycleEnd:= machine.state.stoping,
	trayInSensor:= machine.io.in.TrayInSens,
	barrierSensor:= xNozzleBarrierOK,
	centerCloseSens:= machine.io.in.CentrCloseSensor,
	initStatus:= machine.state.initializationStatus,
	testCycle:= xMB_FillerTestCycleRunning,
	prodEnd:= machine.state.finishProduction,
	pressureOK:= machine.tankVolume.state.tankPressureOK OR (NOT xMBPar_DosingON),
	containerOK:= TRUE,//machine.state.containerOK OR (NOT xMBPar_DosingON),
	liquidRefilling:= xMBPar_DosingStopDuringRefill AND machine.io.out.ProductFeedingBuffertank,
	stopping:= machine.state.stoping,
	centerOnlyCheck:= FALSE,	// FIL-30a: centring device not closed = alarm and stop, as in FL1 (was: dosing skipped without alarm)
 	param:= fillerMachine.fillerModule.param, 
	MovePos_Nozzle:= machine.MovePos_Nozzle, 
	tray:= machine.tray, 
	center:= machine.center,
	dosingModule:= fillerMachine.dosingModule, 
	pumpDryControl:= machine.pumpDryControl,
	vN_ManifoldValve:= machine.vN_ManifoldValve,
	TankBuffer:= machine.TankBuffer,
	tankPressureLevel:= machine.tankVolume,
	lowlevelIgnore:= xTank_MB_IgnoreLowLevel,
	cycleCounter:= traversingCycleCounter, 
	fillingCycleCounter:= machine.state.fillerCycleCounter,
	fl_ProductOk:= fl_ProductOk, 
	state=> fillerMachine.fillerModule.state);

IF fillerMachine.fillerModule.state.error THEN
	IF fillerMachine.fillerModule.state.err_AxisNozzle THEN
		xMBErr_NozzleAxis:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_Barrier THEN
		IF (NOT machine.io.in.NozzlePresent[1]) THEN xMBErr_Nozzle01_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[2]) THEN xMBErr_Nozzle02_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[3]) THEN xMBErr_Nozzle03_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[4]) THEN xMBErr_Nozzle04_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[5]) THEN xMBErr_Nozzle05_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[6]) THEN xMBErr_Nozzle06_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[7]) THEN xMBErr_Nozzle07_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[8]) THEN xMBErr_Nozzle08_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[9]) THEN xMBErr_Nozzle09_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[10]) THEN xMBErr_Nozzle10_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[11]) THEN xMBErr_Nozzle11_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[12]) THEN xMBErr_Nozzle12_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[13]) THEN xMBErr_Nozzle13_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[14]) THEN xMBErr_Nozzle14_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[15]) THEN xMBErr_Nozzle15_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[16]) THEN xMBErr_Nozzle16_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[17]) THEN xMBErr_Nozzle17_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[18]) THEN xMBErr_Nozzle18_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[19]) THEN xMBErr_Nozzle19_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[20]) THEN xMBErr_Nozzle20_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[21]) THEN xMBErr_Nozzle21_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[22]) THEN xMBErr_Nozzle22_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[23]) THEN xMBErr_Nozzle23_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[24]) THEN xMBErr_Nozzle24_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[25]) THEN xMBErr_Nozzle25_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[26]) THEN xMBErr_Nozzle26_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[27]) THEN xMBErr_Nozzle27_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[28]) THEN xMBErr_Nozzle28_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[29]) THEN xMBErr_Nozzle29_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[30]) THEN xMBErr_Nozzle30_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[31]) THEN xMBErr_Nozzle31_Extended:= TRUE;	END_IF
		IF (NOT machine.io.in.NozzlePresent[32]) THEN xMBErr_Nozzle32_Extended:= TRUE;	END_IF
		IF xNozzleBarrierOK THEN
			xMBErr_LightCurtain:= TRUE;	
		END_IF
	END_IF
	IF fillerMachine.fillerModule.state.err_CentrClose THEN
		xMBErr_CentrLightCurtain:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_DosingCycle THEN
		xMBErr_DosingCycle:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_DosingModule THEN
		xMBErr_ModDoz_NOT_Rdy:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_DryState THEN
		xMBErr_NoLiquid:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_Tray THEN
		xMBErr_DripTray:= TRUE;
	END_IF
	fillerMachine.fillerModule.drive.clr_error ();	
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
