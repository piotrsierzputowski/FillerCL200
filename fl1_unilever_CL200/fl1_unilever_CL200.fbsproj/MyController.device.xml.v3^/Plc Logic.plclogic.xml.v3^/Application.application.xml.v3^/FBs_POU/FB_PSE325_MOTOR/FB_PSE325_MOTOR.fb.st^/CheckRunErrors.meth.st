__METADATA__
{
  "v3Meta": {
    "objectGuid": "f5d4d62c-b70f-4228-b2d9-0003c1da6bd7",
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
METHOD CheckRunErrors : BOOL
__IMPLEMENTATION__
(* bity bledow podczas ruchu -> FAULT *)
CheckRunErrors := TRUE;
IF bStsError THEN
    eErrorId := E_PSE325_Error.DRIVE_INTERNAL;
ELSIF bStsBlock THEN
    eErrorId := E_PSE325_Error.BLOCKED;
ELSIF bStsBadTarget THEN
    eErrorId := E_PSE325_Error.INVALID_TARGET;
ELSIF bStsPwrMissing THEN
    eErrorId := E_PSE325_Error.MOTOR_POWER;
ELSIF bStsAborted THEN
    eErrorId := E_PSE325_Error.RUN_ABORTED;
ELSE
    CheckRunErrors := FALSE;
    RETURN;
END_IF
wCtrl := 0;
eStep := E_PSE325_State.FAULT;
