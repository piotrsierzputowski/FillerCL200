__METADATA__
{
  "v3Meta": {
    "objectGuid": "ba2a1432-f8da-4430-b8e9-626ef3e32fcb",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
PROGRAM DRV_STOP_ALL
(*
	Purpose     : Step sequence that stops nozzle drive N1, resets N1/P1 drives if not at standstill, and reports DONE/ERR.
	Called from : MOTIONS_MAIN
*)
VAR
END_VAR
VAR_INPUT
	STOP_EN: BOOL;
	START_STOP: BOOL;
END_VAR
VAR_OUTPUT
	ERR: BOOL:=0;
	DONE: BOOL;
END_VAR
__IMPLEMENTATION__
CASE distep_DRV_Stop OF

(* ############################################################ *)
0: // idle: on stop enable and start, clear DONE/ERR, go 10
IF STOP_EN AND START_STOP THEN
	ERR:= FALSE;
	DONE:= FALSE;
	distep_DRV_Stop:= 10;
END_IF

(* ############################################################ *)
10: // pass-through, go 20
distep_DRV_Stop:= 20;

(* ############################################################ *)
20: // pass-through, go 200
distep_DRV_Stop:= 200;

(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)

(* ############################################################ *)
(* Stop of the drives only *)
(* ############################################################ *)
200: // request stop of nozzle axis N1, go 210
xStop_N1:= TRUE;
distep_DRV_Stop:= 210;

(* ############################################################ *)
210: // wait N1 stop request acknowledged (flag cleared), go 300
IF (NOT xStop_N1) THEN
	distep_DRV_Stop:= 300;
END_IF

(* ############################################################ *)
300: // N1 at standstill go 500, else go 400 to reset drives
IF  (TW_AxState(N1_Axis.Axis) = DAL.MOIN.ET_AxisState.Standstill) THEN
	distep_DRV_Stop:= 500;
ELSE
	distep_DRV_Stop:= 400;
END_IF


(* ############################################################ *)
400: // request reset of N1 and P1 drives, go 410
(* Drive reset *)
xReset_N1:= TRUE;
xReset_P1:= TRUE;
distep_DRV_Stop:= 410;

(* ############################################################ *)
410: // wait N1 and P1 reset requests cleared, go 420
IF (NOT xReset_N1) AND (NOT xReset_P1) THEN
	distep_DRV_Stop:= 420;
END_IF

(* ############################################################ *)
420: // go to done (500)
distep_DRV_Stop:= 500;

(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)

(* ############################################################ *)
500: // set DONE, clear ERR, go 510
DONE:= TRUE;
ERR:= FALSE;
distep_DRV_Stop:= 510;

(* ############################################################ *)
510: // wait start command removed, clear DONE/ERR, return to 0
IF (NOT START_STOP) THEN
	DONE:= FALSE;
	ERR:= FALSE;
	distep_DRV_Stop:= 0;
END_IF

(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)

(* ############################################################ *)
2000: // set ERR, clear DONE, go 2010
ERR:= TRUE;
DONE:= FALSE;
distep_DRV_Stop:= 2010;

(* ############################################################ *)
2010: // wait start command removed, clear DONE/ERR, return to 0
IF (NOT START_STOP) THEN
	DONE:= FALSE;
	ERR:= FALSE;
	distep_DRV_Stop:= 0;
END_IF


END_CASE
