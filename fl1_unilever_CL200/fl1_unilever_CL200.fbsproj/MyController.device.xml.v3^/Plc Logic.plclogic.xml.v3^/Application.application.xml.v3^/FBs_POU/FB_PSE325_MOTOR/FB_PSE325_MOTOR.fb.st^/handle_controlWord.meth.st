__METADATA__
{
  "v3Meta": {
    "objectGuid": "11a0c6b2-5491-4e8d-82b5-425ea899981a",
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
METHOD handle_controlWord
__IMPLEMENTATION__
(* slowo sterujace i pozycja zadana -> naped, oraz struktura state *)
controlWord           := wCtrl;
output.ControlWord    := WORD_TO_UINT(wCtrl);
output.TargetPosition := diTargetOut;
targetPosL := DWORD_TO_WORD(DINT_TO_DWORD(diTargetOut));
targetPosH := DWORD_TO_WORD(SHR(DINT_TO_DWORD(diTargetOut), 16));

bFault  := (eStep = E_PSE325_State.FAULT);
bMoving := (eStep = E_PSE325_State.MOVE_START) OR (eStep = E_PSE325_State.MOVE_WAIT_START)
        OR (eStep = E_PSE325_State.MOVE_WAIT_DONE) OR (eStep = E_PSE325_State.STOPPING) OR (eStep = E_PSE325_State.JOG);
xReady  := bReadyCore AND (eStep = E_PSE325_State.IDLE) AND bConfigDone AND NOT bParamChanged;

state.moveActive         := bStsRunning OR bMoving;
state.inPosition         := bStsReached AND NOT state.moveActive;
state.inWorkPosition     := ABS(state.actualPos_mm - param.workPos) < 0.25;
state.inHomePosition     := ABS(state.actualPos_mm - param.homePos) < 0.25;
state.DirectionSetupDone := bConfigDone AND NOT bParamChanged;
state.error              := bFault;

(* errorType: biezace bity statusu + zatrzasnieta przyczyna bledu *)
state.errorType.DragError            := bStsDrag;
state.errorType.TemperatureExceeded  := bStsTemp OR (bFault AND eErrorId = E_PSE325_Error.TEMPERATURE);
state.errorType.GeneralError         := bStsError OR (bFault AND eErrorId = E_PSE325_Error.DRIVE_INTERNAL);
state.errorType.PositioningError     := bStsBlock OR (bFault AND (eErrorId = E_PSE325_Error.BLOCKED
                                        OR eErrorId = E_PSE325_Error.TIMEOUT_MOVE OR eErrorId = E_PSE325_Error.RUN_ABORTED));
state.errorType.ManualDisplacement   := bStsManDisp;
state.errorType.IncorrectTargetValue := bStsBadTarget OR (eErrorId = E_PSE325_Error.TARGET_OUT_OF_RANGE)
                                        OR (bFault AND (eErrorId = E_PSE325_Error.INVALID_TARGET OR eErrorId = E_PSE325_Error.PARAM_INVALID));
state.errorType.MotorPowerMissing    := bStsPwrMissing OR bPwrMissLatched OR (bFault AND eErrorId = E_PSE325_Error.MOTOR_POWER);
state.errorType.PositiveRangeLimit   := bStsLimPos;
state.errorType.NegativeRangeLimit   := bStsLimNeg;
state.errorType.InvalidRatio         := NOT bRatioOk;
state.errorType.HomeFailed           := bHomeFailed;
state.errorType.CommunicationError   := bFault AND (eErrorId = E_PSE325_Error.NO_CONNECTION);

(* cmd: podglad aktualnie wykonywanego rozkazu *)
cmd.Home            := (eStep = E_PSE325_State.ZERO_WRITE) OR (eStep = E_PSE325_State.ZERO_POS_LIM) OR (eStep = E_PSE325_State.ZERO_NEG_LIM);
cmd.ServiceHome     := FALSE;
cmd.Stop            := (eStep = E_PSE325_State.STOPPING);
cmd.MoveAbsolute    := (eStep = E_PSE325_State.MOVE_START) OR (eStep = E_PSE325_State.MOVE_WAIT_START) OR (eStep = E_PSE325_State.MOVE_WAIT_DONE);
cmd.JogPositive     := (eStep = E_PSE325_State.JOG) AND bJogActivePos;
cmd.JogNegative     := (eStep = E_PSE325_State.JOG) AND bJogActiveNeg;
cmd.AckError        := (eStep = E_PSE325_State.RESET_ACK) OR (eStep = E_PSE325_State.RESET_CHECK)
                    OR (eStep = E_PSE325_State.RESET_REBOOT) OR (eStep = E_PSE325_State.RESET_WAIT);
cmd.SetDirection    := (eStep = E_PSE325_State.CFG_POS_LIM) OR (eStep = E_PSE325_State.CFG_NEG_LIM);
cmd.SetStopReaction := FALSE;
cmd.SaveParam       := (eStep = E_PSE325_State.ZERO_SAVE) OR (eStep = E_PSE325_State.ZERO_SAVE_POLL);
state.cmd := cmd;
