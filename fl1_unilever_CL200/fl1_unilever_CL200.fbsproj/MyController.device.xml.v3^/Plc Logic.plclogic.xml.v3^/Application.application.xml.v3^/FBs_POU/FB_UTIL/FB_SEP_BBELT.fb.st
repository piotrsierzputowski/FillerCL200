__METADATA__
{
  "v3Meta": {
    "objectGuid": "4979a7dd-b117-42fc-8327-eb5722b64d27",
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
FUNCTION_BLOCK FB_SEP_BBELT
VAR_INPUT
	sepSensor			: BOOL;
	work				: BOOL;
	beltsWork			: BOOL;
	ctrlPackInPax		: BOOL;
	ctrlPackSensor		: BOOL;
	
	
	//g_b_IN_SEP_SENS: BOOL;
	//g_b_MAN: BOOL;
	//g_B_SEP_MAN: BOOL;
	//g_b_WORK: BOOL;
	//g_b_WORK_PASY: BOOL;
	//g_b_WORK_EN: BOOL;
	//g_b_CTRL_PAX_PACK: BOOL;
	//g_b_CTRL_SENS_PAX_PACK: BOOL;
	//g_W_SEP_START: WORD;
	//g_W_SEP_STOP: WORD;
	//g_W_CONVEYOR_SPEED: WORD;
END_VAR
VAR_IN_OUT
	separator			: FB_ACTUATOR;
	ovrPax				: FB_OVR;
	ovrAfterBelts		: FB_OVR;
END_VAR
VAR_OUTPUT
END_VAR

VAR
	distep_Sep_BBelt			: DINT:= 0;
	xTrigSepSensor				: BOOL;
	R_TRIG_SEP_BBELT_SENS		: R_TRIG;
END_VAR

__IMPLEMENTATION__
(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
//g_UTIL_TIME_SEP_BBELT_START (g_W_Time:= g_W_SEP_START, g_W_Factor:= 1, g_W_ConveyorSpeed:= g_W_CONVEYOR_SPEED, g_TIME_OUT=> g_TIME_SEP_START);
//g_UTIL_TIME_SEP_BBELT_STOP (g_W_Time:= g_W_SEP_STOP, g_W_Factor:= 10, g_W_ConveyorSpeed:= 0, g_TIME_OUT=> g_TIME_SEP_STOP);

(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
(*IF g_b_MAN THEN
	g_b_SEP_OUT:= g_B_SEP_MAN;
ELSE
	g_b_SEP_OUT:= g_b_OutSepBBelt;
END_IF*)

IF work THEN
	separator.activate ();	
ELSE
	IF separator.state.out THEN
		separator.deactive ();	
	END_IF
END_IF

(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
R_TRIG_SEP_BBELT_SENS (CLK:= sepSensor, Q=> );
IF R_TRIG_SEP_BBELT_SENS.Q THEN
	xTrigSepSensor:= TRUE;
END_IF
IF (NOT sepSensor) THEN
	xTrigSepSensor:= FALSE;
END_IF


//.g_REAL_TrnOpakSpeed:= WORD_TO_REAL (wMB_Predk_Pod_Opak_Z1 );
(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
CASE distep_Sep_BBelt OF

(* ################################################# *)
0:
IF work AND (NOT separator.state.out) THEN
	xTrigSepSensor:= FALSE;
	distep_Sep_BBelt:= 10;
ELSIF work AND separator.state.out THEN
	xTrigSepSensor:= FALSE;
	distep_Sep_BBelt:= 120;
END_IF

(* ################################################# *)
10:
(* Wysuniecie separatora *)
IF xTrigSepSensor THEN
	distep_Sep_BBelt:= 20;
ELSIF beltsWork AND (NOT ovrPax.g_b_OUT) AND (NOT ovrAfterBelts.g_b_OUT) AND sepSensor THEN
	distep_Sep_BBelt:= 100;	
ELSIF (NOT work) THEN
	distep_Sep_BBelt:= 0;
END_IF

(* ################################################# *)
20:
distep_Sep_BBelt:= 100;

(* ################################################# *)
100:
separator.start ();
IF separator.state.out THEN
	distep_Sep_BBelt:= 120;
ELSIF (NOT work) THEN
	distep_Sep_BBelt:= 0;	
END_IF


(* ################################################# *)
120:
IF beltsWork AND (NOT ovrPax.g_b_OUT) AND (NOT ovrAfterBelts.g_b_OUT) AND (ctrlPackSensor OR (NOT ctrlPackInPax)) THEN
	distep_Sep_BBelt:= 200;	
ELSIF (NOT work) THEN
	distep_Sep_BBelt:= 0;	
END_IF

(* ################################################# *)
200:
separator.stop ();
IF (NOT separator.state.out) THEN
	distep_Sep_BBelt:= 220;
ELSIF (NOT beltsWork) THEN
	separator.fastStart ();
	distep_Sep_BBelt:= 200;
END_IF

(* ################################################# *)
220:
xTrigSepSensor:= FALSE;
IF (NOT sepSensor) THEN 
	distep_Sep_BBelt:= 10;
END_IF

END_CASE


(* ################################################################################################################################################# *)
(* ################################################################################################################################################# *)
