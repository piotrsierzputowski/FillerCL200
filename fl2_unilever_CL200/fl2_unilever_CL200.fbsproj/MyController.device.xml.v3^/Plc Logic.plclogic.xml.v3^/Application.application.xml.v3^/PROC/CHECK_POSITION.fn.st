__METADATA__
{
  "v3Meta": {
    "objectGuid": "5b4c51f8-33e4-4613-b4f9-f47e0aa157d2",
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
FUNCTION CHECK_POSITION : BOOL
(*
	Purpose     : Checks whether an axis actual position is within a margin of the target, handling rotary axis wrap-around.
	Called from : FB_NOZZLE_POS_CLEAN, WORK_ALL, worker_nozzle_for_clean
	Returns     : BOOL
	Inputs      : g_R_Act_POS, g_R_Target_POS, rMargin_POS, g_b_Type
*)
VAR_INPUT
	g_R_Act_POS: REAL;
	g_R_Target_POS: REAL;
	rMargin_POS: REAL;
	g_b_Type: BOOL;
END_VAR
VAR
	g_b_POS_OK: BOOL;
	g_R_Diff_POS: REAL;
	g_R_Act_Tmp_POS: REAL;
END_VAR
__IMPLEMENTATION__
(* ####################################################################################################################### *)
(* ####################################################################################################################### *)
(* ####################################################################################################################### *)
(* ################################################# *)
IF g_b_Type  THEN
	(* Rotart Axis *)
	IF (g_R_Act_POS > 3599) AND (g_R_Act_POS <= 3600) THEN
		g_R_Act_Tmp_POS:= g_R_Act_POS - 3600;
	ELSE
		g_R_Act_Tmp_POS:= g_R_Act_POS;
	END_IF
	g_R_Diff_POS:= g_R_Act_Tmp_POS - g_R_Target_POS;

	IF  ( ABS(g_R_Diff_POS) < rMargin_POS) THEN
		CHECK_POSITION:= TRUE;
	ELSE
		CHECK_POSITION:= FALSE;
	END_IF
ELSE
	g_R_Diff_POS:= g_R_Act_POS - g_R_Target_POS;

	IF  ( ABS(g_R_Diff_POS) < rMargin_POS) THEN
		CHECK_POSITION:= TRUE;
	ELSE
		CHECK_POSITION:= FALSE;
	END_IF
END_IF


(* ####################################################################################################################### *)
(* ####################################################################################################################### *)
