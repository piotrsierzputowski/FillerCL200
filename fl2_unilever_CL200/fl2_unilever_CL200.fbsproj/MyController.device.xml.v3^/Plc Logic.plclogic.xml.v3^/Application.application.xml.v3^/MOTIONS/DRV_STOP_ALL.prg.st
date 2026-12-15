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
0:
IF STOP_EN AND START_STOP THEN
	ERR:= FALSE;
	DONE:= FALSE;
	distep_DRV_Stop:= 10;
END_IF

(* ############################################################ *)
10:
distep_DRV_Stop:= 20;

(* ############################################################ *)
20:
distep_DRV_Stop:= 200;

(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)

(* ############################################################ *)
(* Stop of the drives only *)
(* ############################################################ *)
200:
xStop_N1:= TRUE;
distep_DRV_Stop:= 210;

(* ############################################################ *)
210:
IF (NOT xStop_N1) THEN
	distep_DRV_Stop:= 300;
END_IF

(* ############################################################ *)
300:
IF  (N1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill) THEN
	distep_DRV_Stop:= 500;
ELSE
	distep_DRV_Stop:= 400;
END_IF


(* ############################################################ *)
400:
(* Drive reset *)
xReset_N1:= TRUE;
xReset_P1:= TRUE;
distep_DRV_Stop:= 410;

(* ############################################################ *)
410:
IF (NOT xReset_N1) AND (NOT xReset_P1) THEN
	distep_DRV_Stop:= 420;
END_IF

(* ############################################################ *)
420:
distep_DRV_Stop:= 500;

(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)

(* ############################################################ *)
500:
DONE:= TRUE;
ERR:= FALSE;
distep_DRV_Stop:= 510;

(* ############################################################ *)
510:
IF (NOT START_STOP) THEN
	DONE:= FALSE;
	ERR:= FALSE;
	distep_DRV_Stop:= 0;
END_IF

(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)

(* ############################################################ *)
2000:
ERR:= TRUE;
DONE:= FALSE;
distep_DRV_Stop:= 2010;

(* ############################################################ *)
2010:
IF (NOT START_STOP) THEN
	DONE:= FALSE;
	ERR:= FALSE;
	distep_DRV_Stop:= 0;
END_IF


END_CASE
