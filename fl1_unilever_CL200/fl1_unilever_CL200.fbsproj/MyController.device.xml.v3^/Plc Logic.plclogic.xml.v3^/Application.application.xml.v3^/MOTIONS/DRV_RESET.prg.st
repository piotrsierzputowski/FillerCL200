__METADATA__
{
  "v3Meta": {
    "objectGuid": "094ee24c-e0ad-48cd-aa85-e639ba637c48",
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
PROGRAM DRV_RESET
(*
	Purpose     : Runs a step sequence that resets the nozzle axis N1 from ErrorStop and reports done or timeout error.
	Called from : MOTIONS_INIT, MOTIONS_MAIN, worker_Filler_packTagStCtrl, worker_MES_Sim,
	              worker_Rotator_packTagStCtrl
*)
VAR
	g_INT_RstCnt		: INT;
	TON_WaitForReset	: TON;
	TON_WaitForRST_ALL	: TON;
END_VAR
VAR_INPUT
	RST_EN		: BOOL;
	START_RST	: BOOL;
	RST_CAM		: BOOL;
END_VAR
VAR_OUTPUT
	ERR			: BOOL:=0;
	DONE		: BOOL;
END_VAR
__IMPLEMENTATION__
CASE distep_DRV_Reset OF

(* ############################################################ *)
0:
IF RST_EN AND START_RST THEN
	ERR:= FALSE;
	DONE:= FALSE;
	distep_DRV_Reset:= 5;
END_IF

(* ############################################################ *)
5:
xReset_N1:= FALSE;
distep_DRV_Reset:= 10;

(* ############################################################ *)
10:
TON_WaitForRST_ALL(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForRST_ALL.Q) THEN
	distep_DRV_Reset:= 20;
END_IF

(* ############################################################ *)
20:
TON_WaitForRST_ALL(IN:= TRUE, PT:=T#5S , Q=> , ET=> );

IF (TW_AxState(N1_Axis.Axis) = DAL.MOIN.ET_AxisState.ErrorStop) AND (NOT xReset_N1)  THEN
	xReset_N1:= TRUE;
END_IF 
IF (TW_AxState(N1_Axis.Axis) = DAL.MOIN.ET_AxisState.Standstill) THEN
	TON_WaitForRST_ALL(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_DRV_Reset:= 30;
ELSIF TON_WaitForRST_ALL.Q THEN
	TON_WaitForRST_ALL(IN:= FALSE, PT:= , Q=> , ET=> );
	distep_DRV_Reset:= 2000;
END_IF

(* ############################################################ *)
30:
ERR:= FALSE;
DONE:= TRUE;
distep_DRV_Reset:= 40;
(* ############################################################ *)
40:
IF (NOT START_RST) THEN
	DONE:= FALSE;
	ERR:= FALSE;
	distep_DRV_Reset:= 0;
END_IF


(* ############################################################ *)
(* ############################################################ *)
(* ############################################################ *)

(* ############################################################ *)
2000:
ERR:= TRUE;
DONE:= FALSE;
distep_DRV_Reset:= 2010;

(* ############################################################ *)
2010:
IF (NOT START_RST) THEN
	DONE:= FALSE;
	ERR:= FALSE;
	distep_DRV_Reset:= 0;
END_IF

(* ############################################################ *)

END_CASE
