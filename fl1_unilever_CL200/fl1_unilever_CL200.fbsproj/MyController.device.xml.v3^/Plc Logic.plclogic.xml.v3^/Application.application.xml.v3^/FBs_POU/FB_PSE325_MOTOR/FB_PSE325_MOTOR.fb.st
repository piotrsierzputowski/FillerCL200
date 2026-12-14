__METADATA__
{
  "v3Meta": {
    "objectGuid": "5854e924-fb8d-4023-850d-ab3e768e1a59",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {
      "_3S.CoDeSys.LanguageModelManager.BuildProperty": "<?xml version=\"1.0\" encoding=\"utf-8\"?><Single xml:space=\"preserve\" Type=\"{24568a24-c491-472c-a21f-ee5d33859fab}\" Method=\"IArchivable\"><Single Name=\"MemoryReserveForOnlineChange\" Type=\"int\">0</Single><Single Name=\"ExcludeFromBuild\" Type=\"bool\">False</Single><Single Name=\"External\" Type=\"bool\">False</Single><Single Name=\"EnableSystemCall\" Type=\"bool\">False</Single><Single Name=\"CompilerDefines\" Type=\"string\"></Single><Single Name=\"LinkAlways\" Type=\"bool\">False</Single><Array Name=\"Undefines\" Type=\"string\" /></Single>"
    },
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION_BLOCK FB_PSE325_MOTOR
VAR_INPUT
	enable: BOOL;
	alarm: BOOL;
	jogCw: BOOL;
	jogCcw: BOOL;
	param: PSE_MOTOR_PARAM;
	iConnectionID: UINT;
	i_sDriveName: STRING(INT#255);
	i_iDynamicTextNumber: INT;
	///dojazd bez petli - jak w oryginale (CW 0x54)
	bNoLoop: BOOL := TRUE;
	///wpisuj pos/negMoveLimit do napedu (Par. 36/38)
	bWriteLimits: BOOL := TRUE;
	///homeSetup zapisuje parametry do EEPROM (Par. 113)
	bSaveHome: BOOL := TRUE;
	///tolerancja osiagniecia pozycji [inc]
	diPosTol: DINT := 10;
	///maks. czas ruchu
	tMoveTimeout: TIME := T#240S;
	///maks. czas operacji na parametrze
	tParTimeout: TIME := T#5S;
	///min. czas reakcji napedu (> RPI)
	tSettle: TIME := T#200MS;
	///czas na restart napedu (Par. 113 = -6)
	tRebootTime: TIME := T#15S;
	///opoznienie kontroli komunikacji po starcie
	tStartupDelay: TIME := T#30S;
END_VAR
VAR_OUTPUT
	state: PSE_MOTOR_STATE;
	///gotowy na rozkaz
	xReady: BOOL;
	///krok maszyny stanow
	eStep: E_PSE325_State;
	///przyczyna bledu / odrzucenia
	eErrorId: E_PSE325_Error;
	///kod bledu interfejsu parametrow
	uiParErrCode: UINT;
	///parametr, ktorego dotyczy blad
	uiErrPNU: UINT;
	///biezace ostrzezenie
	sWarningText: STRING(INT#255);
END_VAR
VAR_IN_OUT
	homeSetUpDone: BOOL;
	statusWord: WORD;
	controlWord: WORD;
	actualPosL: WORD;
	actualPosH: WORD;
	targetPosL: WORD;
	targetPosH: WORD;
	input: PSE_InternalInputDrivePse_Type;
	output: PSE_InternalOutputDrivePse_Type;
END_VAR
VAR
	firstRun: BOOL := TRUE;
	TON_FirstRun: TON;
	bStartupDone: BOOL;
	///podglad aktywnego rozkazu -> state.cmd
	cmd: PseCmd_Type;
	bRatioOk: BOOL;
	///inkrementy na mm (ze znakiem kierunku)
	rIncPerMm: REAL := 1.0;
	bLimitsDefined: BOOL;
	bLimitsValid: BOOL;
	///limity aktywne dopiero po bazowaniu
	bLimitsActive: BOOL;
	///kopia wyslanej konfiguracji
	stParSent: PSE_MOTOR_PARAM;
	bParamChanged: BOOL;
	bConfigDone: BOOL;
	bReadyCore: BOOL;
	diActualPos: DINT;
	diTarget: DINT;
	diTargetOut: DINT;
	///1 = ruch, 2 = homeSetup (czeka na konfiguracje)
	iPending: INT;
	rPendingPos: REAL;
	///slowo sterujace wysylane do napedu
	wCtrl: WORD;
	wJogPlus: WORD;
	wJogMinus: WORD;
	bJogPos: BOOL;
	bJogNeg: BOOL;
	bJogActivePos: BOOL;
	bJogActiveNeg: BOOL;
	eStepPrev: E_PSE325_State;
	bWaitState: BOOL;
	fbTimeout: TON;
	fbParTmo: TON;
	fbSettle: TON;
	fbLong: TON;
	fbPar: FB_PSE325_ParIf;
	bParExec: BOOL;
	eParAK: PseRequestIdent_enum;
	eParPNU: PseParamNumber_enum;
	diParVal: DINT;
	iRes: INT;
	bHomeFailed: BOOL;
	bPwrMissLatched: BOOL;
	bFault: BOOL;
	bMoving: BOOL;
	bStsReached: BOOL;
	bStsDrag: BOOL;
	bStsMotorPwr: BOOL;
	bStsAborted: BOOL;
	bStsRunning: BOOL;
	bStsTemp: BOOL;
	bStsError: BOOL;
	bStsBlock: BOOL;
	bStsManDisp: BOOL;
	bStsBadTarget: BOOL;
	bStsPwrMissing: BOOL;
	bStsLimPos: BOOL;
	bStsLimNeg: BOOL;
	sAuxString: STRING(INT#255);
	sReason: STRING(INT#200);
	sParErr: STRING(INT#80);
END_VAR
VAR CONSTANT
	///bit 0  jazda reczna w gore
	CW_MAN_PLUS: WORD := 16#0001;
	///bit 1  jazda reczna w dol
	CW_MAN_MINUS: WORD := 16#0002;
	///bit 2  przejmij pozycje zadana
	CW_TRANSFER: WORD := 16#0004;
	///bit 4  release
	CW_RELEASE: WORD := 16#0010;
	///bit 6  bez petli
	CW_NO_LOOP: WORD := 16#0040;
	///bit 14 Error Acknowledge
	CW_ERR_ACK: WORD := 16#4000;
	///bit 0
	SW_REACHED: WORD := 16#0001;
	///bit 1
	SW_DRAG: WORD := 16#0002;
	///bit 4
	SW_MOTOR_PWR: WORD := 16#0010;
	///bit 5
	SW_ABORTED: WORD := 16#0020;
	///bit 6
	SW_RUNNING: WORD := 16#0040;
	///bit 7
	SW_TEMP: WORD := 16#0080;
	///bit 9
	SW_ERROR: WORD := 16#0200;
	///bit 10
	SW_BLOCK: WORD := 16#0400;
	///bit 11
	SW_MAN_DISP: WORD := 16#0800;
	///bit 12
	SW_BAD_TARGET: WORD := 16#1000;
	///bit 13
	SW_PWR_MISSING: WORD := 16#2000;
	///bit 14
	SW_LIM_POS: WORD := 16#4000;
	///bit 15
	SW_LIM_NEG: WORD := 16#8000;
END_VAR
__IMPLEMENTATION__
(* =====================================================================
   FB_PSE325_MOTOR - halstrup-walcher PSE325 (PSx3xxEIP), EtherNet/IP
   Zamiennik FB_PSE_MOTOR: ten sam interfejs (wejscia, wyjscie state,
   VAR_IN_OUT, metody), logika wg instrukcji PSx3xxEIP rev. P.
   Wywolywac cyklicznie.
   ===================================================================== *)
state.AfterHoming := homeSetUpDone;

(* --- komunikacja: kontrola po opoznieniu startowym (jak w oryginale) --- *)
TON_FirstRun(IN := firstRun, PT := tStartupDelay);
bStartupDone := TON_FirstRun.Q;
IF bStartupDone THEN
    state.comm_ok := (EipGetHealth(iConnectionID) <> 0);
ELSE
    state.comm_ok := FALSE;
END_IF
IF EipGetHealth(iConnectionID) = 1 THEN
    diActualPos := input.ActualPosition;
END_IF

(* --- skalowanie mm <-> inkrementy (Par. 28 = Par. 30 = 400 w napedzie) --- *)
bRatioOk := (param.ratioRotations <> 0) AND (param.ratioMillimeters <> 0);
IF bRatioOk THEN
    rIncPerMm := 400.0 * UINT_TO_REAL(param.ratioRotations)
                       / UINT_TO_REAL(param.ratioMillimeters);
    IF param.direction THEN
        rIncPerMm := -rIncPerMm;        (* kierunek programowo, jak w oryginale *)
    END_IF
END_IF

(* --- limity ruchu --- *)
bLimitsDefined := NOT ((param.posMoveLimit = 0.0) AND (param.negMoveLimit = 0.0));
bLimitsValid   := param.negMoveLimit < param.posMoveLimit;
(* przed bazowaniem pozycje w mm nie odpowiadaja maszynie - limity
   programowe i limity w napedzie (Par. 36/38) dzialaja dopiero po homeSetup.
   Do tego czasu chronia tylko fabryczne limity napedu. *)
bLimitsActive  := bLimitsDefined AND state.AfterHoming;
bParamChanged  := (param.direction        <> stParSent.direction)
               OR (param.posMoveLimit     <> stParSent.posMoveLimit)
               OR (param.negMoveLimit     <> stParSent.negMoveLimit)
               OR (param.ratioRotations   <> stParSent.ratioRotations)
               OR (param.ratioMillimeters <> stParSent.ratioMillimeters);

handle_statusWord();
handle_pseMotor();
handle_controlWord();
errorDescription();

homeSetUpDone := state.AfterHoming;
