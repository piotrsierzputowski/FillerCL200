__METADATA__
{
  "v3Meta": {
    "objectGuid": "b499a7a7-e546-497f-b820-df0e1a2680e2",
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
METHOD handle_statusWord
__IMPLEMENTATION__
(* dekodowanie slowa statusowego Par. 8 (rozdz. 3.9.4) i pozycji *)
bStsReached    := (statusWord AND SW_REACHED)     <> 0;
bStsDrag       := (statusWord AND SW_DRAG)        <> 0;
bStsMotorPwr   := (statusWord AND SW_MOTOR_PWR)   <> 0;
bStsAborted    := (statusWord AND SW_ABORTED)     <> 0;
bStsRunning    := (statusWord AND SW_RUNNING)     <> 0;
bStsTemp       := (statusWord AND SW_TEMP)        <> 0;
bStsError      := (statusWord AND SW_ERROR)       <> 0;
bStsBlock      := (statusWord AND SW_BLOCK)       <> 0;
bStsManDisp    := (statusWord AND SW_MAN_DISP)    <> 0;
bStsBadTarget  := (statusWord AND SW_BAD_TARGET)  <> 0;
bStsPwrMissing := (statusWord AND SW_PWR_MISSING) <> 0;
bStsLimPos     := (statusWord AND SW_LIM_POS)     <> 0;
bStsLimNeg     := (statusWord AND SW_LIM_NEG)     <> 0;

state.actualPos := DINT_TO_REAL(diActualPos);
IF bRatioOk THEN
    state.actualPos_mm := state.actualPos / rIncPerMm;
END_IF
state.wActualPos    := REAL_TO_WORD(state.actualPos);
state.wActualPos_mm := REAL_TO_WORD(state.actualPos_mm * 10.0);
state.statusData    := statusWord;
state.powerOn       := bStsMotorPwr;
state.powerMissing  := bStsPwrMissing;
IF bStsMotorPwr THEN
    bPwrMissLatched := FALSE;
END_IF

(* jog z wejsc (jogCcw = w strone wiekszych mm, jak w oryginale),
   0,5 mm przed limitem programowym jazda jest zatrzymywana *)
bJogPos := jogCcw AND NOT jogCw
           AND (NOT bLimitsActive OR (state.actualPos_mm < param.posMoveLimit - 0.5));
bJogNeg := jogCw AND NOT jogCcw
           AND (NOT bLimitsActive OR (state.actualPos_mm > param.negMoveLimit + 0.5));
IF rIncPerMm >= 0.0 THEN
    wJogPlus  := CW_MAN_PLUS;
    wJogMinus := CW_MAN_MINUS;
ELSE
    wJogPlus  := CW_MAN_MINUS;
    wJogMinus := CW_MAN_PLUS;
END_IF

bReadyCore := enable AND NOT alarm AND state.comm_ok AND bRatioOk
              AND bStsMotorPwr AND NOT bStsError AND NOT bStsTemp;
