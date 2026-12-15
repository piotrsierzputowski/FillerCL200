__METADATA__
{
  "v3Meta": {
    "objectGuid": "1b923259-24b0-4c96-b3cc-5bc2a7add42d",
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
METHOD ParStep : INT
VAR_INPUT
	eAK: PseRequestIdent_enum;
	ePNU: PseParamNumber_enum;
	diVal: DINT;
END_VAR
__IMPLEMENTATION__
(* one step of a parameter operation: 0 = in progress, 1 = done, -1 = error *)
ParStep := 0;
IF NOT bParExec THEN
    eParAK   := eAK;
    eParPNU  := ePNU;
    diParVal := diVal;
    bParExec := TRUE;
ELSIF fbPar.bDone THEN
    bParExec := FALSE;
    ParStep  := 1;
ELSIF fbPar.bError OR fbParTmo.Q THEN
    bParExec := FALSE;
    uiErrPNU := INT_TO_UINT(ePNU);
    IF fbPar.bError THEN
        uiParErrCode := fbPar.uiErrCode;
        eErrorId     := E_PSE325_Error.PARAM_ERROR;
    ELSE
        eErrorId     := E_PSE325_Error.TIMEOUT_PARAM;
    END_IF
    IF (eStep = E_PSE325_State.ZERO_WRITE) OR (eStep = E_PSE325_State.ZERO_POS_LIM) OR (eStep = E_PSE325_State.ZERO_NEG_LIM)
       OR (eStep = E_PSE325_State.ZERO_SAVE) OR (eStep = E_PSE325_State.ZERO_SAVE_POLL) THEN
        bHomeFailed := TRUE;
    END_IF
    eStep   := E_PSE325_State.FAULT;
    ParStep := -1;
END_IF
