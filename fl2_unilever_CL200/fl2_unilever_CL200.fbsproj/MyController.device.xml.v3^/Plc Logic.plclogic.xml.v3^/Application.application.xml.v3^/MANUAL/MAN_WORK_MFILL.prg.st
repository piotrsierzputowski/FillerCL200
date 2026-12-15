__METADATA__
{
  "v3Meta": {
    "objectGuid": "f62ede2b-62e5-45ad-b476-22f2b1a905f3",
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
PROGRAM MAN_WORK_MFILL
(*
	Purpose     : Handles filler manual mode: exit cleanup, dosing test, separators, drip tray, centring, inlet valve, cleaning, venting, conveyor.
	Called from : MAN_WORK
*)
VAR
	g_b_Flag_EN_MAN_WORKS: BOOL;
	g_b_DripTrayMove_EN: BOOL;
	g_b_Flag_EN1_MAN_WORKS: BOOL;
	F_TRIG_Manual_OFF: F_TRIG;
	g_b_Flag_MAN_Exit: BOOL;
	wMB_NozzleMinPos_Temp: WORD;
	TON_PulseOpenAllNozzle: TON;
	TON_PulseCloseAllNozzle: TON;
	
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* DOZOWNIK *)
(* ###################################################################################################################### *)
g_b_Flag_DryRunDisable:= FALSE;

(* ########################################################## *)
(* Opening the centring device after leaving manual mode *)
F_TRIG_Manual_OFF (CLK:= machine.state.manualMode, Q=> );
IF F_TRIG_Manual_OFF.Q THEN
	g_b_Flag_MAN_Exit:= TRUE;
END_IF
IF g_b_Flag_MAN_Exit    THEN
	
	xMBStop_CENTR:= FALSE;
	xMBStop_SepOut:= FALSE;

	xZnCleaning:= FALSE;
	xZnVenting:= FALSE;

	xMBRun_Cleaning:= FALSE;
	xMBStop_Cleaning:= FALSE;
	xMB_Cleaning:= FALSE;
	xMBRun_Vent:= FALSE;
	xMBStop_Vent:= FALSE;
	xMB_Vent_Start:= FALSE;
	xMB_Vent_Stop:= FALSE;
	
	xMB_AutoFillerTest:= FALSE;
	xMB_FillerTestCycleRunning:= FALSE;
	xMBRun_DosingTestMode:= FALSE;
	wMBRun_NozzleAxis.13 := FALSE;
	xMBRun_DosingCycleStart:= FALSE;
	wMBRun_NozzleAxis.14 := FALSE;
	xMBStop_DosingTestMode:= FALSE;
	wMBStop_NozzleAxis.13 := FALSE;
	xMBStop_DosingCycleStart:= FALSE;
	wMBStop_NozzleAxis.14 := FALSE;
		
	wMBRun_NozzleValves:= wMBRun_NozzleValves AND ( 2#1111_0000_0000_0000);
	wMBStop_NozzleValves:= wMBStop_NozzleValves AND ( 2#1111_0000_0000_0000);
	wMBRun_Valves:= wMBRun_Valves AND ( 2#1111_1111_1110_0001);
	wMBStop_Valves:= wMBStop_Valves AND ( 2#1111_1111_1110_0001);
	

	CLR_INIT ();
	machine.io.out.FlexStart:= FALSE;
	machine.io.out.FlexFastStart:= FALSE;
	machine.io.out.InputSep:= TRUE;
	
	xTank_Flag_MANUAL:= FALSE;
	xMB_SimEndBatch:= FALSE;
	
	machine.vA_MainInletValve.fastStop ();	
	machine.vD_inletDrainValve.fastStop ();	
	machine.vF_TankDrainValve.fastStop ();	
	machine.vH_sprayBollsValve.fastStop ();	
	machine.vI_sprayBollsValve.fastStop ();	
	machine.vT_CIPValve.fastStop ();	
	machine.vN_ManifoldValve.fastStop ();	
	machine.vO_ManifoldValve.fastStop ();	
	machine.vP_ManifoldValve.fastStop ();	
	machine.vR_ManifoldValve.fastStop ();	
	machine.vS_ManifoldValve.fastStop ();	
	machine.vJ1_collectorDrainValve.fastStop ();	
	machine.vJ2_collectorDrainValve.fastStop ();	
	machine.vJ_CleaningManifoldValve.fastStop ();	
	machine.vK_cleaningValve.fastStop ();	
	
	
	machine.state.convSlowModeForCleaning:= FALSE;
	fillerMachine.dosingModule.drive.stopModule ();
	fillerMachine.dosingModule.drive.init ();
	machine.sealingCleanValve.fastStop();
	
	xMB_PressureTankAutoClean:= FALSE;
	xMB_AutoCleaning:= FALSE;
	xMB_AutoVentingStart:= FALSE;
	xMB_BlowingAutoClean:= FALSE;
	xMB_NozzlesAutoClean:= FALSE;
	xMB_EmptyingTankAutoClean:= FALSE;

	g_b_Flag_MAN_Exit:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* DOZOWNIK *)
(* ###################################################################################################################### *)
xMBRun_MANUAL:= wMBRun_Manual.0;
xMBStop_MANUAL:= wMBStop_Manual.0;

xMB_MANUAL:= machine.state.manualMode;
(* ###################################### *)
(*Set MANUAL mode*)
IF xMBRun_MANUAL THEN
	machine.state.manualMode:= TRUE;
	xMBRun_MANUAL:= FALSE;
	wMBRun_Manual.0 := FALSE;
END_IF;

(* ###################################### *)
(*Clear MANUAL mode*)
IF xMBStop_MANUAL THEN
	machine.state.convSlowModeForCleaning:= FALSE;
	machine.state.manualMode:= FALSE;
	fillerMachine.dosingModule.drive.stopModule ();
	fillerMachine.dosingModule.drive.init ();
	CLR_INIT ();
	
	machine.vA_MainInletValve.fastStop ();	
	machine.vD_inletDrainValve.fastStop ();	
	machine.vF_TankDrainValve.fastStop ();	
	machine.vH_sprayBollsValve.fastStop ();	
	machine.vI_sprayBollsValve.fastStop ();	
	machine.vT_CIPValve.fastStop ();	
	machine.vN_ManifoldValve.fastStop ();	
	machine.vO_ManifoldValve.fastStop ();	
	machine.vP_ManifoldValve.fastStop ();	
	machine.vR_ManifoldValve.fastStop ();	
	machine.vS_ManifoldValve.fastStop ();	
	machine.vJ1_collectorDrainValve.fastStop ();	
	machine.vJ2_collectorDrainValve.fastStop ();	
	machine.vJ_CleaningManifoldValve.fastStop ();	
	machine.vK_cleaningValve.fastStop ();	
	
	xMBStop_MANUAL:= FALSE;
	wMBStop_Manual.0 := FALSE;
END_IF;

(* ###################################################################################################################### *)
(* ###################################### *)
g_b_Flag_EN_MAN_WORKS:= (NOT machine.state.active);
g_b_Flag_EN1_MAN_WORKS:=  (NOT machine.state.active);

(* ###################################################################################################################### *)


(* ###################################################################################################################### *)
xMBRun_DosingTestMode:= wMBRun_NozzleAxis.13;
xMBStop_DosingTestMode:= wMBStop_NozzleAxis.13;
(* ###################################### *)
(* Dosing test mode  Enable / Disable *)
IF ( g_b_Flag_EN1_MAN_WORKS AND xMBRun_DosingTestMode )THEN
	IF machine.config.safetySim THEN
		machine.state.initializationStatus:= TRUE;
	END_IF 
	xMB_AutoFillerTest:= TRUE;
	xMBRun_DosingTestMode:= FALSE;
	wMBRun_NozzleAxis.13 := FALSE;
ELSIF (NOT g_b_Flag_EN1_MAN_WORKS) AND xMBRun_DosingTestMode THEN
	xMBRun_DosingTestMode:= FALSE;
	wMBRun_NozzleAxis.13 := FALSE;
END_IF;
IF ( g_b_Flag_EN1_MAN_WORKS AND xMBStop_DosingTestMode) THEN
	xMB_AutoFillerTest:= FALSE;
	xMBStop_DosingTestMode:= FALSE;
	wMBStop_NozzleAxis.13 := FALSE;
END_IF;

(* ###################################################################################################################### *)
xMBRun_DosingCycleStart:= wMBRun_NozzleAxis.14;
xMBStop_DosingCycleStart:= wMBStop_NozzleAxis.14;
(* ###################################### *)
(* Dosing test mode  -  cycle start  *)
IF ( g_b_Flag_EN1_MAN_WORKS AND xMBRun_DosingCycleStart )THEN
	IF (NOT xMB_FillerTestCycleRunning) THEN
		xMB_FillerTestCycleRunning:= TRUE;
	END_IF
	xMBRun_DosingCycleStart:= FALSE;
	wMBRun_NozzleAxis.14 := FALSE;
ELSIF (NOT g_b_Flag_EN1_MAN_WORKS) AND xMBRun_DosingCycleStart THEN
	xMBRun_DosingCycleStart:= FALSE;
	wMBRun_NozzleAxis.14 := FALSE;
END_IF;
IF ( g_b_Flag_EN1_MAN_WORKS AND xMBStop_DosingCycleStart) THEN
	xMB_FillerTestCycleRunning:= FALSE;
	xMBStop_DosingCycleStart:= FALSE;
	wMBStop_NozzleAxis.14 := FALSE;
END_IF;

(* ###################################################################################################################### *)
xMBRun_SepOut:= wMBRun_Manual.6;
xMBStop_SepOut:= wMBStop_Manual.6;
(* ###################################### *)
xMB_SepOutFiller:= machine.io.out.OutputtSep;
(* ###################################### *)
(* Outlet separator - filler *)
IF ( g_b_Flag_EN_MAN_WORKS AND xMBRun_SepOut )THEN
	xMBRun_SepOut:= FALSE;
	machine.io.out.OutputtSep:= TRUE;
	wMBRun_Manual.6 := FALSE;
END_IF;
IF ( g_b_Flag_EN1_MAN_WORKS AND xMBStop_SepOut) THEN
	machine.io.out.OutputtSep:= FALSE;
	xMBStop_SepOut:= FALSE;
	wMBStop_Manual.6 := FALSE;
END_IF;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SepCheck:= wMBRun_Manual.3;
xMBStop_SepCheck:= wMBStop_Manual.3;
(* ###################################### *)
(* Check separator / inlet separator*)
xMB_SepInFiller:= machine.io.out.InputSep;
IF ( g_b_Flag_EN_MAN_WORKS AND xMBRun_SepCheck )THEN
	xMBRun_SepCheck:= FALSE;
	machine.io.out.InputSep:= TRUE;
	wMBRun_Manual.3 := FALSE;
END_IF;
IF ( g_b_Flag_EN1_MAN_WORKS AND xMBStop_SepCheck) THEN
	xMBRun_SepCheck:= FALSE;
	xMBStop_SepCheck:= FALSE;
	machine.io.out.InputSep:= FALSE;
	wMBStop_Manual.3 := FALSE;
END_IF;


(* ###################################################################################################################### *)
xMBRun_DRIP_TRAY:= wMBRun_Manual.11;
xMBStop_DRIP_TRAY:= wMBStop_Manual.11;
(* ###################################### *)
(* Drip tray  - filler *)
(* Nozzle position check *)
wMB_NozzleMinPos_Temp:= wMB_NozzleMinPos + 10;
IF (wMB_NozzleMinPos_Temp < 0) THEN
	wMB_NozzleMinPos_Temp:= 0;
END_IF

IF (g_W_Act_Pos_NOZZLE<= wMB_NozzleMinPos_Temp) OR xMBPar_NozzleMode THEN
	g_b_DripTrayMove_EN:= TRUE;
ELSE
	g_b_DripTrayMove_EN:= FALSE;
END_IF
IF (g_b_DripTrayMove_EN) THEN
	IF  g_b_Flag_EN_MAN_WORKS AND xMBRun_DRIP_TRAY THEN
		xMB_Ryn:= TRUE;
		xMBRun_DRIP_TRAY:= FALSE;
		machine.tray.fastStart ();
		wMBRun_Manual.11 := FALSE;
	END_IF;
	IF ( g_b_Flag_EN1_MAN_WORKS AND xMBStop_DRIP_TRAY) THEN
		xMB_Ryn:=FALSE;
		xMBStop_DRIP_TRAY:= FALSE;
		machine.tray.fastStop();
		wMBStop_Manual.11 := FALSE;
	END_IF;
ELSIF (NOT g_b_DripTrayMove_EN) THEN
	IF  g_b_Flag_EN_MAN_WORKS AND xMBRun_DRIP_TRAY THEN
		xMBRun_DRIP_TRAY:= FALSE;
		xMB_NozzleColision:= TRUE;
		wMBRun_Manual.11 := FALSE;
	END_IF;
	IF xMBStop_DRIP_TRAY THEN
		xMBStop_DRIP_TRAY:= FALSE;
		xMBRun_DRIP_TRAY:= FALSE;
		xMB_NozzleColision:= FALSE;
		wMBStop_Manual.11 := FALSE;
	END_IF
ELSE
	IF xMBRun_DRIP_TRAY THEN
		xMBRun_DRIP_TRAY:= FALSE;
		wMBRun_Manual.11 := FALSE;
	END_IF
	IF xMBStop_DRIP_TRAY THEN
		xMBStop_DRIP_TRAY:= FALSE;
		xMBRun_DRIP_TRAY:= FALSE;
		wMBRun_Manual.11 := FALSE;
		wMBStop_Manual.11 := FALSE;
	END_IF
END_IF


(* ###################################################################################################################### *)
(* ###################################### *)
xMBRun_CENTR_GD_EN:= wMBRun_Manual.9;
xMBStop_CENTR_GD_EN:= wMBStop_Manual.9;
(* ###################################### *)
(* Centring device -  up/down movement *)
IF  g_b_Flag_EN_MAN_WORKS AND xMBRun_CENTR_GD_EN  THEN
	g_b_Flag_CENTR_EN:= TRUE;
	xMB_Centr_GD_EN:= TRUE;
	xMBRun_CENTR_GD_EN:= FALSE;
	wMBRun_Manual.9 := FALSE;
	(* Blocking manual nozzle movement *)
	g_b_Flag_NOZZLE_GD_EN:= FALSE;
	xMB_Nozzle_GD_EN:= FALSE;
	xMBRun_NOZZLE_GD_EN:= FALSE;
	xMBStop_NOZZLE_GD_EN:= FALSE;

	(* Blocking the move to position *)
	CLR_MAN_GO_POS();
	wMBRun_Manual:= wMBRun_Manual AND ( 2#1111_1100_1111_1111);
	wMBStop_Manual:= wMBStop_Manual AND ( 2#1111_1100_1111_1111);
END_IF

IF  g_b_Flag_EN_MAN_WORKS AND xMBStop_CENTR_GD_EN THEN
	g_b_Flag_CENTR_EN:= FALSE;
	xMB_Centr_GD_EN:=FALSE;
	xMBStop_CENTR_GD_EN:= FALSE;
	wMBStop_Manual.9 := FALSE;
END_IF


IF machine.io.out.CentrEN AND machine.io.out.CentrDIR AND (NOT xNozzleBarrierOK)  AND (NOT xMBErr_LightCurtain) THEN
	g_b_Flag_CENTR_EN:= FALSE;
	xMB_Centr_GD_EN:=FALSE;
	xMBStop_CENTR_GD_EN:= FALSE;
	machine.io.out.CentrEN:= FALSE;
	wMBRun_Manual.9 := FALSE;
	wMBStop_Manual.9 := FALSE;
	(* Light curtain error *)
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

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_Disable_DryRun:= wMBRun_Disable.9;
xMBStop_Disable_DryRun:= wMBStop_Disable.9;
(* ###################################### *)
(* Dry run block  *)
IF xMBRun_Disable_DryRun THEN
	xMBRun_Disable_DryRun:= FALSE;
	xMB_DryRunBlockState:= TRUE;
	wMBRun_Disable.9 := FALSE;
END_IF

IF  xMBStop_Disable_DryRun THEN
	xMBStop_Disable_DryRun:= FALSE;
	xMBRun_Disable_DryRun:= FALSE;
	xMB_DryRunBlockState:= FALSE;
	wMBStop_Disable.9 := FALSE;
END_IF

IF (NOT g_b_Flag_DryRunDisable) AND xMB_DryRunBlockState THEN
	xMB_DryRunBlockState:= FALSE;
END_IF


(* ###################################################################################################################### *)
xMBRun_MainValve:= wMBRun_NozzleAxis.11;
xMBStop_MainValve:= wMBStop_NozzleAxis.11;
xMB_MainValve1:= machine.inputValve.state.out;
(* ###################################### *)
(* Inlet valve manual control  *)
IF xMBRun_MainValve THEN
	xMBRun_MainValve:= FALSE;
	machine.inputValve.fastStart ();
	wMBRun_NozzleAxis.11 := FALSE;
END_IF

IF  xMBStop_MainValve THEN
	xMBStop_MainValve:= FALSE;
	xMBRun_MainValve:= FALSE;
	wMBStop_NozzleAxis.11 := FALSE;
	wMBRun_NozzleAxis.11 := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

xMBRun_Cleaning:= wMBRun_Manual.12;
xMBStop_Cleaning:= wMBStop_Manual.12;
(* ###################################### *)
(* Cleaning *)
IF xMBRun_Cleaning THEN
	xMBRun_Cleaning:= FALSE;
	xMB_Cleaning:= TRUE;
	xZnCleaning:= TRUE;
	machine.inputValve.fastStart ();
	wMBRun_Manual.12 := FALSE;
END_IF

IF  xMBStop_Cleaning THEN
	xMBRun_Cleaning:= FALSE;
	xMBStop_Cleaning:= FALSE;
	xMB_Cleaning:= FALSE;
	xZnCleaning:= FALSE;
	wMBStop_Manual.12 := FALSE;
	wMBRun_Manual.12 := FALSE;
END_IF

(* ###################################################################################################################### *)
xMBRun_Vent:= wMBRun_Manual.1;
xMBStop_Vent:= wMBStop_Manual.1;
(* ###################################### *)
(* Venting *)
IF xMBRun_Vent THEN
	xMBRun_Vent:= FALSE;
	xMB_Vent_Start:= TRUE;
	xMB_Vent_Stop:= FALSE;
	xZnVenting:= TRUE;
	machine.inputValve.fastStart ();
	wMBRun_Manual.1 := FALSE;
END_IF

IF  xMBStop_Vent THEN
	xMBRun_Vent:= FALSE;
	xMBStop_Vent:= FALSE;
	xMB_Vent_Start:= FALSE;
	xMB_Vent_Stop:= FALSE;
	xZnVenting:= FALSE;
	wMBStop_Manual.1 := FALSE;
	wMBRun_Manual.1 := FALSE;
END_IF


(* ###################################################################################################################### *)
xMBRun_AutoVenting	:= wMBRun_Manual.2;
xMBStop_AutoVenting	:= wMBStop_Manual.2;


(* ###################################### *)
(* Venting *)
IF xMBRun_AutoVenting THEN
	IF (NOT xMB_EmptyingTankAutoClean) AND (NOT xMB_AutoCleaning) AND (NOT ETH_FL2ToFL1_ClnVentActive) THEN
		xMB_AutoVentingStart:= TRUE;
	END_IF
	xMBRun_AutoVenting:= FALSE;
	xMB_AutoVentingStop:= FALSE;
	wMBRun_Manual.2 := FALSE;
END_IF

IF  xMBStop_AutoVenting THEN
	xMBRun_AutoVenting:= FALSE;
	xMBStop_AutoVenting:= FALSE;
	xMB_AutoVentingStart:= FALSE;
	xMB_AutoVentingStop:= FALSE;
	wMBStop_Manual.2 := FALSE;
	wMBRun_Manual.2 := FALSE;
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
xMBRun_TRN:= wMBRun_Manual.7;
xMBStop_TRN:= wMBStop_Manual.7;
(* ###################################### *)
xMB_TRN:= machine.io.out.FlexStart;
(* ###################################### *)
(* FLEXLINK conveyor *)
IF ( (NOT machine.state.active) AND xMBRun_TRN) THEN
	xMBRun_TRN:= FALSE;
	machine.io.out.FlexStart:= TRUE;
	machine.io.out.FlexFastStart:= FALSE;
	xTestPaxFeeder:= TRUE;
	wMBRun_Manual.7 := FALSE;
END_IF;

IF ((NOT machine.state.active)  AND xMBStop_TRN) THEN
	xMBStop_TRN:= FALSE;
	machine.io.out.FlexStart:= FALSE;
	machine.io.out.FlexFastStart:= FALSE;
	xTestPaxFeeder:= FALSE;
	
	wMBStop_Manual.7 := FALSE;
END_IF



(* ###################################################################################################################### *)
xMBRun_SlowConveyorsAll				:= wMBRun_Cleaning.7;
xMBStop_SlowConveyorsAll			:= wMBStop_Cleaning.7;

(* ###################################### *)
xMB_SlowConveyorsAll:= machine.io.out.FlexStart AND machine.state.convSlowModeForCleaning;

(* ###################################### *)
(* FLEXLINK conveyor *)
IF ( (NOT machine.state.active) AND xMBRun_SlowConveyorsAll) THEN
	xMBRun_SlowConveyorsAll:= FALSE;
	machine.io.out.FlexStart:= TRUE;
	machine.io.out.FlexFastStart:= FALSE;
	machine.state.convSlowModeForCleaning:= TRUE;
	wMBRun_Cleaning.7 := FALSE;
END_IF;

IF ((NOT machine.state.active)  AND xMBStop_SlowConveyorsAll) THEN
	xMBStop_SlowConveyorsAll:= FALSE;
	machine.io.out.FlexStart:= FALSE;
	machine.io.out.FlexFastStart:= FALSE;
	machine.state.convSlowModeForCleaning:= FALSE;
	wMBStop_Cleaning.7 := FALSE;
END_IF

(* ###################################################################################################################### *)
xMBRun_CENTR:= wMBRun_Manual.13;
xMBStop_CENTR:= wMBStop_Manual.13;
xMB_Centr:= machine.center.state.out;
(* ###################################### *)
(* Centring device  - filler *)
IF  (g_b_Flag_EN_MAN_WORKS AND xMBRun_CENTR) THEN
	xMBRun_CENTR:= FALSE;
	machine.center.fastStart();
	wMBRun_Manual.13 := FALSE;
END_IF;
IF  (g_b_Flag_EN1_MAN_WORKS AND xMBStop_CENTR) THEN
	xMBStop_CENTR:= FALSE;
	machine.center.fastStop ();
	wMBStop_Manual.13 := FALSE;
END_IF;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Nozzle sealing valves *)
xMBRun_NozzleSealingCleanValve	:= wMBStr_SealingCleanValve.2;
xMBStop_NozzleSealingCleanValve	:= wMBStr_SealingCleanValve.3;
xMB_EZ_NozzleSealingCleanValve:= machine.io.out.NozzleSealingCleanValve;
IF (g_b_Flag_EN_MAN_WORKS AND  xMBRun_NozzleSealingCleanValve ) THEN
	xMBRun_NozzleSealingCleanValve:=FALSE;
	machine.sealingCleanValve.fastStart();
	wMBStr_SealingCleanValve.2 := FALSE;
END_IF
IF (g_b_Flag_EN_MAN_WORKS AND  xMBStop_NozzleSealingCleanValve ) THEN
	xMBStop_NozzleSealingCleanValve:=FALSE;
	machine.sealingCleanValve.fastStop();
	wMBStr_SealingCleanValve.3 := FALSE;
END_IF


