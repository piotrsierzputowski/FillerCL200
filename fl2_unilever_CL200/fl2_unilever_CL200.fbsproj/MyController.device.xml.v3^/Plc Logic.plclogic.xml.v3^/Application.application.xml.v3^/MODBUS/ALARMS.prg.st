__METADATA__
{
  "v3Meta": {
    "objectGuid": "d92a3010-67cf-4282-a310-5b58a29513d5",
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
PROGRAM ALARMS
VAR
	xOn_Err0: BOOL;
	xOn_Err1: BOOL;
	xOn_Err2: BOOL;
	xOn_Err3: BOOL;
	xOn_Err4: BOOL;
	xOn_Err5: BOOL;
	xOn_Err6: BOOL;
	xOn_Err7: BOOL;
	xOn_Err8: BOOL;
	xOn_Err9: BOOL;
	xOn_Err10: BOOL;

END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(*
xMBErr_FromMFill:= xOn_Err0 OR xOn_Err1 OR xOn_Err2 OR xOn_Err3 OR xOn_Err4 OR xOn_Err5 OR
					xOn_Err6 OR xOn_Err7 OR xOn_Err8 OR xOn_Err9 OR xOn_Err10;
*)

(* ######################################################################################################### *)
ALR_CLR_AUTO ();

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF ((wMBErr0 AND 16#FFFE) <> 0) THEN		xOn_Err0:= TRUE;	ELSE	xOn_Err0:= FALSE;	END_IF
IF (wMBErr1 <> 0) THEN					xOn_Err1:= TRUE;	ELSE	xOn_Err1:= FALSE;	END_IF
IF (wMBErr2 <> 0) THEN					xOn_Err2:= TRUE;	ELSE	xOn_Err2:= FALSE;	END_IF
IF (wMBErr3 <> 0) THEN					xOn_Err3:= TRUE;	ELSE	xOn_Err3:= FALSE;	END_IF
IF (wMBErr4 <> 0) THEN					xOn_Err4:= TRUE;	ELSE	xOn_Err4:= FALSE;	END_IF
IF (wMBErr5 <> 0) THEN					xOn_Err5:= TRUE;	ELSE	xOn_Err5:= FALSE;	END_IF
IF (wMBErr6 <> 0) THEN					xOn_Err6:= TRUE;	ELSE	xOn_Err6:= FALSE;	END_IF
IF (wMBErr7 <> 0) THEN					xOn_Err7:= TRUE;	ELSE	xOn_Err7:= FALSE;	END_IF
IF (wMBErr8 <> 0) THEN					xOn_Err8:= TRUE;	ELSE	xOn_Err8:= FALSE;	END_IF
IF (wMBErr9 <> 0) THEN					xOn_Err9:= TRUE;	ELSE	xOn_Err9:= FALSE;	END_IF
(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* Error  CS40 *)
IF xOn_Err0 OR xOn_Err1 OR xOn_Err2 OR xOn_Err3 OR xOn_Err4 OR
	xOn_Err5 OR xOn_Err6 OR xOn_Err7 OR xOn_Err8 OR xOn_Err9 OR xOn_Err10 THEN
	wMBErr0:= wMBErr0 OR 16#0001;
	xMBErr_AWARIA:= TRUE;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (NOT xOn_Err0) AND (NOT xOn_Err1) AND (NOT xOn_Err2) AND (NOT xOn_Err3) AND (NOT xOn_Err4) AND 
	(NOT xOn_Err5) AND (NOT xOn_Err6) AND (NOT xOn_Err7) AND (NOT xOn_Err8) AND (NOT xOn_Err9) AND (NOT xOn_Err10) THEN
	wMBErr0:= wMBErr0 AND 16#0000;
	xMBErr_AWARIA:= FALSE;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
ALR_SET ();
ALR_CLR_FILL ();

(* ######################################################################################################### *)
(* ######################################################################################################### *)
