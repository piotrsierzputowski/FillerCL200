__METADATA__
{
  "v3Meta": {
    "objectGuid": "e0dedbbf-911e-4a02-a203-5a18b7b4e42b",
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
PROGRAM MAN_NOZZLES_CENTR
VAR
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################# *)
(* Obsluga ruchu manualnego *)
(* ####################################################################################### *)
xMBRun_Go_Step_NozzlesUp		:= R40079.10;
xMBRun_Go_Step_NozzlesDown		:= R40079.11;
xMBStop_Go_Step_NozzlesUp		:= R40080.10;
xMBStop_Go_Step_NozzlesDown		:= R40080.11;

xMBRun_Go_Step_CentrUp			:= R40079.12;
xMBRun_Go_Step_CentrDown		:= R40079.13;
xMBStop_Go_Step_CentrUp			:= R40080.12;
xMBStop_Go_Step_CentrDown		:= R40080.13;

(* ###################################################################################################################### *)
IF xMBRun_Go_Step_NozzlesUp (*AND xIn_TrayInSens*) THEN
	xMBRun_Go_Step_NozzlesUp:= FALSE;
	xMB_NozzleColision:= FALSE;
	xNozzle_Man_Cw:= TRUE;
	R40079:= R40079 AND ( 2#1111_1011_1111_1111);
(*ELSIF xMBRun_Go_Step_NozzlesUp AND (NOT xIn_TrayInSens) AND (NOT xMB_NozzleColision) THEN
	xMBRun_Go_Step_NozzlesUp:= FALSE;	
	xNozzle_Man_Cw:= FALSE;
	xMB_NozzleColision:= TRUE;
	R40079:= R40079 AND ( 2#1111_1011_1111_1111);*)
END_IF
IF xMBStop_Go_Step_NozzlesUp THEN
	xMBStop_Go_Step_NozzlesUp:= FALSE;
	xNozzle_Man_Cw:= FALSE;
	R40080:= R40080 AND ( 2#1111_1011_1111_1111);
END_IF

IF xMBRun_Go_Step_NozzlesDown AND xIn_TrayInSens THEN
	xMBRun_Go_Step_NozzlesDown:= FALSE;
	xMB_NozzleColision:= FALSE;
	xNozzle_Man_Ccw:= TRUE;
	R40079:= R40079 AND ( 2#1111_0111_1111_1111);
ELSIF xMBRun_Go_Step_NozzlesDown AND (NOT xIn_TrayInSens) AND (NOT xMB_NozzleColision) THEN
	xMBRun_Go_Step_NozzlesDown:= FALSE;
	xNozzle_Man_Ccw:= FALSE;
	xMB_NozzleColision:= TRUE;
	R40079:= R40079 AND ( 2#1111_0111_1111_1111);
END_IF
IF xMBStop_Go_Step_NozzlesDown THEN
	xMBStop_Go_Step_NozzlesDown:= FALSE;
	xNozzle_Man_Ccw:= FALSE;
	R40080:= R40080 AND ( 2#1111_0111_1111_1111);
END_IF


(* ###################################################################################################################### *)
IF xMBRun_Go_Step_CentrUp THEN
	xMBRun_Go_Step_CentrUp:= FALSE;
	xCw_Centr:= TRUE;
	R40079:= R40079 AND ( 2#1110_1111_1111_1111);
END_IF
IF xMBStop_Go_Step_CentrUp THEN
	xMBStop_Go_Step_CentrUp:= FALSE;
	xCw_Centr:= FALSE;
	R40080:= R40080 AND ( 2#1110_1111_1111_1111);
END_IF

IF xMBRun_Go_Step_CentrDown THEN
	xMBRun_Go_Step_CentrDown:= FALSE;
	xCcw_Centr:= TRUE;
	R40079:= R40079 AND ( 2#1101_1111_1111_1111);
END_IF
IF xMBStop_Go_Step_CentrDown THEN
	xMBStop_Go_Step_CentrDown:= FALSE;
	xCcw_Centr:= FALSE;
	R40080:= R40080 AND ( 2#1101_1111_1111_1111);
END_IF

(* ###################################################################################################################### *)
