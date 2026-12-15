__METADATA__
{
  "v3Meta": {
    "objectGuid": "27056d0e-aace-42e6-b007-a639e089d29b",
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
PROGRAM ALR_SET_TANK
(*
	Purpose     : Merges buffer tank alarm-set requests into the tank Modbus alarm words and sets the tank global fault flag.
	Called from : ALARMS_TANK
*)
VAR
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* MFILL *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err0_SET <>0) THEN
	g_W_Tank_MBErr0:= g_W_Tank_MBErr0 OR g_W_Tank_Err0_SET;
	
	IF (g_W_Tank_Err0_SET.15) THEN
		xTank_MBErr_Ext_Err:= TRUE;
	END_IF
	IF (g_W_Tank_MBErr0 <> 0) THEN
		xTank_MBErr_FAULT:= TRUE;
		g_W_Tank_MBErr0:= g_W_Tank_MBErr0 OR ( 2#0000_0000_0000_0001);
	END_IF
	g_W_Tank_Err0_SET:= 0;
END_IF


(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err1_SET <>0) THEN
	g_W_Tank_MBErr1:= g_W_Tank_MBErr1 OR g_W_Tank_Err1_SET;
	IF (g_W_Tank_MBErr1 <> 0) THEN
		xTank_MBErr_FAULT:= TRUE;
		g_W_Tank_MBErr0:= g_W_Tank_MBErr0 OR ( 2#0000_0000_0000_0001);
	END_IF
	g_W_Tank_Err1_SET:= 0;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err2_SET <>0) THEN
	g_W_Tank_MBErr2:= g_W_Tank_MBErr2 OR g_W_Tank_Err2_SET;
	IF (g_W_Tank_MBErr2 <> 0) THEN
		xTank_MBErr_FAULT:= TRUE;
		g_W_Tank_MBErr0:= g_W_Tank_MBErr0 OR ( 2#0000_0000_0000_0001);
	END_IF
	g_W_Tank_Err2_SET:= 0;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err3_SET <>0) THEN
	g_W_Tank_MBErr3:= g_W_Tank_MBErr3 OR g_W_Tank_Err3_SET;
	IF (g_W_Tank_MBErr3 <> 0) THEN
		xTank_MBErr_FAULT:= TRUE;
		g_W_Tank_MBErr0:= g_W_Tank_MBErr0 OR ( 2#0000_0000_0000_0001);
	END_IF
	g_W_Tank_Err3_SET:= 0;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)
IF (g_W_Tank_Err4_SET <>0) THEN
	g_W_Tank_MBErr4:= g_W_Tank_MBErr4 OR g_W_Tank_Err4_SET;
	IF (g_W_Tank_MBErr4 <> 0) THEN
		xTank_MBErr_FAULT:= TRUE;
		g_W_Tank_MBErr0:= g_W_Tank_MBErr0 OR ( 2#0000_0000_0000_0001);
	END_IF
	g_W_Tank_Err4_SET:= 0;
END_IF

(* ######################################################################################################### *)
(* ######################################################################################################### *)




(* ######################################################################################################### *)
(* ######################################################################################################### *)
