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
VAR
	g_b_Zn_OtwarciePrzelewuPAUZA	: BOOL;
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
machine.preformanceFiller.main.timePerf3min:= 180;
machine.preformanceFiller.main.timePerf5min:= 300;
machine.preformanceFiller.main.timePerf15min:= 900;
machine.preformanceFiller.main.timePerf1h:= 3600;
machine.preformanceFiller.main (state=> performanceFillerCycle);

rPerformanceFillerCycle:= machine.preformanceFiller.main.state.oneCycle;
rPerformanceFillerCycleAvr:= machine.preformanceFiller.main.state.avr_OneCycle;

wFillerPerformance:= REAL_TO_WORD (rPerformanceFillerCycle * 1);
wFillerPerformanceAvr:= REAL_TO_WORD (rPerformanceFillerCycleAvr * 1);
IF R_TRIG_InputPaxSensor.Q THEN
	machine.preformanceFiller.main.trig (machine.config.iNozzleNumbers);	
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
	//R_TRIG_FILLER(CLK:= fillerMachine.fillerModule.state.done, Q=> );
IF xMBPar_DosingON THEN
	IF machine.state.transparentMode THEN
		R_TRIG_FILLER(CLK:= machine.state.startDosing, Q=> );
	ELSE
		//R_TRIG_FILLER(CLK:= xOut_FlowDosing, Q=> );
		R_TRIG_FILLER(CLK:= machine.state.startDosing, Q=> );	
	END_IF
	
	IF R_TRIG_FILLER.Q THEN
		xw:= xw + 1;
		machine.preformanceFiller.main.trig (machine.config.iNozzleNumbers);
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
		
		//ETH_FillerToSTM_CmdEndCycle:= TRUE;
		(*
		machine.state.packOS_NozzleDosingCnt:= machine.state.packOS_NozzleDosingCnt;
		machine.state.packOS_NozzleActValue[1]:= nozzlesStatistics[1];
		machine.state.packOS_NozzleActValue[2]:= nozzlesStatistics[2];
		machine.state.packOS_NozzleActValue[3]:= nozzlesStatistics[3];
		machine.state.packOS_NozzleActValue[4]:= nozzlesStatistics[4];
		machine.state.packOS_NozzleActValue[5]:= nozzlesStatistics[5];
		machine.state.packOS_NozzleActValue[6]:= nozzlesStatistics[6];
		machine.state.packOS_NozzleActValue[7]:= nozzlesStatistics[7];
		machine.state.packOS_NozzleActValue[8]:= nozzlesStatistics[8];
		machine.state.packOS_NozzleActValue[9]:= nozzlesStatistics[9];
		machine.state.packOS_NozzleActValue[10]:= nozzlesStatistics[10];
		machine.state.packOS_NozzleActValue[11]:= nozzlesStatistics[11];
		machine.state.packOS_NozzleActValue[12]:= nozzlesStatistics[12];
		machine.state.packOS_NozzleActValue[13]:= nozzlesStatistics[13];
		machine.state.packOS_NozzleActValue[14]:= nozzlesStatistics[14];
		machine.state.packOS_NozzleActValue[15]:= nozzlesStatistics[15];
		machine.state.packOS_NozzleActValue[16]:= nozzlesStatistics[16];
		
		WDW_NS1 (i_wLow:= R46037,i_wHigh:= R46038,q_dwOput=>machine.state.packOS_NozzleOvrValue[1]);
		WDW_NS2 (i_wLow:= R46039,i_wHigh:= R46040,q_dwOput=>machine.state.packOS_NozzleOvrValue[2]);
		WDW_NS3 (i_wLow:= R46041,i_wHigh:= R46042,q_dwOput=>machine.state.packOS_NozzleOvrValue[3]);
		WDW_NS4 (i_wLow:= R46043,i_wHigh:= R46044,q_dwOput=>machine.state.packOS_NozzleOvrValue[4]);
		WDW_NS5 (i_wLow:= R46045,i_wHigh:= R46046,q_dwOput=>machine.state.packOS_NozzleOvrValue[5]);
		WDW_NS6 (i_wLow:= R46047,i_wHigh:= R46048,q_dwOput=>machine.state.packOS_NozzleOvrValue[6]);
		
		WDW_NS7 (i_wLow:= R46237,i_wHigh:= R46238,q_dwOput=>machine.state.packOS_NozzleOvrValue[7]);
		WDW_NS8 (i_wLow:= R46239,i_wHigh:= R46240,q_dwOput=>machine.state.packOS_NozzleOvrValue[8]);
		WDW_NS9 (i_wLow:= R46241,i_wHigh:= R46242,q_dwOput=>machine.state.packOS_NozzleOvrValue[9]);
		WDW_NS10 (i_wLow:= R46243,i_wHigh:= R46244,q_dwOput=>machine.state.packOS_NozzleOvrValue[10]);
		WDW_NS11 (i_wLow:= R46245,i_wHigh:= R46246,q_dwOput=>machine.state.packOS_NozzleOvrValue[11]);
		WDW_NS12 (i_wLow:= R46247,i_wHigh:= R46248,q_dwOput=>machine.state.packOS_NozzleOvrValue[12]);
		
		WDW_NS13 (i_wLow:= R46437,i_wHigh:= R46438,q_dwOput=>machine.state.packOS_NozzleOvrValue[13]);
		WDW_NS14 (i_wLow:= R46439,i_wHigh:= R46440,q_dwOput=>machine.state.packOS_NozzleOvrValue[14]);
		WDW_NS15 (i_wLow:= R46441,i_wHigh:= R46442,q_dwOput=>machine.state.packOS_NozzleOvrValue[15]);
		WDW_NS16 (i_wLow:= R46443,i_wHigh:= R46444,q_dwOput=>machine.state.packOS_NozzleOvrValue[16]);
	
		ETH_FillerPackOS_NozzleDosingCnt	:= machine.state.packOS_NozzleDosingCnt;
		ETH_FillerPackOS_NozzleActValue		:= machine.state.packOS_NozzleActValue;
		ETH_FillerPackOS_NozzleOvrValue		:= machine.state.packOS_NozzleOvrValue;

		ETH_FillerPackOS_fillerTankSetAirPressure	:= rSetPointPressureMeasureBuffertank;
		ETH_FillerPackOS_fillerTankActAirPressure	:= rPressureMeasureBuffertank_Bar;
		ETH_FillerPackOS_fillerTankActLevel			:= rVolumeMeasureBuffertank_L*10;
		ETH_FillerPackOS_fillerDosingTime			:= fillerMachine.fillerModule.state.dosingTime;
 		
		ETH_FillerToSTM_CmdEndCycle:= TRUE;
		*)
	END_IF
ELSE
	IF machine.state.active OR machine.state.transparentMode THEN
		IF (NOT machine.state.transparentMode) THEN
			R_TRIG_FILLER(CLK:= fillerMachine.fillerModule.state.done, Q=> );
			IF R_TRIG_FILLER.Q THEN
				machine.preformanceFiller.main.trig (machine.config.iNozzleNumbers);
				machine.producesCheck.trig ();
				userCounter:= userCounter + machine.config.iNozzleNumbers;			
				constCounter:= constCounter + machine.config.iNozzleNumbers;
				totalCounter:= totalCounter + machine.config.iNozzleNumbers;
				filledCounter:= filledCounter + machine.config.iNozzleNumbers;
			END_IF
		ELSE
			R_TRIG_FILLER(CLK:= fillerMachine.fillerModule.state.done, Q=> );
			IF R_TRIG_FILLER.Q THEN
				machine.preformanceFiller.main.trig (machine.config.iNozzleNumbers);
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
rTotalDoseMin:= wMB_Plc_TotalDoseMin_L + wMB_Plc_TotalDoseMin_H * 16#FFFF;
rTotalDoseMax:= wMB_Plc_TotalDoseMax_L + wMB_Plc_TotalDoseMax_H * 16#FFFF;

(* ############################################################################################################## *)
fillerMachine.dosingModule.param.dosingON					:= xMBPar_DosingON;
fillerMachine.dosingModule.param.externalPump				:= xMB_ExtPompa_ON;
fillerMachine.dosingModule.param.pumpStartStop			:= xMB_PompaStartStop;
fillerMachine.dosingModule.param.spillwayCloseCycle		:= xMB_PrzelewCloseCycle;
fillerMachine.dosingModule.param.spillwayPressureDownEN	:= xSpillwayPressureDownEN;
fillerMachine.dosingModule.param.maxTimeCylce				:= WORD_TO_REAL(wMB_Plc_DosMaxTimeCycle)/100; //WORD_TO_REAL (wMB_MaxTimeNozzleCycle) / 10;

	
fillerMachine.dosingModule.param.firstDose				:= 0.1;
fillerMachine.dosingModule.param.totalDose				:= 0.9;
fillerMachine.dosingModule.param.simulateTimeCycle		:= 4.01;

fillerMachine.dosingModule.param.totalDoseMin			:= rTotalDoseMin;
fillerMachine.dosingModule.param.totalDoseMax			:= rTotalDoseMax;
fillerMachine.dosingModule.param.checkMinMax			:= FALSE;


fillerMachine.dosingModule.param.numberOfNozzles := machine.config.iNozzleNumbers;

fillerMachine.dosingModule.drive(
	enable:= machine.state.emergencyDelayed, 
	dryState:= machine.pumpDryControl.state.dryState,
	trayInSensor:= xIn_TrayInSens, 
	extError:= machine.state.globalAlarm, 
	initStatus:= machine.state.initializationStatus, 
	param:= fillerMachine.dosingModule.param, 
	inputValve:= machine.inputValve, 
	//spillway:= machine.spillway, 
	tray:= machine.tray, 
	TankBuffer:= machine.TankBuffer, 
	xSpillwayPressureDownTrig:= xSpillwayPressureDownTrig, 
	plcNozzleDosing:=fillerMachine.nozzleDosing,
	fl_ProductOk:= fl_ProductOk,
	state=> fillerMachine.dosingModule.state);
	
IF fillerMachine.dosingModule.state.error THEN
	IF fillerMachine.dosingModule.state.err_DosingCycle THEN
		xMBErr_CyklDoz:= TRUE;	
	END_IF
	IF fillerMachine.dosingModule.state.err_DosingModule THEN
		xMBErr_ModDoz_NOT_Rdy:= TRUE;
	END_IF
	IF fillerMachine.dosingModule.state.err_DryState THEN
		xMBErr_Brak_Plynu:= TRUE;
	END_IF
	IF fillerMachine.dosingModule.state.err_Tray THEN
		xMBErr_Rynienka:= TRUE;
	END_IF
	fillerMachine.dosingModule.drive.clr_error ();
	machine.state.startDosing:= FALSE;
END_IF	
	
(* ############################################################################################################## *)
(* ############################################################################################################## *)
fillerMachine.fillerModule.param.fillerON							:= xMBPar_FillerON;

fillerMachine.fillerModule.param.dosingON							:= xMBPar_DosingON;.
fillerMachine.fillerModule.param.pumpStartStop					:= xMB_PompaStartStop;
fillerMachine.fillerModule.param.spillwayCloseCycle				:= xMB_PrzelewCloseCycle;
fillerMachine.fillerModule.param.spillwayPressureDownEN			:= xSpillwayPressureDownEN;
fillerMachine.fillerModule.param.externalPump						:= xMB_ExtPompa_ON;

fillerMachine.fillerModule.param.centrON							:= xMB_Centrownik;
fillerMachine.fillerModule.param.centrCtrlCloseON					:= xMBPar_KontrCentrClose;
fillerMachine.fillerModule.param.centrDelayOFF					:= TRUE;
fillerMachine.fillerModule.param.flowmetersON						:= TRUE;
fillerMachine.fillerModule.param.nozzlesCount						:= WORD_TO_INT (wMB_NozzleCount);

fillerMachine.fillerModule.param.delayCentrDown					:= 0.0;
fillerMachine.fillerModule.param.delayNozzlesDown					:= WORD_TO_REAL (wMB_Op_WYL_CENTR)/ 10;
fillerMachine.fillerModule.param.delayNozzlesUpAfterFirstDose		:= WORD_TO_REAL (wMB_OpPodnWylewekPrzedCyklem)/ 100;
fillerMachine.fillerModule.param.delayNozzlesUpAfterDosin			:= WORD_TO_REAL (wMB_OpPodnWylewek)/ 100;

fillerMachine.fillerModule.param.CentrPos_Wait					:= WORD_TO_REAL (wMB_CENTR_Poz_Oczekiwania);
fillerMachine.fillerModule.param.CentrPos_Dosing					:= WORD_TO_REAL (wMB_CENTR_Poz_Chwytania);
fillerMachine.fillerModule.param.CentrDownSpeed					:= WORD_TO_REAL (wMB_CENTR_Speed_Opuszczanie);
fillerMachine.fillerModule.param.CentrUpSpeed						:= WORD_TO_REAL (wMB_CENTR_Speed_Podnoszenie);


fillerMachine.fillerModule.param.NozzlesPos_Wait					:= WORD_TO_REAL (wMB_NozzleMinPos);
fillerMachine.fillerModule.param.NozzlesPos_StartDosing			:= WORD_TO_REAL (wMB_NozzleMaxPos);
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
	trayInSensor:= xIn_TrayInSens,
	barierSensor:= xNozzleBarierOK,
	centerCloseSens:= xIn_CentrCloseSensor,
	initStatus:= machine.state.initializationStatus,
	testCycle:= xMB_FillerTestCycleRunning,
	prodEnd:= machine.state.finishProduction,
	pressureOK:= machine.tankVolume.state.tankPressureOK OR (NOT xMBPar_DosingON),
	containerOK:= TRUE,//machine.state.containerOK OR (NOT xMBPar_DosingON),
	liquidRefilling:= xMBPar_DosingStopDuringRefill AND xOut_ProductFeedingBuffertank,
	stopping:= machine.state.stoping,
	centerOnlyCheck:= (*ETH_EndProduction_PaxFeeder.endProdActive OR*) machine.state.startProduction,
 	param:= fillerMachine.fillerModule.param, 
	movePos_C1:= machine.MovePos_C1, 
	MovePos_Nozzle:= machine.MovePos_Nozzle, 
	tray:= machine.tray, 
	//spillway:= machine.spillway, 
	center:= machine.center,
	dosingModule:= fillerMachine.dosingModule, 
	pumpDryControl:= machine.pumpDryControl,
	inputValve:= machine.inputValve, 
	vN_ManifoldValve:= machine.vN_ManifoldValve,
	TankBuffer:= machine.TankBuffer,
	tankPressureLevel:= machine.tankVolume,
	lowlevelIgnore:= xTank_MB_IgnoreLowLevel,
	cycleCounter:= trawersingCycleCounter, 
	fillingCycleCounter:= machine.state.fillerCycleCounter,
	fl_ProductOk:= fl_ProductOk, 
	state=> fillerMachine.fillerModule.state);

IF fillerMachine.fillerModule.state.error THEN
	IF fillerMachine.fillerModule.state.err_AxisC THEN
		xMBErr_Centr:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_AxisNozzle THEN
		xMBErr_NozzleAxis:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_Barier THEN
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
		IF xNozzleBarierOK THEN
			xMBErr_Bariera:= TRUE;	
		END_IF
	END_IF
	IF fillerMachine.fillerModule.state.err_CentrClose THEN
		xMBErr_CentrBariera:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_DosingCycle THEN
		xMBErr_CyklDoz:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_DosingModule THEN
		xMBErr_ModDoz_NOT_Rdy:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_DryState THEN
		xMBErr_Brak_Plynu:= TRUE;
	END_IF
	IF fillerMachine.fillerModule.state.err_Tray THEN
		xMBErr_Rynienka:= TRUE;
	END_IF
	fillerMachine.fillerModule.drive.clr_error ();	
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
