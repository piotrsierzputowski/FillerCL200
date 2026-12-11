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
VAR
	g_b_Zn_EN_MAN_WORKS: BOOL;
	g_b_Zn_Internal_CENTR_EN: BOOL;
	TON_Ruch_Centr_Man: TON;
	g_b_Ruch_Ryn_EN: BOOL;
	g_b_Zn_EN1_MAN_WORKS: BOOL;
	F_TRIG_Manual_OFF: F_TRIG;
	g_b_Zn_MAN_Exit: BOOL;
	wMB_NozzleMinPos_Temp: WORD;
	TON_PulseOpenAllNozzle: TON;
	TON_PulseCloseAllNozzle: TON;
	
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* DOZOWNIK *)
(* ###################################################################################################################### *)
g_b_Zn_SuchoBiegDisable:= FALSE;

(* ########################################################## *)
(* Otwieranie centrownika po wyjsciu z trybu manualnego *)
F_TRIG_Manual_OFF (CLK:= machine.state.manualMode, Q=> );
IF F_TRIG_Manual_OFF.Q THEN
	g_b_Zn_MAN_Exit:= TRUE;
END_IF
IF g_b_Zn_MAN_Exit    THEN
	
	xMBStop_CENTR:= FALSE;
	//machine.center.init ();
	xMBStop_Sep_WY:= FALSE;

	xZnCleaning:= FALSE;
	xZnVenting:= FALSE;

	xMBRun_Cleaning:= FALSE;
	xMBStop_Cleaning:= FALSE;
	xMB_Cleaning:= FALSE;
	xMBRun_Odp:= FALSE;
	xMBStop_Odp:= FALSE;
	xMB_Odp_Start:= FALSE;
	xMB_Odp_Stop:= FALSE;
	
	xMB_AutoFillerTest:= FALSE;
	xMB_FillerTestCycleRunning:= FALSE;
	xMBRun_TrybPracyTestDozow:= FALSE;
	R40057:= R40057 AND ( 2#1101_1111_1111_1111);
	xMBRun_CyklDozowStart:= FALSE;
	R40057:= R40057 AND ( 2#1011_1111_1111_1111);
	xMBStop_TrybPracyTestDozow:= FALSE;
	R40058:= R40058 AND ( 2#1101_1111_1111_1111);
	xMBStop_CyklDozowStart:= FALSE;
	R40058:= R40058 AND ( 2#1011_1111_1111_1111);

	R40063:= R40063 AND ( 2#1111_0000_0000_0000);
	R40064:= R40064 AND ( 2#1111_0000_0000_0000);
	R40068:= R40068 AND ( 2#1111_1111_1110_0001);
	R40069:= R40069 AND ( 2#1111_1111_1110_0001);
	

	CLR_INIT ();
	xOut_FlexStart:= FALSE;
	xOut_FlexFastStart:= FALSE;
	xOut_InputSep:= TRUE;
	
	xTank_Zn_MANUAL:= FALSE;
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
	machine.vJ1_colectorDrainValve.fastStop ();	
	machine.vJ2_colectorDrainValve.fastStop ();	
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
	xMB_NozzlesAutoVenting:= FALSE;
	xMB_EmptyingTankAutoClean:= FALSE;

	g_b_Zn_MAN_Exit:= FALSE;
END_IF

(* ###################################################################################################################### *)
(* DOZOWNIK *)
(* ###################################################################################################################### *)
xMBRun_MANUAL:= R40055.0;
xMBStop_MANUAL:= R40056.0;

xMB_MANUAL:= machine.state.manualMode;
(* ###################################### *)
(*Ustawianie trybu MANUAL*)
IF xMBRun_MANUAL THEN
	machine.state.manualMode:= TRUE;
	xMBRun_MANUAL:= FALSE;
	R40055:= R40055 AND ( 2#1111_1111_1111_1110);
END_IF;

(* ###################################### *)
(*Kasowanie trybu MANUAL*)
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
	machine.vJ1_colectorDrainValve.fastStop ();	
	machine.vJ2_colectorDrainValve.fastStop ();	
	machine.vJ_CleaningManifoldValve.fastStop ();	
	machine.vK_cleaningValve.fastStop ();	
	
	xMBStop_MANUAL:= FALSE;
	R40056:= R40056 AND ( 2#1111_1111_1111_1110);
END_IF;

(* ###################################################################################################################### *)
(* ###################################### *)
//g_b_Zn_EN_MAN_WORKS:= machine.state.manualMode AND (NOT machine.state.active);
g_b_Zn_EN_MAN_WORKS:= (NOT machine.state.active);
g_b_Zn_EN1_MAN_WORKS:=  (NOT machine.state.active);

(* ###################################################################################################################### *)


(* ###################################################################################################################### *)
xMBRun_TrybPracyTestDozow:= R40057.13;
xMBStop_TrybPracyTestDozow:= R40058.13;
(* ###################################### *)
(* Tryb testowy dozownika  Enable / Disable *)
IF ( g_b_Zn_EN1_MAN_WORKS AND xMBRun_TrybPracyTestDozow )THEN
	IF machine.config.safetySim THEN
		machine.state.initializationStatus:= TRUE;
	END_IF 
	xMB_AutoFillerTest:= TRUE;
	xMBRun_TrybPracyTestDozow:= FALSE;
	R40057:= R40057 AND ( 2#1101_1111_1111_1111);
ELSIF (NOT g_b_Zn_EN1_MAN_WORKS) AND xMBRun_TrybPracyTestDozow THEN
	xMBRun_TrybPracyTestDozow:= FALSE;
	R40057:= R40057 AND ( 2#1101_1111_1111_1111);
END_IF;
IF ( g_b_Zn_EN1_MAN_WORKS AND xMBStop_TrybPracyTestDozow) THEN
	xMB_AutoFillerTest:= FALSE;
	xMBStop_TrybPracyTestDozow:= FALSE;
	R40058:= R40058 AND ( 2#1101_1111_1111_1111);
END_IF;

(* ###################################################################################################################### *)
xMBRun_CyklDozowStart:= R40057.14;
xMBStop_CyklDozowStart:= R40058.14;
(* ###################################### *)
(* Tryb testowy dozownika  -  start cyklu  *)
IF ( g_b_Zn_EN1_MAN_WORKS AND xMBRun_CyklDozowStart )THEN
	(*IF xMB_CyklTestDozownika_EN AND (NOT xMB_FillerTestCycleRunning) THEN
		xMB_FillerTestCycleRunning:= TRUE;
	END_IF*)
	IF (NOT xMB_FillerTestCycleRunning) THEN
		xMB_FillerTestCycleRunning:= TRUE;
	END_IF
	xMBRun_CyklDozowStart:= FALSE;
	R40057:= R40057 AND ( 2#1011_1111_1111_1111);
ELSIF (NOT g_b_Zn_EN1_MAN_WORKS) AND xMBRun_CyklDozowStart THEN
	xMBRun_CyklDozowStart:= FALSE;
	R40057:= R40057 AND ( 2#1011_1111_1111_1111);
END_IF;
IF ( g_b_Zn_EN1_MAN_WORKS AND xMBStop_CyklDozowStart) THEN
	xMB_FillerTestCycleRunning:= FALSE;
	xMBStop_CyklDozowStart:= FALSE;
	R40058:= R40058 AND ( 2#1011_1111_1111_1111);
END_IF;

(* ###################################################################################################################### *)
xMBRun_Sep_WY:= R40055.6;
xMBStop_Sep_WY:= R40056.6;
(* ###################################### *)
xMB_SepWyNal:= xOut_OutputtSep;
(* ###################################### *)
(* Separator wyjsciowy - nalewarka *)
IF ( g_b_Zn_EN_MAN_WORKS AND xMBRun_Sep_WY )THEN
	xMBRun_Sep_WY:= FALSE;
	xOut_OutputtSep:= TRUE;
	R40055:= R40055 AND ( 2#1111_1111_1011_1111);
END_IF;
IF ( g_b_Zn_EN1_MAN_WORKS AND xMBStop_Sep_WY) THEN
	xOut_OutputtSep:= FALSE;
	xMBStop_Sep_WY:= FALSE;
	R40056:= R40056 AND ( 2#1111_1111_1011_1111);
END_IF;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_SepSpr:= R40055.3;
xMBStop_SepSpr:= R40056.3;
(* ###################################### *)
(* Separator sprawdzajacy / Separator wejsciowy*)
xMB_SepWeNal:= xOut_InputSep;
IF ( g_b_Zn_EN_MAN_WORKS AND xMBRun_SepSpr )THEN
	xMBRun_SepSpr:= FALSE;
	xOut_InputSep:= TRUE;
	R40055:= R40055 AND ( 2#1111_1111_1111_0111);
END_IF;
IF ( g_b_Zn_EN1_MAN_WORKS AND xMBStop_SepSpr) THEN
	xMBRun_SepSpr:= FALSE;
	xMBStop_SepSpr:= FALSE;
	xOut_InputSep:= FALSE;
	R40056:= R40056 AND ( 2#1111_1111_1111_0111);
END_IF;


(* ###################################################################################################################### *)
xMBRun_RYN:= R40055.11;
xMBStop_RYN:= R40056.11;
(* ###################################### *)
(* Rynienka  - nalewarka *)
(* Sprawdzenie pozycji  wylewek *)
wMB_NozzleMinPos_Temp:= wMB_NozzleMinPos + 10;
IF (wMB_NozzleMinPos_Temp < 0) THEN
	wMB_NozzleMinPos_Temp:= 0;
END_IF

IF (g_W_Act_Pos_WYL<= wMB_NozzleMinPos_Temp) OR xMBPar_NozzleMode THEN
	g_b_Ruch_Ryn_EN:= TRUE;
ELSE
	g_b_Ruch_Ryn_EN:= FALSE;
END_IF
IF (g_b_Ruch_Ryn_EN) THEN
	IF  g_b_Zn_EN_MAN_WORKS AND xMBRun_RYN THEN
		xMB_Ryn:= TRUE;
		xMBRun_RYN:= FALSE;
		machine.tray.fastStart ();
		R40055:= R40055 AND ( 2#1111_0111_1111_1111);
	END_IF;
	IF ( g_b_Zn_EN1_MAN_WORKS AND xMBStop_RYN) THEN
		xMB_Ryn:=FALSE;
		xMBStop_RYN:= FALSE;
		machine.tray.fastStop();
		R40056:= R40056 AND ( 2#1111_0111_1111_1111);
	END_IF;
ELSIF (NOT g_b_Ruch_Ryn_EN) THEN
	IF  g_b_Zn_EN_MAN_WORKS AND xMBRun_RYN THEN
		xMBRun_RYN:= FALSE;
		xMB_NozzleColision:= TRUE;
		R40055:= R40055 AND ( 2#1111_0111_1111_1111);
	END_IF;
	IF xMBStop_RYN THEN
		xMBStop_RYN:= FALSE;
		xMBRun_RYN:= FALSE;
		xMB_NozzleColision:= FALSE;
		R40056:= R40056 AND ( 2#1111_0111_1111_1111);
	END_IF
ELSE
	IF xMBRun_RYN THEN
		xMBRun_RYN:= FALSE;
		R40055:= R40055 AND ( 2#1111_0111_1111_1111);
	END_IF
	IF xMBStop_RYN THEN
		xMBStop_RYN:= FALSE;
		xMBRun_RYN:= FALSE;
		R40055:= R40055 AND ( 2#1111_0111_1111_1111);
		R40056:= R40056 AND ( 2#1111_0111_1111_1111);
	END_IF
END_IF


(* ###################################################################################################################### *)
(* ###################################### *)
xMBRun_CENTR_GD_EN:= R40055.9;
xMBStop_CENTR_GD_EN:= R40056.9;
(* ###################################### *)
(* Centrownik -  obsluga ruchu gora-dol *)
IF  g_b_Zn_EN_MAN_WORKS AND xMBRun_CENTR_GD_EN (*AND xIn_TrayInSens*) THEN
	g_b_Zn_CENTR_EN:= TRUE;
	xMB_Centr_GD_EN:= TRUE;
	xMBRun_CENTR_GD_EN:= FALSE;
	R40055:= R40055 AND ( 2#1111_1101_1111_1111);
	(* Zablokowanie ruchu recznego wylewek *)
	g_b_Zn_WYL_GD_EN:= FALSE;
	xMB_Wyl_GD_EN:= FALSE;
	xMBRun_WYL_GD_EN:= FALSE;
	xMBStop_WYL_GD_EN:= FALSE;

	(* Zablokowanie ruchu na pozycje *)
	CLR_MAN_GO_POS();
	R40055:= R40055 AND ( 2#1111_1100_1111_1111);
	R40056:= R40056 AND ( 2#1111_1100_1111_1111);
END_IF

IF  g_b_Zn_EN_MAN_WORKS AND xMBStop_CENTR_GD_EN THEN
	g_b_Zn_CENTR_EN:= FALSE;
	xMB_Centr_GD_EN:=FALSE;
	xMBStop_CENTR_GD_EN:= FALSE;
	R40056:= R40056 AND ( 2#1111_1101_1111_1111);
END_IF


IF xOut_CentrEN AND xOut_CentrDIR AND (NOT xNozzleBarierOK)  AND (NOT xMBErr_Bariera) THEN
	g_b_Zn_CENTR_EN:= FALSE;
	xMB_Centr_GD_EN:=FALSE;
	xMBStop_CENTR_GD_EN:= FALSE;
	xOut_CentrEN:= FALSE;
	R40055:= R40055 AND ( 2#1111_1101_1111_1111);
	R40056:= R40056 AND ( 2#1111_1101_1111_1111);
	(* Blad bariery *)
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

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBRun_Disable_SuchoBieg:= R40059.9;
xMBStop_Disable_SuchoBieg:= R40060.9;
(* ###################################### *)
(* Blokada sucho biegu  *)
IF xMBRun_Disable_SuchoBieg THEN
	xMBRun_Disable_SuchoBieg:= FALSE;
	xMB_BlokadaSuchoBieguState:= TRUE;
	R40059:= R40059 AND ( 2#1111_1101_1111_1111);
	(*g_b_Zn_SuchoBiegDisable:= TRUE;*)
END_IF

(*IF ( g_b_Zn_EN1_MAN_WORKS AND xMBStop_Mieszadlo) THEN*)
IF  xMBStop_Disable_SuchoBieg THEN
	xMBStop_Disable_SuchoBieg:= FALSE;
	xMBRun_Disable_SuchoBieg:= FALSE;
	xMB_BlokadaSuchoBieguState:= FALSE;
	R40060:= R40060 AND ( 2#1111_1101_1111_1111);
	(*g_b_Zn_SuchoBiegDisable:= FALSE;*)
END_IF

IF (NOT g_b_Zn_SuchoBiegDisable) AND xMB_BlokadaSuchoBieguState THEN
	xMB_BlokadaSuchoBieguState:= FALSE;
END_IF


(* ###################################################################################################################### *)
xMBRun_MainZawor:= R40057.11;
xMBStop_MainZawor:= R40058.11;
xMB_MainZawor1:= machine.inputValve.state.out;
(* ###################################### *)
(* Zawor wejsciowy sterowanie reczne  *)
IF xMBRun_MainZawor THEN
	xMBRun_MainZawor:= FALSE;
	machine.inputValve.fastStart ();
	R40057:= R40057 AND ( 2#1111_0111_1111_1111);
END_IF

IF  xMBStop_MainZawor THEN
	xMBStop_MainZawor:= FALSE;
	xMBRun_MainZawor:= FALSE;
	R40058:= R40058 AND ( 2#1111_0111_1111_1111);
	R40057:= R40057 AND ( 2#1111_0111_1111_1111);
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

xMBRun_Cleaning:= R40055.12;
xMBStop_Cleaning:= R40056.12;
(* ###################################### *)
(* Mycie *)
IF xMBRun_Cleaning THEN
(*IF xMBRun_Cleaning AND (NOT  g_b_IN_SCHO_BIEG_STATE)  THEN*)
	xMBRun_Cleaning:= FALSE;
	xMB_Cleaning:= TRUE;
	xZnCleaning:= TRUE;
	machine.inputValve.fastStart ();
	//machine.spillway.fastStart ();
	R40055:= R40055 AND ( 2#1110_1111_1111_1111);
END_IF

IF  xMBStop_Cleaning THEN
	xMBRun_Cleaning:= FALSE;
	xMBStop_Cleaning:= FALSE;
	xMB_Cleaning:= FALSE;
	xZnCleaning:= FALSE;
	R40056:= R40056 AND ( 2#1110_1111_1111_1111);
	R40055:= R40055 AND ( 2#1110_1111_1111_1111);
END_IF

(* ###################################################################################################################### *)
xMBRun_Odp:= R40055.1;
xMBStop_Odp:= R40056.1;
(* ###################################### *)
(* Odpowietrzanie *)
IF xMBRun_Odp THEN
(*IF xMBRun_Odp AND (NOT  g_b_IN_SCHO_BIEG_STATE) THEN*)
	xMBRun_Odp:= FALSE;
	xMB_Odp_Start:= TRUE;
	xMB_Odp_Stop:= FALSE;
	xZnVenting:= TRUE;
	machine.inputValve.fastStart ();
	//machine.spillway.fastStart ();
	R40055:= R40055 AND ( 2#1111_1111_1111_1101);
END_IF

IF  xMBStop_Odp THEN
	xMBRun_Odp:= FALSE;
	xMBStop_Odp:= FALSE;
	xMB_Odp_Start:= FALSE;
	xMB_Odp_Stop:= FALSE;
	xZnVenting:= FALSE;
	R40056:= R40056 AND ( 2#1111_1111_1111_1101);
	R40055:= R40055 AND ( 2#1111_1111_1111_1101);
END_IF


(* ###################################################################################################################### *)
xMBRun_AutoVenting	:= R40055.2;
xMBStop_AutoVenting	:= R40056.2;


(* ###################################### *)
(* Odpowietrzanie *)
IF xMBRun_AutoVenting THEN
	IF (NOT xMB_EmptyingTankAutoClean) AND (NOT xMB_AutoCleaning) AND (NOT ETH_FL2ToFL1_ClnVentActive) THEN
		xMB_AutoVentingStart:= TRUE;
	END_IF
	xMBRun_AutoVenting:= FALSE;
	xMB_AutoVentingStop:= FALSE;
	R40055:= R40055 AND ( 2#1111_1111_1111_1011);
END_IF

IF  xMBStop_AutoVenting THEN
	xMBRun_AutoVenting:= FALSE;
	xMBStop_AutoVenting:= FALSE;
	xMB_AutoVentingStart:= FALSE;
	xMB_AutoVentingStop:= FALSE;
	R40056:= R40056 AND ( 2#1111_1111_1111_1011);
	R40055:= R40055 AND ( 2#1111_1111_1111_1011);
END_IF


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)

(* ###################################################################################################################### *)
xMBRun_TRN:= R40055.7;
xMBStop_TRN:= R40056.7;
(* ###################################### *)
xMB_TRN:= xOut_FlexStart;
(* ###################################### *)
(* Transporter FLEXLINK *)
IF ( (NOT machine.state.active) AND xMBRun_TRN) THEN
	xMBRun_TRN:= FALSE;
	xOut_FlexStart:= TRUE;
	xOut_FlexFastStart:= FALSE;
	xTestPaxFeeder:= TRUE;
	R40055:= R40055 AND ( 2#1111_1111_0111_1111);
END_IF;

IF ((NOT machine.state.active)  AND xMBStop_TRN) THEN
	xMBStop_TRN:= FALSE;
	xOut_FlexStart:= FALSE;
	xOut_FlexFastStart:= FALSE;
	xTestPaxFeeder:= FALSE;
	
	R40056:= R40056 AND ( 2#1111_1111_0111_1111);
END_IF



(* ###################################################################################################################### *)
xMBRun_SlowConveyorsAll				:= R40081.7;
xMBStop_SlowConveyorsAll			:= R40082.7;

(* ###################################### *)
xMB_SlowConveyorsAll:= xOut_FlexStart AND machine.state.convSlowModeForCleaning;

(* ###################################### *)
(* Transporter FLEXLINK *)
IF ( (NOT machine.state.active) AND xMBRun_SlowConveyorsAll) THEN
	xMBRun_SlowConveyorsAll:= FALSE;
	xOut_FlexStart:= TRUE;
	xOut_FlexFastStart:= FALSE;
	machine.state.convSlowModeForCleaning:= TRUE;
	R40081:= R40081 AND ( 2#1111_1111_0111_1111);
END_IF;

IF ((NOT machine.state.active)  AND xMBStop_SlowConveyorsAll) THEN
	xMBStop_SlowConveyorsAll:= FALSE;
	xOut_FlexStart:= FALSE;
	xOut_FlexFastStart:= FALSE;
	machine.state.convSlowModeForCleaning:= FALSE;
	R40082:= R40082 AND ( 2#1111_1111_0111_1111);
END_IF

(* ###################################################################################################################### *)
xMBRun_CENTR:= R40055.13;
xMBStop_CENTR:= R40056.13;
xMB_Centr:= machine.center.state.out;
(* ###################################### *)
(* Centrownik  - nalewarka *)
IF  (g_b_Zn_EN_MAN_WORKS AND xMBRun_CENTR) THEN
	xMBRun_CENTR:= FALSE;
	machine.center.fastStart();
	R40055:= R40055 AND ( 2#1101_1111_1111_1111);
END_IF;
IF  (g_b_Zn_EN1_MAN_WORKS AND xMBStop_CENTR) THEN
	xMBStop_CENTR:= FALSE;
	machine.center.fastStop ();
	R40056:= R40056 AND ( 2#1101_1111_1111_1111);
END_IF;

(*
(*Wylewki*)
xMBRun_OpenAllNozzles:=R40081.15;
xMBRun_CloseAllNozzles:=R40082.15;
IF (g_b_Zn_EN_MAN_WORKS AND  xMBRun_OpenAllNozzles ) THEN
	xMBRun_OpenAllNozzles:=FALSE;
	fillerMachine.modbusMaster.ControlsToCpus.openAllNozzles();
	R40081:= R40081 AND ( 2#0111_1111_1111_1111);
END_IF
IF (g_b_Zn_EN_MAN_WORKS AND  xMBRun_CloseAllNozzles ) THEN
	xMBRun_CloseAllNozzles:=FALSE;
	fillerMachine.modbusMaster.ControlsToCpus.closeAllNozzles();
	R40082:= R40082 AND ( 2#0111_1111_1111_1111);
END_IF
*)

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* Zawory uszczelniające wylewki *)
xMBRun_NozzleSealingCleanValve	:= R40083.2;
xMBStop_NozzleSealingCleanValve	:= R40083.3;
xMB_EZ_NozzleSealingCleanValve:= xOut_NozzleSealingCleanValve;
IF (g_b_Zn_EN_MAN_WORKS AND  xMBRun_NozzleSealingCleanValve ) THEN
	xMBRun_NozzleSealingCleanValve:=FALSE;
	machine.sealingCleanValve.fastStart();
	R40083:= R40083 AND ( 2#1111_1111_1111_1011);
END_IF
IF (g_b_Zn_EN_MAN_WORKS AND  xMBStop_NozzleSealingCleanValve ) THEN
	xMBStop_NozzleSealingCleanValve:=FALSE;
	machine.sealingCleanValve.fastStop();
	R40083:= R40083 AND ( 2#1111_1111_1111_0111);
END_IF


