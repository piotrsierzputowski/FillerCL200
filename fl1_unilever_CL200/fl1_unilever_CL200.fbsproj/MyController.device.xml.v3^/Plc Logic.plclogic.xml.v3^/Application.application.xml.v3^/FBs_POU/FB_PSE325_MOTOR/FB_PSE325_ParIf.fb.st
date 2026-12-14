__METADATA__
{
  "v3Meta": {
    "objectGuid": "d2054f4b-e801-4f92-81cb-fea4016b737f",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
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
FUNCTION_BLOCK FB_PSE325_ParIf
VAR_INPUT
	bExecute: BOOL;
	///AK zlecenia
	eAK: PseRequestIdent_enum;
	///numer parametru
	ePNU: PseParamNumber_enum;
	///wartosc do zapisu
	diValue: DINT;
	///input.ResponseIdent
	eRespAK: PseResponseIdent_enum;
	///input.ParamIdent
	uiRespPKE: UINT;
	///input.ParamValue
	udiRespPWE: UDINT;
END_VAR
VAR_OUTPUT
	///-> output.RequestIdent
	eReqAK: PseRequestIdent_enum;
	///-> output.Param
	eReqPNU: PseParamNumber_enum;
	///-> output.ParamValue
	udiPWE: UDINT;
	bBusy: BOOL;
	bDone: BOOL;
	bError: BOOL;
	///PWE z odpowiedzi
	diResult: DINT;
	///kod bledu przy AK=7
	uiErrCode: UINT;
END_VAR
VAR
	iStep: INT;
	bOk: BOOL;
	bPnuOk: BOOL;
END_VAR
__IMPLEMENTATION__
(* Interfejs parametrow PKE/IND/PWE (instrukcja PSx3xxEIP, rozdz. 3.9.6)
   Zlecenie wysylane cyklicznie do odpowiedzi, potem NO_REQUEST
   i czekanie na NO_RESPONSE. Wynik trzymany do zdjecia bExecute. *)

(* PNU z odpowiedzi; gdy PKE nie jest kopiowane (=0) - sprawdzanie pominiete *)
bPnuOk := (uiRespPKE = 0) OR ((uiRespPKE AND 16#07FF) = INT_TO_UINT(ePNU));

IF NOT bExecute AND (iStep = 1 OR iStep = 2) THEN
    iStep := 0;
END_IF

CASE iStep OF
0:  eReqAK := NO_REQUEST;
    udiPWE := 0;
    bBusy  := FALSE;
    bDone  := FALSE;
    bError := FALSE;
    (* start dopiero, gdy naped odpowiada NO_RESPONSE (interfejs wolny) *)
    IF bExecute AND (eRespAK = NO_RESPONSE) THEN
        uiErrCode := 0;
        diResult  := 0;
        eReqAK    := eAK;
        eReqPNU   := ePNU;
        udiPWE    := DINT_TO_UDINT(diValue);
        bBusy     := TRUE;
        iStep     := 1;
    END_IF

1:  IF (eRespAK <> NO_RESPONSE) AND bPnuOk THEN
        IF eRespAK = CANNOT_PROCESS_REQ THEN
            bOk       := FALSE;
            uiErrCode := UDINT_TO_UINT(udiRespPWE AND 16#FFFF);
        ELSE
            bOk       := TRUE;
            diResult  := UDINT_TO_DINT(udiRespPWE);
        END_IF
        eReqAK := NO_REQUEST;
        udiPWE := 0;
        iStep  := 2;
    END_IF

2:  IF eRespAK = NO_RESPONSE THEN
        bBusy  := FALSE;
        bDone  := bOk;
        bError := NOT bOk;
        iStep  := 3;
    END_IF

3:  IF NOT bExecute THEN
        iStep := 0;
    END_IF
END_CASE
