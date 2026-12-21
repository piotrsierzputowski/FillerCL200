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
	///positioning without loop - as in the original (CW 0x54)
	bNoLoop: BOOL := TRUE;
	///write pos/negMoveLimit to the drive (Par. 36/38)
	bWriteLimits: BOOL := TRUE;
	///zero setting mode (FIL-54): limits written and active also before homing
	bZeroSetup: BOOL;
	///homeSetup stores parameters in EEPROM (Par. 113)
	bSaveHome: BOOL := TRUE;
	///position-reached tolerance [inc]
	diPosTol: DINT := 10;
	///max. move time
	tMoveTimeout: TIME := T#240S;
	///max. time of a parameter operation
	tParTimeout: TIME := T#5S;
	///min. drive reaction time (> RPI)
	tSettle: TIME := T#200MS;
	///time for drive restart (Par. 113 = -6)
	tRebootTime: TIME := T#15S;
	///communication check delay after start
	tStartupDelay: TIME := T#30S;
END_VAR
VAR_OUTPUT
	state: PSE_MOTOR_STATE;
	///ready for command
	xReady: BOOL;
	///state machine step
	eStep: E_PSE325_State;
	///error / rejection reason
	eErrorId: E_PSE325_Error;
	///parameter interface error code
	uiParErrCode: UINT;
	///parameter the error refers to
	uiErrPNU: UINT;
	///current warning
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
	///view of the active command -> state.cmd
	cmd: PseCmd_Type;
	bRatioOk: BOOL;
	///increments per mm (with direction sign)
	rIncPerMm: REAL := 1.0;
	bLimitsDefined: BOOL;
	bLimitsValid: BOOL;
	///limits active only after homing
	bLimitsActive: BOOL;
	///the drive holds limits written in zero setting mode - write them again after the mode
	bZeroLimitsLow: BOOL;
	///copy of the sent configuration
	stParSent: PSE_MOTOR_PARAM;
	bParamChanged: BOOL;
	bConfigDone: BOOL;
	bReadyCore: BOOL;
	diActualPos: DINT;
	diTarget: DINT;
	diTargetOut: DINT;
	///1 = move, 2 = homeSetup (waits for configuration)
	iPending: INT;
	rPendingPos: REAL;
	///control word sent to the drive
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
	///bit 0  manual move up
	CW_MAN_PLUS: WORD := 16#0001;
	///bit 1  manual move down
	CW_MAN_MINUS: WORD := 16#0002;
	///bit 2  accept setpoint position
	CW_TRANSFER: WORD := 16#0004;
	///bit 4  release
	CW_RELEASE: WORD := 16#0010;
	///bit 6  without loop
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
   Replacement for FB_PSE_MOTOR: same interface (inputs, state output,
   VAR_IN_OUT, methods), logic per PSx3xxEIP manual rev. P.
   Call cyclically.
   ===================================================================== *)
state.AfterHoming := homeSetUpDone;

(* --- communication: checked after the start-up delay (as in the original) --- *)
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

(* --- scaling mm <-> increments (Par. 28 = Par. 30 = 400 in the drive) --- *)
bRatioOk := (param.ratioRotations <> 0) AND (param.ratioMillimeters <> 0);
IF bRatioOk THEN
    rIncPerMm := 400.0 * UINT_TO_REAL(param.ratioRotations)
                       / UINT_TO_REAL(param.ratioMillimeters);
    IF param.direction THEN
        rIncPerMm := -rIncPerMm;        (* direction in software, as in the original *)
    END_IF
END_IF

(* --- move limits --- *)
bLimitsDefined := NOT ((param.posMoveLimit = 0.0) AND (param.negMoveLimit = 0.0));
bLimitsValid   := param.negMoveLimit < param.posMoveLimit;
(* before homing, positions in mm do not match the machine - software
   limits and drive limits (Par. 36/38) work only after homeSetup.
   Until then only the factory drive limits protect. *)
bLimitsActive  := bLimitsDefined AND (state.AfterHoming OR bZeroSetup OR bZeroLimitsLow);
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
