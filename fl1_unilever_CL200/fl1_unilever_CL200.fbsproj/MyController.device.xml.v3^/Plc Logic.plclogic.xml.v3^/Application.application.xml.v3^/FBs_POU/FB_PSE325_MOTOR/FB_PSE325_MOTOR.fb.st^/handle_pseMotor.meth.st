__METADATA__
{
  "v3Meta": {
    "objectGuid": "8ec5b0e1-c187-47a0-bef0-c3ac30fa8de9",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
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
METHOD handle_pseMotor
__IMPLEMENTATION__
(* ---------- global checks ---------- *)
(* communication lost after start *)
IF bStartupDone AND NOT state.comm_ok THEN
    bConfigDone := FALSE;
    IF eStep <> E_PSE325_State.FAULT AND eStep <> E_PSE325_State.RESET_REBOOT AND eStep <> E_PSE325_State.RESET_WAIT THEN
        bParExec := FALSE;
        iPending := 0;
        eErrorId := E_PSE325_Error.NO_CONNECTION;
        eStep    := E_PSE325_State.FAULT;
    END_IF
END_IF

(* invalid ratio *)
IF NOT bRatioOk AND eStep <> E_PSE325_State.FAULT THEN
    bParExec := FALSE;
    iPending := 0;
    eErrorId := E_PSE325_Error.INVALID_RATIO;
    eStep    := E_PSE325_State.FAULT;
END_IF

(* enable removed: stop movement, abort configuration / homing *)
IF NOT enable THEN
    iPending := 0;
    CASE eStep OF
    E_PSE325_State.MOVE_START, E_PSE325_State.MOVE_WAIT_START, E_PSE325_State.MOVE_WAIT_DONE, E_PSE325_State.JOG:
        wCtrl := 0;
        eStep := E_PSE325_State.STOPPING;
    E_PSE325_State.CFG_POS_LIM, E_PSE325_State.CFG_NEG_LIM, E_PSE325_State.ZERO_WRITE, E_PSE325_State.ZERO_POS_LIM,
    E_PSE325_State.ZERO_NEG_LIM, E_PSE325_State.ZERO_SAVE, E_PSE325_State.ZERO_SAVE_POLL:
        bParExec := FALSE;
        eStep    := E_PSE325_State.IDLE;
    END_CASE
END_IF

(* ---------- timers: reset on every step change ---------- *)
bWaitState := (eStep <> E_PSE325_State.IDLE) AND (eStep <> E_PSE325_State.FAULT);
fbTimeout(IN := bWaitState AND (eStep = eStepPrev), PT := tMoveTimeout);
fbParTmo (IN := bWaitState AND (eStep = eStepPrev), PT := tParTimeout);
fbSettle (IN := bWaitState AND (eStep = eStepPrev), PT := tSettle);
fbLong   (IN := bWaitState AND (eStep = eStepPrev), PT := tRebootTime);
eStepPrev := eStep;

(* ---------- state machine ---------- *)
CASE eStep OF

E_PSE325_State.IDLE:
    wCtrl    := 0;
    bParExec := FALSE;
    bJogActivePos := FALSE;
    bJogActiveNeg := FALSE;
    IF enable AND NOT alarm AND state.comm_ok AND NOT bStsRunning AND NOT bStsError THEN
        IF NOT bConfigDone OR bParamChanged THEN
            (* limit configuration has priority *)
            IF bLimitsDefined AND NOT bLimitsValid THEN
                iPending := 0;
                eErrorId := E_PSE325_Error.PARAM_INVALID;
                eStep    := E_PSE325_State.FAULT;
            ELSIF bWriteLimits AND bLimitsActive THEN
                bConfigDone := FALSE;
                eStep       := E_PSE325_State.CFG_POS_LIM;
            ELSE
                stParSent   := param;
                bConfigDone := TRUE;
            END_IF
        ELSIF iPending = 1 AND bReadyCore THEN
            iPending := 0;
            diTarget := ToInc(rPendingPos);
            eErrorId := E_PSE325_Error.NO_ERROR;
            eStep    := E_PSE325_State.MOVE_START;
        ELSIF iPending = 2 AND bReadyCore THEN
            iPending := 0;
            state.AfterHoming := FALSE;
            bHomeFailed := FALSE;
            eErrorId := E_PSE325_Error.NO_ERROR;
            eStep    := E_PSE325_State.ZERO_WRITE;
        ELSIF iPending <> 0 THEN
            iPending := 0;
            eErrorId := E_PSE325_Error.NOT_READY;
        ELSIF bReadyCore AND (bJogPos XOR bJogNeg) THEN
            eErrorId := E_PSE325_Error.NO_ERROR;
            eStep    := E_PSE325_State.JOG;
        END_IF
    ELSIF iPending <> 0 AND (NOT enable OR alarm) THEN
        iPending := 0;
        eErrorId := E_PSE325_Error.NOT_READY;
    END_IF

(* ---------- configuration: limits Par. 36 / 38 ---------- *)
E_PSE325_State.CFG_POS_LIM:
    IF ParStep(MODIFY_PARAM_DWORD, UPPER_LIMIT_36, LimitInc(TRUE)) = 1 THEN
        eStep := E_PSE325_State.CFG_NEG_LIM;
    END_IF

E_PSE325_State.CFG_NEG_LIM:
    IF ParStep(MODIFY_PARAM_DWORD, LOWER_LIMIT_38, LimitInc(FALSE)) = 1 THEN
        stParSent   := param;
        bConfigDone := TRUE;
        bZeroLimitsLow := bZeroSetup;
        eStep       := E_PSE325_State.IDLE;
    END_IF

(* ---------- positioning (chapter 3.8.1) ---------- *)
E_PSE325_State.MOVE_START:
    diTargetOut := diTarget;
    wCtrl := CW_RELEASE OR CW_TRANSFER;            (* 0x14 *)
    IF bNoLoop THEN
        wCtrl := wCtrl OR CW_NO_LOOP;              (* 0x54 *)
    END_IF
    eStep := E_PSE325_State.MOVE_WAIT_START;

E_PSE325_State.MOVE_WAIT_START:
    IF bStsRunning THEN
        eStep := E_PSE325_State.MOVE_WAIT_DONE;
    ELSIF fbSettle.Q THEN
        IF CheckRunErrors() THEN
            ;
        ELSIF bStsReached AND (ABS(diActualPos - diTarget) <= diPosTol) THEN
            wCtrl := 0;                            (* already in position *)
            eStep := E_PSE325_State.IDLE;
        ELSIF fbTimeout.Q THEN
            wCtrl    := 0;
            eErrorId := E_PSE325_Error.TIMEOUT_MOVE;
            eStep    := E_PSE325_State.FAULT;
        END_IF
    END_IF

E_PSE325_State.MOVE_WAIT_DONE:
    IF CheckRunErrors() THEN
        ;
    ELSIF bStsReached AND NOT bStsRunning AND (ABS(diActualPos - diTarget) <= diPosTol) THEN
        wCtrl := 0;
        eStep := E_PSE325_State.IDLE;
    ELSIF fbTimeout.Q THEN
        wCtrl    := 0;
        eErrorId := E_PSE325_Error.TIMEOUT_MOVE;
        eStep    := E_PSE325_State.FAULT;
    END_IF

E_PSE325_State.STOPPING:
    wCtrl := 0;                                    (* release removed = stop *)
    IF fbSettle.Q AND NOT bStsRunning THEN
        eStep := E_PSE325_State.IDLE;
    ELSIF fbTimeout.Q THEN
        eErrorId := E_PSE325_Error.TIMEOUT_MOVE;
        eStep    := E_PSE325_State.FAULT;
    END_IF

(* ---------- manual move from inputs jogCw / jogCcw ---------- *)
E_PSE325_State.JOG:
    IF enable AND bJogPos THEN
        wCtrl := CW_RELEASE OR wJogPlus;
        bJogActivePos := TRUE;
        bJogActiveNeg := FALSE;
    ELSIF enable AND bJogNeg THEN
        wCtrl := CW_RELEASE OR wJogMinus;
        bJogActivePos := FALSE;
        bJogActiveNeg := TRUE;
    ELSE
        wCtrl := 0;
        bJogActivePos := FALSE;
        bJogActiveNeg := FALSE;
        IF NOT bStsRunning THEN
            eStep := E_PSE325_State.IDLE;
        END_IF
    END_IF
    IF eStep = E_PSE325_State.JOG AND fbSettle.Q THEN
        CheckRunErrors();
    END_IF

(* ---------- homeSetup: Par. 10 := 0, limits, EEPROM ---------- *)
E_PSE325_State.ZERO_WRITE:
    wCtrl := 0;
    IF ParStep(MODIFY_PARAM_DWORD, ACTUAL_VALUE_10, 0) = 1 THEN
        IF bWriteLimits AND bLimitsDefined THEN
            eStep := E_PSE325_State.ZERO_POS_LIM;
        ELSIF bSaveHome THEN
            eStep := E_PSE325_State.ZERO_SAVE;
        ELSE
            state.AfterHoming := TRUE;
            eStep := E_PSE325_State.IDLE;
        END_IF
    END_IF

E_PSE325_State.ZERO_POS_LIM:
    (* the drive shifted the limits together with zero - write them again *)
    IF ParStep(MODIFY_PARAM_DWORD, UPPER_LIMIT_36, LimitInc(TRUE)) = 1 THEN
        eStep := E_PSE325_State.ZERO_NEG_LIM;
    END_IF

E_PSE325_State.ZERO_NEG_LIM:
    IF ParStep(MODIFY_PARAM_DWORD, LOWER_LIMIT_38, LimitInc(FALSE)) = 1 THEN
        stParSent   := param;
        bConfigDone := TRUE;
        bZeroLimitsLow := bZeroSetup;
        IF bSaveHome THEN
            eStep := E_PSE325_State.ZERO_SAVE;
        ELSE
            state.AfterHoming := TRUE;
            eStep := E_PSE325_State.IDLE;
        END_IF
    END_IF

E_PSE325_State.ZERO_SAVE:
    IF ParStep(MODIFY_PARAM_WORD, DELIVERY_STATE_113, 1) = 1 THEN
        eStep := E_PSE325_State.ZERO_SAVE_POLL;
    END_IF

E_PSE325_State.ZERO_SAVE_POLL:
    (* Par. 113 read until it returns 0 - storing takes up to 200 ms *)
    iRes := ParStep(REQ_PARAM, DELIVERY_STATE_113, 0);
    IF iRes = 1 AND ((fbPar.diResult AND 16#FFFF) = 0) THEN
        state.AfterHoming := TRUE;
        eStep := E_PSE325_State.IDLE;
    END_IF

(* ---------- clearing errors ---------- *)
E_PSE325_State.RESET_ACK:
    bParExec := FALSE;
    wCtrl    := CW_ERR_ACK;                        (* edge of bit 14 *)
    IF fbSettle.Q THEN
        wCtrl := 0;
        eStep := E_PSE325_State.RESET_CHECK;
    END_IF

E_PSE325_State.RESET_CHECK:
    wCtrl := 0;
    IF fbSettle.Q THEN
        IF bStsError THEN
            eStep := E_PSE325_State.RESET_REBOOT;              (* bit 9 is cleared only by restart *)
        ELSIF bStsTemp THEN
            eErrorId := E_PSE325_Error.TEMPERATURE;
            eStep    := E_PSE325_State.FAULT;
        ELSE
            (* other bits are also cleared by the drive on the next move command *)
            eErrorId := E_PSE325_Error.NO_ERROR;
            eStep    := E_PSE325_State.IDLE;
        END_IF
    END_IF

E_PSE325_State.RESET_REBOOT:
    wCtrl := 0;
    IF NOT bParExec THEN
        eParAK   := MODIFY_PARAM_WORD;
        eParPNU  := DELIVERY_STATE_113;
        diParVal := -6;                            (* drive restart *)
        bParExec := TRUE;
    ELSIF fbPar.bError THEN
        bParExec     := FALSE;
        uiParErrCode := fbPar.uiErrCode;
        uiErrPNU     := 113;
        eErrorId     := E_PSE325_Error.PARAM_ERROR;
        eStep        := E_PSE325_State.FAULT;
    ELSIF fbPar.bDone OR NOT state.comm_ok OR fbLong.Q THEN
        bParExec := FALSE;
        eStep    := E_PSE325_State.RESET_WAIT;
    END_IF

E_PSE325_State.RESET_WAIT:
    wCtrl    := 0;
    bParExec := FALSE;
    IF state.comm_ok AND fbSettle.Q AND NOT bStsError AND (statusWord <> 0) THEN
        eErrorId    := E_PSE325_Error.NO_ERROR;
        bConfigDone := FALSE;                      (* unsaved parameters are lost *)
        eStep       := E_PSE325_State.IDLE;
    ELSIF fbLong.Q THEN
        eErrorId := E_PSE325_Error.TIMEOUT_RESET;
        eStep    := E_PSE325_State.FAULT;
    END_IF

E_PSE325_State.FAULT:
    wCtrl    := 0;
    bParExec := FALSE;
    iPending := 0;

END_CASE

(* ---------- parameter interface -> output ---------- *)
fbPar(bExecute   := bParExec,
      eAK        := eParAK,
      ePNU       := eParPNU,
      diValue    := diParVal,
      eRespAK    := input.ResponseIdent,
      uiRespPKE  := input.ParamIdent,
      udiRespPWE := input.ParamValue);

output.RequestIdent := fbPar.eReqAK;
output.Param        := fbPar.eReqPNU;
output.ParamValue   := fbPar.udiPWE;
output.ParamNumber  := INT_TO_UINT(output.Param);
output.Index        := 0;
IF output.RequestIdent = NO_REQUEST THEN
    output.ParamIdent := 0;
ELSE
    output.ParamIdent := SHL(INT_TO_UINT(output.RequestIdent), 12) OR output.ParamNumber;
END_IF
