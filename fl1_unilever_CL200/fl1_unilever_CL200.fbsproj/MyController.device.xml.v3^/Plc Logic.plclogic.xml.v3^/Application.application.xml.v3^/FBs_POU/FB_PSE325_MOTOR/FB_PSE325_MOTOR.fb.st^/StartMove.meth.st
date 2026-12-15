__METADATA__
{
  "v3Meta": {
    "objectGuid": "d7299a59-4199-4d48-ae4d-5db2812dff05",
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
METHOD StartMove
VAR_INPUT
	///cel [mm]
	rPos: REAL;
END_VAR
__IMPLEMENTATION__
(* common move start for moveWorkPostion / moveHomePosition *)
IF bStartupDone AND NOT state.comm_ok THEN
    eErrorId := E_PSE325_Error.NO_CONNECTION;          (* as in the original: command without communication = error *)
    eStep    := E_PSE325_State.FAULT;
    RETURN;
END_IF
IF bLimitsActive AND ((rPos < param.negMoveLimit) OR (rPos > param.posMoveLimit)) THEN
    eErrorId := E_PSE325_Error.TARGET_OUT_OF_RANGE;
    RETURN;
END_IF

CASE eStep OF
E_PSE325_State.MOVE_START, E_PSE325_State.MOVE_WAIT_START, E_PSE325_State.MOVE_WAIT_DONE, E_PSE325_State.STOPPING:
    IF enable THEN
        diTarget := ToInc(rPos);           (* target change on the fly *)
        eErrorId := E_PSE325_Error.NO_ERROR;
        eStep    := E_PSE325_State.MOVE_START;
    ELSE
        eErrorId := E_PSE325_Error.NOT_READY;
    END_IF

E_PSE325_State.IDLE:
    IF bReadyCore AND bConfigDone AND NOT bParamChanged THEN
        diTarget := ToInc(rPos);
        eErrorId := E_PSE325_Error.NO_ERROR;
        eStep    := E_PSE325_State.MOVE_START;
    ELSIF bReadyCore THEN
        iPending    := 1;                  (* configuration first *)
        rPendingPos := rPos;
    ELSE
        IF NOT bStsMotorPwr THEN
            bPwrMissLatched := TRUE;
        END_IF
        eErrorId := E_PSE325_Error.NOT_READY;
    END_IF

E_PSE325_State.CFG_POS_LIM, E_PSE325_State.CFG_NEG_LIM:
    iPending    := 1;
    rPendingPos := rPos;

ELSE
    eErrorId := E_PSE325_Error.NOT_READY;
END_CASE
