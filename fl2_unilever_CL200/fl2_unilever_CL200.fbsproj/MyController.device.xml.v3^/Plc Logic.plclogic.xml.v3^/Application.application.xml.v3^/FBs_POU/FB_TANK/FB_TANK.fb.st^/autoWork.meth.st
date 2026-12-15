__METADATA__
{
  "v3Meta": {
    "objectGuid": "74eea74e-475a-44ce-bb56-d110a628dfaf",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD autoWork
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ################################################# *)
CASE distep_Auto OF

(* ################################################# *)
0:
IF (NOT param.workMode) AND xTankRunAuto AND param.extPumpON THEN
	distep_Auto:= 1000;	
ELSIF param.workMode AND xTankRunAuto AND param.extPumpON THEN
	distep_Auto:= 2000;
END_IF

(* ########################################################################### *)
(* ################################################# *)
100:
xOutPump:= FALSE;
xTankRunAuto:= FALSE;
distep_Auto:= 0;


(* ########################################################################### *)
(* ################################################# *)
1000:
(* Refilling up to MAX sensor *)
IF  xTankRunAuto AND (NOT state.xUpLevel) THEN
	IF param.extPumpON THEN
		xOutPump:= TRUE;
	END_IF
	distep_Auto:= 1010;
ELSIF (NOT xTankRunAuto) THEN
	distep_Auto:= 100;
ELSIF xError THEN
	distep_Auto:= 100;
END_IF

(* ################################################# *)
1010:
IF xTankRunAuto AND state.xUpLevel THEN
	distep_Auto:= 1020;
ELSIF (NOT xOutPump) THEN
	distep_Auto:= 1020;	
ELSIF (NOT xTankRunAuto) THEN
	distep_Auto:= 100;
ELSIF xError THEN
	distep_Auto:= 100;
END_IF

(* ################################################# *)
1020:
xOutPump:= FALSE;
distep_Auto:= 1000;

(* ########################################################################### *)
(* ################################################# *)
2000:
(* Refilling between MIN and MAX sensors *)
IF  xTankRunAuto AND (NOT state.xDownLevel) AND (NOT state.xUpLevel) THEN
	IF param.extPumpON THEN
		xOutPump:= TRUE;
	END_IF
	distep_Auto:= 2010;
ELSIF (NOT xTankRunAuto) THEN
	distep_Auto:= 100;
ELSIF xError THEN
	distep_Auto:= 100;
END_IF

(* ################################################# *)
2010:
IF xTankRunAuto AND state.xUpLevel THEN
	distep_Auto:= 2020;
ELSIF (NOT xOutPump) THEN
	distep_Auto:= 2020;	
ELSIF (NOT xTankRunAuto) THEN
	distep_Auto:= 100;
ELSIF xError THEN
	distep_Auto:= 100;
END_IF

(* ################################################# *)
2020:
xOutPump:= FALSE;
distep_Auto:= 2000;


END_CASE
(* ######################################################################################################### *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
