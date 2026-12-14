__METADATA__
{
  "v3Meta": {
    "objectGuid": "6aa808ee-7625-4f3e-a005-33b4bea0967b",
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
METHOD clr_Cmd
__IMPLEMENTATION__
(* Kasowanie komend oczekujacych i odrzuconych (jak w oryginale).
   NIE zatrzymuje trwajacego ruchu ani bazowania - do tego stopMove. *)
iPending := 0;
IF eErrorId = E_PSE325_Error.NOT_READY OR eErrorId = E_PSE325_Error.TARGET_OUT_OF_RANGE THEN
    eErrorId := E_PSE325_Error.NO_ERROR;
END_IF
