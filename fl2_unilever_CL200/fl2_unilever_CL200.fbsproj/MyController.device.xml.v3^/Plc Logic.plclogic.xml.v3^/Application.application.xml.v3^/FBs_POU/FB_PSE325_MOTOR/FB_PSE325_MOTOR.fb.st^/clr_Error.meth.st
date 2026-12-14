__METADATA__
{
  "v3Meta": {
    "objectGuid": "700912a5-cdbd-40e4-a757-6560a1dd6f62",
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
METHOD clr_Error
__IMPLEMENTATION__
(* clr_Cmd + kasowanie bledow w napedzie:
   1) zbocze bitu 14 CW, 2) przy bicie 9 restart napedu (Par. 113 = -6).
   Trwajacy ruch nie jest przerywany. *)
clr_Cmd();
bHomeFailed     := FALSE;
bPwrMissLatched := FALSE;
IF eStep = E_PSE325_State.FAULT OR eStep = E_PSE325_State.IDLE THEN
    uiParErrCode := 0;
    uiErrPNU     := 0;
    bConfigDone  := FALSE;                 (* po kasowaniu konfiguracja ponownie *)
    bParExec     := FALSE;
    eStep        := E_PSE325_State.RESET_ACK;
END_IF
