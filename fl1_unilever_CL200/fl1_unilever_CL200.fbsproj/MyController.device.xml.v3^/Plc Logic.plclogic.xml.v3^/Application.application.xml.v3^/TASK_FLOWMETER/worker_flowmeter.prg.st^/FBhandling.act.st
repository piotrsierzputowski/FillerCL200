__METADATA__
{
  "v3Meta": {
    "objectGuid": "02bd96c1-f77d-4570-964b-c8d418b28cf1",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// FIL-04: read the flow counters before the dosing FBs, so they decide on this cycle's values.
fillerMachine.HSCSimFlow[1]( HSC_REF_TM3:= HscSimple_8,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[2]( HSC_REF_TM3:= HscSimple_1,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[3]( HSC_REF_TM3:= HscSimple_2,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[4]( HSC_REF_TM3:= HscSimple_3,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[5]( HSC_REF_TM3:= HscSimple_4,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[6]( HSC_REF_TM3:= HscSimple_5,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[7]( HSC_REF_TM3:= HscSimple_6,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[8]( HSC_REF_TM3:= HscSimple_7,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );

fillerMachine.HSCSimFlow[9]( HSC_REF_TM3:= HscSimple_18,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[10]( HSC_REF_TM3:= HscSimple_11,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[11]( HSC_REF_TM3:= HscSimple_12,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[12]( HSC_REF_TM3:= HscSimple_13,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[13]( HSC_REF_TM3:= HscSimple_14,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[14]( HSC_REF_TM3:= HscSimple_15,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[15]( HSC_REF_TM3:= HscSimple_16,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[16]( HSC_REF_TM3:= HscSimple_17,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );

fillerMachine.HSCSimFlow[17]( HSC_REF_TM3:= HscSimple_28,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[18]( HSC_REF_TM3:= HscSimple_21,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[19]( HSC_REF_TM3:= HscSimple_22,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[20]( HSC_REF_TM3:= HscSimple_23,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );

fillerMachine.HSCSimFlow[21]( HSC_REF_TM3:= HscSimple_24,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[22]( HSC_REF_TM3:= HscSimple_25,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[23]( HSC_REF_TM3:= HscSimple_26,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[24]( HSC_REF_TM3:= HscSimple_27,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );

fillerMachine.HSCSimFlow[25]( HSC_REF_TM3:= HscSimple_38,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[26]( HSC_REF_TM3:= HscSimple_31,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[27]( HSC_REF_TM3:= HscSimple_32,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[28]( HSC_REF_TM3:= HscSimple_33,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[29]( HSC_REF_TM3:= HscSimple_34,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[30]( HSC_REF_TM3:= HscSimple_35,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[31]( HSC_REF_TM3:= HscSimple_36,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );
fillerMachine.HSCSimFlow[32]( HSC_REF_TM3:= HscSimple_37,	Enable:= xCntEnable,	Sync:= ,	CurrentValue=> );

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
// FIL-68: no leak detection while the pressure rises - the liquid, the air and the hoses are being compressed and the flowmeters count
TON_LeakPressureOk(IN:= machine.vN_V25_ManifoldValve.state.outOK AND machine.tankPressure.state.xPressureValueOk, PT:= timLeakPressure, Q=> , ET=> );

FOR idxNozzle:= 1 TO machine.config.iNozzleNumbers DO
	IF machine.fillerAutoVenting.state.firstNozzleTestCycles THEN
		IF idxNozzle = 1 THEN
	fillerMachine.nozzleDosing[idxNozzle].param.nozzleON				:= xMBPar_DosingON;
		ELSE
			fillerMachine.nozzleDosing[idxNozzle].param.nozzleON				:= FALSE;
		END_IF
	ELSE
		fillerMachine.nozzleDosing[idxNozzle].param.nozzleON				:= xMBPar_DosingON;
	END_IF	
	
	fillerMachine.nozzleDosing[idxNozzle].param.simON					:= FALSE;
	fillerMachine.nozzleDosing[idxNozzle].param.leakDetectionON			:= xMBPar_LeakDetection;
	fillerMachine.nozzleDosing[idxNozzle].param.simulateTimeCycle		:= WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;
	
	IF xMB_AutoVentingStart AND machine.fillerAutoVenting.state.firstNozzleTestCycles THEN
		fillerMachine.nozzleDosing[idxNozzle].param.totalDose				:= 1000;	
		fillerMachine.nozzleDosing[idxNozzle].param.dosingCorrFactor		:= 0.9;
	ELSIF xMB_AutoVentingStart AND NOT machine.fillerAutoVenting.state.firstNozzleTestCycles THEN
		fillerMachine.nozzleDosing[idxNozzle].param.totalDose				:= 1000;	
		fillerMachine.nozzleDosing[idxNozzle].param.dosingCorrFactor		:= 0.9;
	ELSE
	fillerMachine.nozzleDosing[idxNozzle].param.totalDose				:= rTotalDose;	
		fillerMachine.nozzleDosing[idxNozzle].param.dosingCorrFactor		:= rDosingCorrFactor;
	END_IF
	
	fillerMachine.nozzleDosing[idxNozzle].param.initialDose				:= rInitialDose;
	fillerMachine.nozzleDosing[idxNozzle].param.mainDose				:= rMainDose;
	fillerMachine.nozzleDosing[idxNozzle].param.nozzleCorrection			:= rNozzleCorr[idxNozzle];
	fillerMachine.nozzleDosing[idxNozzle].param.deficiencyDose			:= wMB_Plc_DeficiencyDose;
	fillerMachine.nozzleDosing[idxNozzle].param.delayCalcCorrection		:= rDosDelayCalcCorrection;
	fillerMachine.nozzleDosing[idxNozzle].param.delayCycle				:= rDosDelayCycle;
	fillerMachine.nozzleDosing[idxNozzle].param.maxTimeCycle			:= WORD_TO_REAL (wMB_Plc_DosMaxTimeCycle) / 100;
	fillerMachine.nozzleDosing[idxNozzle].param.leakDetectionLevel		:= rLeakLevel;
	fillerMachine.nozzleDosing[idxNozzle].param.leakDetectionFlow		:= rLeakFlow;
	fillerMachine.nozzleDosing[idxNozzle].param.leakDetectionDelay		:= timLeakDelay;
	// FIL-60: Burkert position change during dosing (HMI: band in 0.1 % of the dose, offset in 0.1 % of the stroke)
	fillerMachine.nozzleDosing[idxNozzle].param.posValveLowFlow			:= WORD_TO_REAL(wMB_TotalDosePercentageLowFlow) / 1000;
	fillerMachine.nozzleDosing[idxNozzle].param.posValveHighFlow		:= WORD_TO_REAL(wMB_TotalDosePercentageHighFlow) / 1000;
	fillerMachine.nozzleDosing[idxNozzle].param.posValveOffset			:= WORD_TO_REAL(wMB_BurkertHighFlowOffset);

	fillerMachine.nozzleDosing[idxNozzle].drive(
	enable:= machine.state.emergencyDelayed, 
	extError:= machine.state.globalAlarm, 
	initStatus:= machine.state.initializationStatus, 
	disableLeakDetection:= (machine.packML_u2.state.workMode.cleaning AND machine.packML_u2.state.workState.execute) OR
								(machine.packML_u2.state.workMode.venting AND machine.packML_u2.state.workState.execute) OR
								(machine.packML_u2.state.workMode.emptying AND machine.packML_u2.state.workState.execute) OR
									machine.state.clearing OR xMB_AutoVentingStart OR (NOT TON_LeakPressureOk.Q),
	volumeMeasureBuffertank		:= rVolumeMeasureBuffertank_L,
	pressureMeasureBuffertank	:= rPressureMeasureBuffertank_Bar,
	venting:= xMB_AutoVentingStart,
	param:= fillerMachine.nozzleDosing[idxNozzle].param, 
	twin_rLeak:= SEL(idxNozzle = twin_iLeakNozzle, 0.0, twin_rLeakFlow),
	HSCSimFlow:= fillerMachine.HSCSimFlow[idxNozzle], 
	nozzleValve:= machine.io.out.Nozzle[idxNozzle], 
	pos_valve:= machine.vBurkPos[idxNozzle],
	state=> fillerMachine.nozzleDosing[idxNozzle].state);

END_FOR

(* ###################################################################################################################### *)

fillermachine.HSCDensity (F_Enable:=TRUE,	HSC_REF_TM3:=FrequencyMeter_0);
// OLD density ...CurrentValue)/100*12;	-- FlowMeater (max freq = 10000, value max = 1,2) check at line L1, L5, L7, L8, L9
// NEW density ...CurrentValue); 		-- FlowMeater (max freq = 5000, value max = 5,0) check at line L2, L3, L4, L6, L10, L12 
fillermachine.Density := DINT_TO_REAL(fillerMachine.HSCDensity.CurrentValue);
xMB_Density:=REAL_TO_WORD(fillermachine.Density);
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
