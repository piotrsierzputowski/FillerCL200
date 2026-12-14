__METADATA__
{
  "v3Meta": {
    "objectGuid": "25bd41ab-5d78-464a-b53f-42c61ce7d8af",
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
METHOD stopMove
__IMPLEMENTATION__
(* zatrzymanie ruchu - zdjecie release, naped hamuje maksymalnym opoznieniem *)
iPending := 0;
CASE eStep OF
E_PSE325_State.MOVE_START, E_PSE325_State.MOVE_WAIT_START, E_PSE325_State.MOVE_WAIT_DONE, E_PSE325_State.JOG:
    wCtrl := 0;
    eStep := E_PSE325_State.STOPPING;
END_CASE
