__METADATA__
{
  "v3Meta": {
    "objectGuid": "ca121cf5-cb0a-435c-a29f-fb8308de1661",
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
METHOD homeSetup
__IMPLEMENTATION__
(* ustawienie aktualnej pozycji jako 0 (Par. 10), ponowny zapis limitow,
   zapis do EEPROM; po sukcesie state.AfterHoming = TRUE *)
IF bLimitsDefined AND NOT bLimitsValid THEN
    eErrorId := E_PSE325_Error.PARAM_INVALID;
    eStep    := E_PSE325_State.FAULT;
    RETURN;
END_IF
CASE eStep OF
E_PSE325_State.IDLE:
    IF bReadyCore AND NOT bStsRunning THEN
        state.AfterHoming := FALSE;
        bHomeFailed := FALSE;
        eErrorId    := E_PSE325_Error.NO_ERROR;
        eStep       := E_PSE325_State.ZERO_WRITE;
    ELSE
        IF NOT bStsMotorPwr THEN
            bPwrMissLatched := TRUE;
        END_IF
        eErrorId := E_PSE325_Error.NOT_READY;
    END_IF
E_PSE325_State.CFG_POS_LIM, E_PSE325_State.CFG_NEG_LIM:
    iPending := 2;                         (* wykona sie po konfiguracji *)
ELSE
    eErrorId := E_PSE325_Error.NOT_READY;
END_CASE
