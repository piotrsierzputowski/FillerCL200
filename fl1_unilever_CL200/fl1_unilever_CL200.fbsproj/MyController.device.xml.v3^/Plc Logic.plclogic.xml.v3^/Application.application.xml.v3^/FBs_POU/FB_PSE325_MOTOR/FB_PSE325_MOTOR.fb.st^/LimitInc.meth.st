__METADATA__
{
  "v3Meta": {
    "objectGuid": "a12b1950-6b56-439a-b21f-79bd3a2f58a6",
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
METHOD LimitInc : DINT
VAR_INPUT
	bUpper: BOOL;
END_VAR
VAR
	diA: DINT;
	diB: DINT;
END_VAR
__IMPLEMENTATION__
(* limity w inkrementach - przy odwroconym kierunku gorny/dolny sie zamieniaja *)
diA := ToInc(param.posMoveLimit);
diB := ToInc(param.negMoveLimit);
IF bUpper THEN
    LimitInc := MAX(diA, diB);
ELSE
    LimitInc := MIN(diA, diB);
END_IF
