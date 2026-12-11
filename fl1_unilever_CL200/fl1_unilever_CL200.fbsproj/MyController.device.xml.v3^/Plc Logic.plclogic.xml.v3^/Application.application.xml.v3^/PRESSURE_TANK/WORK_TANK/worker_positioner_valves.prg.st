__METADATA__
{
  "v3Meta": {
    "objectGuid": "4def409b-3695-40d4-90ed-4dcece01e45b",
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
PROGRAM worker_positioner_valves
VAR
	xAllBurkertPosOk		: BOOL;
	
	avgFlow		: ARRAY [1..MAX_NR_NOZZLES] OF REAL;
	idx			: UINT;
	R_TRIG_Dosing	: R_TRIG;
	R_TRIG_Error	: R_TRIG;
	DosingCycleTimeErr	: BOOL;
	R_TRIG_SetCorr	: R_TRIG;
	inx 		: UINT;
	xSetAllBurkert : BOOL;
	rTotalDose	: REAL;
	distep_BurkertOffSafety		: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
IF NOT machine.config.burkertEn THEN
	 xAllBurkertPosOk:=TRUE;
	 RETURN;
 END_IF

(* ###################################################################################################################### *)
CASE distep_BurkertOffSafety OF
	
0:
IF (NOT machine.safetyStatus.fillerRDY) OR ETH_PDPToFl_SafetyOff THEN
	distep_BurkertOffSafety:= 10;
END_IF

10:
FOR inx:= 1 TO MAX_NR_NOZZLES DO
//	machine.vBurkPos[inx].param.workPosition:= 0;
//	machine.vBurkPos[inx].setPosition ();
	machine.vBurkPos[inx].closeValve ();	
END_FOR
distep_BurkertOffSafety:= 20;
(*IF machine.safetyStatus.fillerRDY AND (NOT ETH_PDPToFl2_SafetyOff) THEN
	distep_BurkertOffSafety:= 0;	
END_IF*)

20:
IF machine.safetyStatus.fillerRDY AND NOT ETH_PDPToFl_SafetyOff THEN
	distep_BurkertOffSafety:= 0;	
END_IF


END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)


xMBRun_BukertAll_Setpoint:=R40067.15;

IF xMBRun_BukertAll_Setpoint THEN
	machine.CorrectPositions.ClearCorrection();
	wMB_BurkertAllActPos:=wMB_BurkertAllSetPoint;
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].setPosition ();	
	END_FOR
	xMBRun_BukertAll_Setpoint:=FALSE;
	R40067:=R40067 AND (2#0111_1111_1111_1111);
END_IF


(* ###################################################################################################################### *)

xMBClose_BukertAll:=R40067.8;

IF xMBClose_BukertAll THEN
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].closeValve ();	
	END_FOR
	xMBClose_BukertAll:=FALSE;
	R40067:=R40067 AND (2#1111_1110_1111_1111);
END_IF

(* ###################################################################################################################### *)

xMBOpen_BukertAll:=R40067.9;

IF xMBOpen_BukertAll OR xPositionerValvesOpenAll THEN
	xPositionerValvesOpenAll:=FALSE;
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		machine.vBurkPos[inx].openValve ();	
	END_FOR
	xMBOpen_BukertAll:=FALSE;
	R40067:=R40067 AND (2#1111_1101_1111_1111);
END_IF


(* ###################################################################################################################### *)

xMBRun_Bukert1_Setpoint:=R40065.0;

IF xMBRun_Bukert1_Setpoint THEN
	machine.vBurkPos[1].setPosition();
	xMBRun_Bukert1_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_1111_1110);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[1].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[1].param.workPosition:=(wMB_Burkert1Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[1])/10.0;
ELSE
	machine.vBurkPos[1].param.workPosition:= 0;
END_IF

machine.vBurkPos[1](
	PQI_Input:=PQI_burkert_2_1,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[1].param,
	actPosition1:=IwNozzle1Burkert_pos1,
	actPosition2:=IwNozzle1Burkert_pos2,
	statusWord:=IwNozzle1Burkert_status,
	state=>,
	outputPosition1=>QwNozzle1Burkert_SetPos1,
	outputPosition2=>QwNozzle1Burkert_SetPos2);
	
wMB_Burkert1ActPos:=REAL_TO_WORD(machine.vBurkPos[1].state.actPosition*10);

IF machine.vBurkPos[1].state.error OR machine.vBurkPos[1].state.commErr OR machine.vBurkPos[1].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle01_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[1].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert2_Setpoint:=R40065.1;

IF xMBRun_Bukert2_Setpoint THEN
	machine.vBurkPos[2].setPosition();
	xMBRun_Bukert2_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_1111_1101);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[2].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[2].param.workPosition:=(wMB_Burkert2Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[2])/10.0;
ELSE
	machine.vBurkPos[2].param.workPosition:= 0;
END_IF

machine.vBurkPos[2](
	PQI_Input:=PQI_burkert_2_1,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[2].param,
	actPosition1:=IwNozzle2Burkert_pos1,
	actPosition2:=IwNozzle2Burkert_pos2,
	statusWord:=IwNozzle2Burkert_status,
	state=>,
	outputPosition1=>QwNozzle2Burkert_SetPos1,
	outputPosition2=>QwNozzle2Burkert_SetPos2);
	
wMB_Burkert2ActPos:=REAL_TO_WORD(machine.vBurkPos[2].state.actPosition*10);

IF machine.vBurkPos[2].state.error OR machine.vBurkPos[2].state.commErr OR machine.vBurkPos[2].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle02_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[2].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert3_Setpoint:=R40065.2;

IF xMBRun_Bukert3_Setpoint THEN
	machine.vBurkPos[3].setPosition();
	xMBRun_Bukert3_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_1111_1011);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[3].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[3].param.workPosition:=(wMB_Burkert3Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[3])/10.0;
ELSE
	machine.vBurkPos[3].param.workPosition:= 0;
END_IF

machine.vBurkPos[3](
	PQI_Input:=PQI_burkert_4_3,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[3].param,
	actPosition1:=IwNozzle3Burkert_pos1,
	actPosition2:=IwNozzle3Burkert_pos2,
	statusWord:=IwNozzle3Burkert_status,
	state=>,
	outputPosition1=>QwNozzle3Burkert_SetPos1,
	outputPosition2=>QwNozzle3Burkert_SetPos2);
	
wMB_Burkert3ActPos:=REAL_TO_WORD(machine.vBurkPos[3].state.actPosition*10);

IF machine.vBurkPos[3].state.error OR machine.vBurkPos[3].state.commErr OR machine.vBurkPos[3].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle03_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[3].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert4_Setpoint:=R40065.3;

IF xMBRun_Bukert4_Setpoint THEN
	machine.vBurkPos[4].setPosition();
	xMBRun_Bukert4_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_1111_0111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[4].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[4].param.workPosition:=(wMB_Burkert4Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[4])/10.0;
ELSE
	machine.vBurkPos[4].param.workPosition:= 0;
END_IF

machine.vBurkPos[4](
	PQI_Input:=PQI_burkert_4_3,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[4].param,
	actPosition1:=IwNozzle4Burkert_pos1,
	actPosition2:=IwNozzle4Burkert_pos2,
	statusWord:=IwNozzle4Burkert_status,
	state=>,
	outputPosition1=>QwNozzle4Burkert_SetPos1,
	outputPosition2=>QwNozzle4Burkert_SetPos2);
	
wMB_Burkert4ActPos:=REAL_TO_WORD(machine.vBurkPos[4].state.actPosition*10);

IF machine.vBurkPos[4].state.error OR machine.vBurkPos[4].state.commErr OR machine.vBurkPos[4].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle04_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[4].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert5_Setpoint:=R40065.4;

IF xMBRun_Bukert5_Setpoint THEN
	machine.vBurkPos[5].setPosition();
	xMBRun_Bukert5_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_1110_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[5].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[5].param.workPosition:=(wMB_Burkert5Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[5])/10.0;
ELSE
	machine.vBurkPos[5].param.workPosition:= 0;
END_IF

machine.vBurkPos[5](
	PQI_Input:=PQI_burkert_5_6,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[5].param,
	actPosition1:=IwNozzle5Burkert_pos1,
	actPosition2:=IwNozzle5Burkert_pos2,
	statusWord:=IwNozzle5Burkert_status,
	state=>,
	outputPosition1=>QwNozzle5Burkert_SetPos1,
	outputPosition2=>QwNozzle5Burkert_SetPos2);
	
wMB_Burkert5ActPos:=REAL_TO_WORD(machine.vBurkPos[5].state.actPosition*10);

IF machine.vBurkPos[5].state.error OR machine.vBurkPos[5].state.commErr OR machine.vBurkPos[5].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle05_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[5].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert6_Setpoint:=R40065.5;

IF xMBRun_Bukert6_Setpoint THEN
	machine.vBurkPos[6].setPosition();
	xMBRun_Bukert6_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_1101_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[6].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[6].param.workPosition:=(wMB_Burkert6Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[6])/10.0;
ELSE
	machine.vBurkPos[6].param.workPosition:= 0;
END_IF

machine.vBurkPos[6](
	PQI_Input:=PQI_burkert_5_6,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[6].param,
	actPosition1:=IwNozzle6Burkert_pos1,
	actPosition2:=IwNozzle6Burkert_pos2,
	statusWord:=IwNozzle6Burkert_status,
	state=>,
	outputPosition1=>QwNozzle6Burkert_SetPos1,
	outputPosition2=>QwNozzle6Burkert_SetPos2);
	
wMB_Burkert6ActPos:=REAL_TO_WORD(machine.vBurkPos[6].state.actPosition*10);

IF machine.vBurkPos[6].state.error OR machine.vBurkPos[6].state.commErr OR machine.vBurkPos[6].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle06_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[6].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert7_Setpoint:=R40065.6;

IF xMBRun_Bukert7_Setpoint THEN
	machine.vBurkPos[7].setPosition();
	xMBRun_Bukert7_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_1011_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[7].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[7].param.workPosition:=(wMB_Burkert7Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[7])/10.0;
ELSE
	machine.vBurkPos[7].param.workPosition:= 0;
END_IF

machine.vBurkPos[7](
	PQI_Input:=PQI_burkert_7_8,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[7].param,
	actPosition1:=IwNozzle7Burkert_pos1,
	actPosition2:=IwNozzle7Burkert_pos2,
	statusWord:=IwNozzle7Burkert_status,
	state=>,
	outputPosition1=>QwNozzle7Burkert_SetPos1,
	outputPosition2=>QwNozzle7Burkert_SetPos2);
	
wMB_Burkert7ActPos:=REAL_TO_WORD(machine.vBurkPos[7].state.actPosition*10);

IF machine.vBurkPos[7].state.error OR machine.vBurkPos[7].state.commErr OR machine.vBurkPos[7].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle07_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[7].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert8_Setpoint:=R40065.7;

IF xMBRun_Bukert8_Setpoint THEN
	machine.vBurkPos[8].setPosition();
	xMBRun_Bukert8_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1111_0111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[8].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[8].param.workPosition:=(wMB_Burkert8Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[8])/10.0;
ELSE
	machine.vBurkPos[8].param.workPosition:= 0;
END_IF

machine.vBurkPos[8](
	PQI_Input:=PQI_burkert_7_8,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[8].param,
	actPosition1:=IwNozzle8Burkert_pos1,
	actPosition2:=IwNozzle8Burkert_pos2,
	statusWord:=IwNozzle8Burkert_status,
	state=>,
	outputPosition1=>QwNozzle8Burkert_SetPos1,
	outputPosition2=>QwNozzle8Burkert_SetPos2);
	
wMB_Burkert8ActPos:=REAL_TO_WORD(machine.vBurkPos[8].state.actPosition*10);

IF machine.vBurkPos[8].state.error OR machine.vBurkPos[8].state.commErr OR machine.vBurkPos[8].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle08_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[8].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert9_Setpoint:=R40065.8;

IF xMBRun_Bukert9_Setpoint THEN
	machine.vBurkPos[9].setPosition();
	xMBRun_Bukert9_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1110_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[9].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[9].param.workPosition:=(wMB_Burkert9Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[9])/10.0;
ELSE
	machine.vBurkPos[9].param.workPosition:= 0;
END_IF

machine.vBurkPos[9](
	PQI_Input:=PQI_burkert_10_9,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[9].param,
	actPosition1:=IwNozzle9Burkert_pos1,
	actPosition2:=IwNozzle9Burkert_pos2,
	statusWord:=IwNozzle9Burkert_status,
	state=>,
	outputPosition1=>QwNozzle9Burkert_SetPos1,
	outputPosition2=>QwNozzle9Burkert_SetPos2);
	
wMB_Burkert9ActPos:=REAL_TO_WORD(machine.vBurkPos[9].state.actPosition*10);

IF machine.vBurkPos[9].state.error OR machine.vBurkPos[9].state.commErr OR machine.vBurkPos[9].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle09_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[9].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert10_Setpoint:=R40065.9;

IF xMBRun_Bukert10_Setpoint THEN
	machine.vBurkPos[10].setPosition();
	xMBRun_Bukert10_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1101_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[10].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[10].param.workPosition:=(wMB_Burkert10Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[10])/10.0;
ELSE
	machine.vBurkPos[10].param.workPosition:= 0;
END_IF

machine.vBurkPos[10](
	PQI_Input:=PQI_burkert_10_9,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[10].param,
	actPosition1:=IwNozzle10Burkert_pos1,
	actPosition2:=IwNozzle10Burkert_pos2,
	statusWord:=IwNozzle10Burkert_status,
	state=>,
	outputPosition1=>QwNozzle10Burkert_SetPos1,
	outputPosition2=>QwNozzle10Burkert_SetPos2);
	
wMB_Burkert10ActPos:=REAL_TO_WORD(machine.vBurkPos[10].state.actPosition*10);

IF machine.vBurkPos[10].state.error OR machine.vBurkPos[10].state.commErr OR machine.vBurkPos[10].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle10_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[10].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert11_Setpoint:=R40065.10;

IF xMBRun_Bukert11_Setpoint THEN
	machine.vBurkPos[11].setPosition();
	xMBRun_Bukert11_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_1011_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[11].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[11].param.workPosition:=(wMB_Burkert11Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[11])/10.0;
ELSE
	machine.vBurkPos[11].param.workPosition:= 0;
END_IF

machine.vBurkPos[11](
	PQI_Input:=PQI_burkert_12_11,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[11].param,
	actPosition1:=IwNozzle11Burkert_pos1,
	actPosition2:=IwNozzle11Burkert_pos2,
	statusWord:=IwNozzle11Burkert_status,
	state=>,
	outputPosition1=>QwNozzle11Burkert_SetPos1,
	outputPosition2=>QwNozzle11Burkert_SetPos2);
	
wMB_Burkert11ActPos:=REAL_TO_WORD(machine.vBurkPos[11].state.actPosition*10);

IF machine.vBurkPos[11].state.error OR machine.vBurkPos[11].state.commErr OR machine.vBurkPos[11].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle11_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[11].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert12_Setpoint:=R40065.11;

IF xMBRun_Bukert12_Setpoint THEN
	machine.vBurkPos[12].setPosition();
	xMBRun_Bukert12_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1111_0111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[12].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[12].param.workPosition:=(wMB_Burkert12Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[12])/10.0;
ELSE
	machine.vBurkPos[12].param.workPosition:= 0;
END_IF

machine.vBurkPos[12](
	PQI_Input:=PQI_burkert_12_11,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[12].param,
	actPosition1:=IwNozzle12Burkert_pos1,
	actPosition2:=IwNozzle12Burkert_pos2,
	statusWord:=IwNozzle12Burkert_status,
	state=>,
	outputPosition1=>QwNozzle12Burkert_SetPos1,
	outputPosition2=>QwNozzle12Burkert_SetPos2);
	
wMB_Burkert12ActPos:=REAL_TO_WORD(machine.vBurkPos[12].state.actPosition*10);

IF machine.vBurkPos[12].state.error OR machine.vBurkPos[12].state.commErr OR machine.vBurkPos[12].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle12_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[12].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert13_Setpoint:=R40065.12;

IF xMBRun_Bukert13_Setpoint THEN
	machine.vBurkPos[13].setPosition();
	xMBRun_Bukert13_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1110_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[13].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[13].param.workPosition:=(wMB_Burkert13Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[13])/10.0;
ELSE
	machine.vBurkPos[13].param.workPosition:= 0;
END_IF

machine.vBurkPos[13](
	PQI_Input:=PQI_burkert_13_14,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[13].param,
	actPosition1:=IwNozzle13Burkert_pos1,
	actPosition2:=IwNozzle13Burkert_pos2,
	statusWord:=IwNozzle13Burkert_status,
	state=>,
	outputPosition1=>QwNozzle13Burkert_SetPos1,
	outputPosition2=>QwNozzle13Burkert_SetPos2);
	
wMB_Burkert13ActPos:=REAL_TO_WORD(machine.vBurkPos[13].state.actPosition*10);

IF machine.vBurkPos[13].state.error OR machine.vBurkPos[13].state.commErr OR machine.vBurkPos[13].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle13_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[13].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert14_Setpoint:=R40065.13;

IF xMBRun_Bukert14_Setpoint THEN
	machine.vBurkPos[14].setPosition();
	xMBRun_Bukert14_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1101_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[14].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[14].param.workPosition:=(wMB_Burkert14Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[14])/10.0;
ELSE
	machine.vBurkPos[14].param.workPosition:= 0;
END_IF

machine.vBurkPos[14](
	PQI_Input:=PQI_burkert_13_14,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[14].param,
	actPosition1:=IwNozzle14Burkert_pos1,
	actPosition2:=IwNozzle14Burkert_pos2,
	statusWord:=IwNozzle14Burkert_status,
	state=>,
	outputPosition1=>QwNozzle14Burkert_SetPos1,
	outputPosition2=>QwNozzle14Burkert_SetPos2);
	
wMB_Burkert14ActPos:=REAL_TO_WORD(machine.vBurkPos[14].state.actPosition*10);

IF machine.vBurkPos[14].state.error OR machine.vBurkPos[14].state.commErr OR machine.vBurkPos[14].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle14_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[14].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert15_Setpoint:=R40065.14;

IF xMBRun_Bukert15_Setpoint THEN
	machine.vBurkPos[15].setPosition();
	xMBRun_Bukert15_Setpoint:=FALSE;
	R40065:=R40065 AND (2#1011_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[15].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[15].param.workPosition:=(wMB_Burkert15Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[15])/10.0;
ELSE
	machine.vBurkPos[15].param.workPosition:= 0;
END_IF

machine.vBurkPos[15](
	PQI_Input:=PQI_burkert_15_16,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[15].param,
	actPosition1:=IwNozzle15Burkert_pos1,
	actPosition2:=IwNozzle15Burkert_pos2,
	statusWord:=IwNozzle15Burkert_status,
	state=>,
	outputPosition1=>QwNozzle15Burkert_SetPos1,
	outputPosition2=>QwNozzle15Burkert_SetPos2);
	
wMB_Burkert15ActPos:=REAL_TO_WORD(machine.vBurkPos[15].state.actPosition*10);

IF machine.vBurkPos[15].state.error OR machine.vBurkPos[15].state.commErr OR machine.vBurkPos[15].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle15_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[15].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert16_Setpoint:=R40065.15;

IF xMBRun_Bukert16_Setpoint THEN
	machine.vBurkPos[16].setPosition();
	xMBRun_Bukert16_Setpoint:=FALSE;
	R40065:=R40065 AND (2#0111_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[16].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[16].param.workPosition:=(wMB_Burkert16Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[16])/10.0;
ELSE
	machine.vBurkPos[16].param.workPosition:= 0;
END_IF

machine.vBurkPos[16](
	PQI_Input:=PQI_burkert_15_16,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[16].param,
	actPosition1:=IwNozzle16Burkert_pos1,
	actPosition2:=IwNozzle16Burkert_pos2,
	statusWord:=IwNozzle16Burkert_status,
	state=>,
	outputPosition1=>QwNozzle16Burkert_SetPos1,
	outputPosition2=>QwNozzle16Burkert_SetPos2);
	
wMB_Burkert16ActPos:=REAL_TO_WORD(machine.vBurkPos[16].state.actPosition*10);

IF machine.vBurkPos[16].state.error OR machine.vBurkPos[16].state.commErr OR machine.vBurkPos[16].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle16_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[16].clrErrors();
END_IF


(* ###################################################################################################################### *)
xMBRun_Bukert17_Setpoint:=R40066.0;

IF xMBRun_Bukert17_Setpoint THEN
	machine.vBurkPos[17].setPosition();
	xMBRun_Bukert17_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_1111_1110);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[17].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[17].param.workPosition:=(wMB_Burkert17Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[17])/10.0;
ELSE
	machine.vBurkPos[17].param.workPosition:= 0;
END_IF

machine.vBurkPos[17](
	PQI_Input:=PQI_burkert_18_17,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[17].param,
	actPosition1:=IwNozzle17Burkert_pos1,
	actPosition2:=IwNozzle17Burkert_pos2,
	statusWord:=IwNozzle17Burkert_status,
	state=>,
	outputPosition1=>QwNozzle17Burkert_SetPos1,
	outputPosition2=>QwNozzle17Burkert_SetPos2);
	
wMB_Burkert17ActPos:=REAL_TO_WORD(machine.vBurkPos[17].state.actPosition*10);

IF machine.vBurkPos[17].state.error OR machine.vBurkPos[17].state.commErr OR machine.vBurkPos[17].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle17_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[17].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert18_Setpoint:=R40066.1;

IF xMBRun_Bukert18_Setpoint THEN
	machine.vBurkPos[18].setPosition();
	xMBRun_Bukert18_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_1111_1101);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[18].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[18].param.workPosition:=(wMB_Burkert18Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[18])/10.0;
ELSE
	machine.vBurkPos[18].param.workPosition:= 0;
END_IF

machine.vBurkPos[18](
	PQI_Input:=PQI_burkert_18_17,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[18].param,
	actPosition1:=IwNozzle18Burkert_pos1,
	actPosition2:=IwNozzle18Burkert_pos2,
	statusWord:=IwNozzle18Burkert_status,
	state=>,
	outputPosition1=>QwNozzle18Burkert_SetPos1,
	outputPosition2=>QwNozzle18Burkert_SetPos2);
	
wMB_Burkert18ActPos:=REAL_TO_WORD(machine.vBurkPos[18].state.actPosition*10);

IF machine.vBurkPos[18].state.error OR machine.vBurkPos[18].state.commErr OR machine.vBurkPos[18].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle18_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[18].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert19_Setpoint:=R40066.2;

IF xMBRun_Bukert19_Setpoint THEN
	machine.vBurkPos[19].setPosition();
	xMBRun_Bukert19_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_1111_1011);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[19].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[19].param.workPosition:=(wMB_Burkert19Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[19])/10.0;
ELSE
	machine.vBurkPos[19].param.workPosition:= 0;
END_IF

machine.vBurkPos[19](
	PQI_Input:=PQI_burkert_20_19,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[19].param,
	actPosition1:=IwNozzle19Burkert_pos1,
	actPosition2:=IwNozzle19Burkert_pos2,
	statusWord:=IwNozzle19Burkert_status,
	state=>,
	outputPosition1=>QwNozzle19Burkert_SetPos1,
	outputPosition2=>QwNozzle19Burkert_SetPos2);
	
wMB_Burkert19ActPos:=REAL_TO_WORD(machine.vBurkPos[19].state.actPosition*10);

IF machine.vBurkPos[19].state.error OR machine.vBurkPos[19].state.commErr OR machine.vBurkPos[19].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle19_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[19].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert20_Setpoint:=R40066.3;

IF xMBRun_Bukert20_Setpoint THEN
	machine.vBurkPos[20].setPosition();
	xMBRun_Bukert20_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_1111_0111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[20].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[20].param.workPosition:=(wMB_Burkert20Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[20])/10.0;
ELSE
	machine.vBurkPos[20].param.workPosition:= 0;
END_IF

machine.vBurkPos[20](
	PQI_Input:=PQI_burkert_20_19,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[20].param,
	actPosition1:=IwNozzle20Burkert_pos1,
	actPosition2:=IwNozzle20Burkert_pos2,
	statusWord:=IwNozzle20Burkert_status,
	state=>,
	outputPosition1=>QwNozzle20Burkert_SetPos1,
	outputPosition2=>QwNozzle20Burkert_SetPos2);
	
wMB_Burkert20ActPos:=REAL_TO_WORD(machine.vBurkPos[20].state.actPosition*10);

IF machine.vBurkPos[20].state.error OR machine.vBurkPos[20].state.commErr OR machine.vBurkPos[20].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle20_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[20].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert21_Setpoint:=R40066.4;

IF xMBRun_Bukert21_Setpoint THEN
	machine.vBurkPos[21].setPosition();
	xMBRun_Bukert21_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_1110_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[21].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[21].param.workPosition:=(wMB_Burkert21Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[21])/10.0;
ELSE
	machine.vBurkPos[21].param.workPosition:= 0;
END_IF

machine.vBurkPos[21](
	PQI_Input:=PQI_burkert_21_22,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[21].param,
	actPosition1:=IwNozzle21Burkert_pos1,
	actPosition2:=IwNozzle21Burkert_pos2,
	statusWord:=IwNozzle21Burkert_status,
	state=>,
	outputPosition1=>QwNozzle21Burkert_SetPos1,
	outputPosition2=>QwNozzle21Burkert_SetPos2);
	
wMB_Burkert21ActPos:=REAL_TO_WORD(machine.vBurkPos[21].state.actPosition*10);

IF machine.vBurkPos[21].state.error OR machine.vBurkPos[21].state.commErr OR machine.vBurkPos[21].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle21_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[21].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert22_Setpoint:=R40066.5;

IF xMBRun_Bukert22_Setpoint THEN
	machine.vBurkPos[22].setPosition();
	xMBRun_Bukert22_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_1101_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[22].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[22].param.workPosition:=(wMB_Burkert22Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[22])/10.0;
ELSE
	machine.vBurkPos[22].param.workPosition:= 0;
END_IF

machine.vBurkPos[22](
	PQI_Input:=PQI_burkert_21_22,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[22].param,
	actPosition1:=IwNozzle22Burkert_pos1,
	actPosition2:=IwNozzle22Burkert_pos2,
	statusWord:=IwNozzle22Burkert_status,
	state=>,
	outputPosition1=>QwNozzle22Burkert_SetPos1,
	outputPosition2=>QwNozzle22Burkert_SetPos2);
	
wMB_Burkert22ActPos:=REAL_TO_WORD(machine.vBurkPos[22].state.actPosition*10);

IF machine.vBurkPos[22].state.error OR machine.vBurkPos[22].state.commErr OR machine.vBurkPos[22].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle22_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[22].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert23_Setpoint:=R40066.6;

IF xMBRun_Bukert23_Setpoint THEN
	machine.vBurkPos[23].setPosition();
	xMBRun_Bukert23_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_1011_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[23].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[23].param.workPosition:=(wMB_Burkert23Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[23])/10.0;
ELSE
	machine.vBurkPos[23].param.workPosition:= 0;
END_IF

machine.vBurkPos[23](
	PQI_Input:=PQI_burkert_23_24,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[23].param,
	actPosition1:=IwNozzle23Burkert_pos1,
	actPosition2:=IwNozzle23Burkert_pos2,
	statusWord:=IwNozzle23Burkert_status,
	state=>,
	outputPosition1=>QwNozzle23Burkert_SetPos1,
	outputPosition2=>QwNozzle23Burkert_SetPos2);
	
wMB_Burkert23ActPos:=REAL_TO_WORD(machine.vBurkPos[23].state.actPosition*10);

IF machine.vBurkPos[23].state.error OR machine.vBurkPos[23].state.commErr OR machine.vBurkPos[23].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle23_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[23].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert24_Setpoint:=R40066.7;

IF xMBRun_Bukert24_Setpoint THEN
	machine.vBurkPos[24].setPosition();
	xMBRun_Bukert24_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1111_0111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[24].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[24].param.workPosition:=(wMB_Burkert24Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[24])/10.0;
ELSE
	machine.vBurkPos[24].param.workPosition:= 0;
END_IF

machine.vBurkPos[24](
	PQI_Input:=PQI_burkert_23_24,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[24].param,
	actPosition1:=IwNozzle24Burkert_pos1,
	actPosition2:=IwNozzle24Burkert_pos2,
	statusWord:=IwNozzle24Burkert_status,
	state=>,
	outputPosition1=>QwNozzle24Burkert_SetPos1,
	outputPosition2=>QwNozzle24Burkert_SetPos2);
	
wMB_Burkert24ActPos:=REAL_TO_WORD(machine.vBurkPos[24].state.actPosition*10);

IF machine.vBurkPos[24].state.error OR machine.vBurkPos[24].state.commErr OR machine.vBurkPos[24].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle24_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[24].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert25_Setpoint:=R40066.8;

IF xMBRun_Bukert25_Setpoint THEN
	machine.vBurkPos[25].setPosition();
	xMBRun_Bukert25_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1110_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[25].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[25].param.workPosition:=(wMB_Burkert25Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[25])/10.0;
ELSE
	machine.vBurkPos[25].param.workPosition:= 0;
END_IF

machine.vBurkPos[25](
	PQI_Input:=PQI_burkert_26_25,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[25].param,
	actPosition1:=IwNozzle25Burkert_pos1,
	actPosition2:=IwNozzle25Burkert_pos2,
	statusWord:=IwNozzle25Burkert_status,
	state=>,
	outputPosition1=>QwNozzle25Burkert_SetPos1,
	outputPosition2=>QwNozzle25Burkert_SetPos2);
	
wMB_Burkert25ActPos:=REAL_TO_WORD(machine.vBurkPos[25].state.actPosition*10);

IF machine.vBurkPos[25].state.error OR machine.vBurkPos[25].state.commErr OR machine.vBurkPos[25].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle25_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[25].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert26_Setpoint:=R40066.9;

IF xMBRun_Bukert26_Setpoint THEN
	machine.vBurkPos[26].setPosition();
	xMBRun_Bukert26_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1101_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[26].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[26].param.workPosition:=(wMB_Burkert26Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[26])/10.0;
ELSE
	machine.vBurkPos[26].param.workPosition:= 0;
END_IF

machine.vBurkPos[26](
	PQI_Input:=PQI_burkert_26_25,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[26].param,
	actPosition1:=IwNozzle26Burkert_pos1,
	actPosition2:=IwNozzle26Burkert_pos2,
	statusWord:=IwNozzle26Burkert_status,
	state=>,
	outputPosition1=>QwNozzle26Burkert_SetPos1,
	outputPosition2=>QwNozzle26Burkert_SetPos2);
	
wMB_Burkert26ActPos:=REAL_TO_WORD(machine.vBurkPos[26].state.actPosition*10);

IF machine.vBurkPos[26].state.error OR machine.vBurkPos[26].state.commErr OR machine.vBurkPos[26].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle26_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[26].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert27_Setpoint:=R40066.10;

IF xMBRun_Bukert27_Setpoint THEN
	machine.vBurkPos[27].setPosition();
	xMBRun_Bukert27_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_1011_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[27].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[27].param.workPosition:=(wMB_Burkert27Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[27])/10.0;
ELSE
	machine.vBurkPos[27].param.workPosition:= 0;
END_IF

machine.vBurkPos[27](
	PQI_Input:=PQI_burkert_28_27,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[27].param,
	actPosition1:=IwNozzle27Burkert_pos1,
	actPosition2:=IwNozzle27Burkert_pos2,
	statusWord:=IwNozzle27Burkert_status,
	state=>,
	outputPosition1=>QwNozzle27Burkert_SetPos1,
	outputPosition2=>QwNozzle27Burkert_SetPos2);
	
wMB_Burkert27ActPos:=REAL_TO_WORD(machine.vBurkPos[27].state.actPosition*10);

IF machine.vBurkPos[27].state.error OR machine.vBurkPos[27].state.commErr OR machine.vBurkPos[27].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle27_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[27].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert28_Setpoint:=R40066.11;

IF xMBRun_Bukert28_Setpoint THEN
	machine.vBurkPos[28].setPosition();
	xMBRun_Bukert28_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1111_0111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[28].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[28].param.workPosition:=(wMB_Burkert28Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[28])/10.0;
ELSE
	machine.vBurkPos[28].param.workPosition:= 0;
END_IF

machine.vBurkPos[28](
	PQI_Input:=PQI_burkert_28_27,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[28].param,
	actPosition1:=IwNozzle28Burkert_pos1,
	actPosition2:=IwNozzle28Burkert_pos2,
	statusWord:=IwNozzle28Burkert_status,
	state=>,
	outputPosition1=>QwNozzle28Burkert_SetPos1,
	outputPosition2=>QwNozzle28Burkert_SetPos2);
	
wMB_Burkert28ActPos:=REAL_TO_WORD(machine.vBurkPos[28].state.actPosition*10);

IF machine.vBurkPos[28].state.error OR machine.vBurkPos[28].state.commErr OR machine.vBurkPos[28].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle28_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[28].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert29_Setpoint:=R40066.12;

IF xMBRun_Bukert29_Setpoint THEN
	machine.vBurkPos[29].setPosition();
	xMBRun_Bukert29_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1110_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[29].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[29].param.workPosition:=(wMB_Burkert29Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[29])/10.0;
ELSE
	machine.vBurkPos[29].param.workPosition:= 0;
END_IF

machine.vBurkPos[29](
	PQI_Input:=PQI_burkert_29_30,
	port:=1,
	active:=machine.state.active,
	param:=machine.vBurkPos[29].param,
	actPosition1:=IwNozzle29Burkert_pos1,
	actPosition2:=IwNozzle29Burkert_pos2,
	statusWord:=IwNozzle29Burkert_status,
	state=>,
	outputPosition1=>QwNozzle29Burkert_SetPos1,
	outputPosition2=>QwNozzle29Burkert_SetPos2);
	
wMB_Burkert29ActPos:=REAL_TO_WORD(machine.vBurkPos[29].state.actPosition*10);

IF machine.vBurkPos[29].state.error OR machine.vBurkPos[29].state.commErr OR machine.vBurkPos[29].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle29_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[29].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert30_Setpoint:=R40066.13;

IF xMBRun_Bukert30_Setpoint THEN
	machine.vBurkPos[30].setPosition();
	xMBRun_Bukert30_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1101_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[30].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[30].param.workPosition:=(wMB_Burkert30Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[30])/10.0;
ELSE
	machine.vBurkPos[30].param.workPosition:= 0;
END_IF

machine.vBurkPos[30](
	PQI_Input:=PQI_burkert_29_30,
	port:=2,
	active:=machine.state.active,
	param:=machine.vBurkPos[30].param,
	actPosition1:=IwNozzle30Burkert_pos1,
	actPosition2:=IwNozzle30Burkert_pos2,
	statusWord:=IwNozzle30Burkert_status,
	state=>,
	outputPosition1=>QwNozzle30Burkert_SetPos1,
	outputPosition2=>QwNozzle30Burkert_SetPos2);
	
wMB_Burkert30ActPos:=REAL_TO_WORD(machine.vBurkPos[30].state.actPosition*10);

IF machine.vBurkPos[30].state.error OR machine.vBurkPos[30].state.commErr OR machine.vBurkPos[30].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle30_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[30].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert31_Setpoint:=R40066.14;

IF xMBRun_Bukert31_Setpoint THEN
	machine.vBurkPos[31].setPosition();
	xMBRun_Bukert31_Setpoint:=FALSE;
	R40066:=R40066 AND (2#1011_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[31].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[31].param.workPosition:=(wMB_Burkert31Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[31])/10.0;
ELSE
	machine.vBurkPos[31].param.workPosition:= 0;
END_IF

machine.vBurkPos[31](
	PQI_Input:=PQI_burkert_31_32,
	port:=3,
	active:=machine.state.active,
	param:=machine.vBurkPos[31].param,
	actPosition1:=IwNozzle31Burkert_pos1,
	actPosition2:=IwNozzle31Burkert_pos2,
	statusWord:=IwNozzle31Burkert_status,
	state=>,
	outputPosition1=>QwNozzle31Burkert_SetPos1,
	outputPosition2=>QwNozzle31Burkert_SetPos2);
	
wMB_Burkert31ActPos:=REAL_TO_WORD(machine.vBurkPos[31].state.actPosition*10);

IF machine.vBurkPos[31].state.error OR machine.vBurkPos[31].state.commErr OR machine.vBurkPos[31].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle31_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[31].clrErrors();
END_IF

(* ###################################################################################################################### *)
xMBRun_Bukert32_Setpoint:=R40066.15;

IF xMBRun_Bukert32_Setpoint THEN
	machine.vBurkPos[32].setPosition();
	xMBRun_Bukert32_Setpoint:=FALSE;
	R40066:=R40066 AND (2#0111_1111_1111_1111);
END_IF

//machine.vBurkPos1.param.setPosition:=wMB_BurkertSetpoint);
machine.vBurkPos[32].param.maxTime:=10.0;
IF machine.safetyStatus.fillerRDY THEN
	machine.vBurkPos[32].param.workPosition:=(wMB_Burkert32Setpoint+wMB_BurkertAllSetPoint + machine.correctionValves[32])/10.0;
ELSE
	machine.vBurkPos[32].param.workPosition:= 0;
END_IF

machine.vBurkPos[32](
	PQI_Input:=PQI_burkert_31_32,
	port:=4,
	active:=machine.state.active,
	param:=machine.vBurkPos[32].param,
	actPosition1:=IwNozzle32Burkert_pos1,
	actPosition2:=IwNozzle32Burkert_pos2,
	statusWord:=IwNozzle32Burkert_status,
	state=>,
	outputPosition1=>QwNozzle32Burkert_SetPos1,
	outputPosition2=>QwNozzle32Burkert_SetPos2);
	
wMB_Burkert32ActPos:=REAL_TO_WORD(machine.vBurkPos[32].state.actPosition*10);

IF machine.vBurkPos[32].state.error OR machine.vBurkPos[32].state.commErr OR machine.vBurkPos[32].state.posErr THEN
	IF machine.safetyStatus.fillerRDY THEN
	xMBErr_Nozzle32_Burkert:=TRUE;
	END_IF
	machine.vBurkPos[32].clrErrors();
END_IF

(* ###################################################################################################################### *)
xAllBurkertPosOk:= 	machine.vBurkPos[1].state.posOk AND
				machine.vBurkPos[2].state.posOk AND
				machine.vBurkPos[3].state.posOk AND
				machine.vBurkPos[4].state.posOk AND
				machine.vBurkPos[5].state.posOk AND
				machine.vBurkPos[6].state.posOk AND
				machine.vBurkPos[7].state.posOk AND
				machine.vBurkPos[8].state.posOk AND
				machine.vBurkPos[9].state.posOk AND
				machine.vBurkPos[10].state.posOk AND
				machine.vBurkPos[11].state.posOk AND
				machine.vBurkPos[12].state.posOk AND
				machine.vBurkPos[13].state.posOk AND
				machine.vBurkPos[14].state.posOk AND
				machine.vBurkPos[15].state.posOk AND
				machine.vBurkPos[16].state.posOk AND
				machine.vBurkPos[17].state.posOk AND
				machine.vBurkPos[18].state.posOk AND
				machine.vBurkPos[19].state.posOk AND
				machine.vBurkPos[20].state.posOk AND
				machine.vBurkPos[21].state.posOk AND
				machine.vBurkPos[22].state.posOk AND
				machine.vBurkPos[23].state.posOk AND
				machine.vBurkPos[24].state.posOk AND
				machine.vBurkPos[25].state.posOk AND
				machine.vBurkPos[26].state.posOk AND
				machine.vBurkPos[27].state.posOk AND
				machine.vBurkPos[28].state.posOk AND
				machine.vBurkPos[29].state.posOk AND
				machine.vBurkPos[30].state.posOk AND
				machine.vBurkPos[31].state.posOk AND
				machine.vBurkPos[32].state.posOk;
				
(* ###################################################################################################################### *)
FOR idx :=1 TO MAX_NR_NOZZLES DO
	//avgFlow[idx]:=fillerMachine.nozzleDosing[idx].state.rAvgFlowSpeed;
	avgFlow[idx]:=fillerMachine.nozzleDosing[idx].state.dosingStat[1].rCalcDose/(fillerMachine.arrCycleTime[idx]);
END_FOR

xMBPar_BurkertCorrection_Enable:=R40171.5;

IF xMBPar_BurkertCorrection_Enable AND xMBPar_DosingON (*AND NOT xMB_AutoVentingStart*) THEN
	R_TRIG_Dosing(CLK:=fillerMachine.dosingModule.state.done);
	IF R_TRIG_Dosing.Q AND NOT machine.fillerAutoVenting.state.testCyclesRunning THEN
		machine.CorrectPositions.StartCorrection();
	END_IF
	
	DosingCycleTimeErr:=FALSE;
	FOR inx:= 1 TO MAX_NR_NOZZLES DO
		IF fillerMachine.nozzleDosing[inx].state.err_DosingCycle THEN
			DosingCycleTimeErr:=TRUE;
		END_IF	
	END_FOR
	R_TRIG_Error(CLK:=DosingCycleTimeErr);
	IF R_TRIG_Error.Q THEN
		FOR inx:= 1 TO MAX_NR_NOZZLES DO
			IF fillerMachine.nozzleDosing[inx].state.err_DosingCycle THEN
				machine.correctionValves[inx]:=machine.correctionValves[inx]+5;
			END_IF	
		END_FOR
	END_IF
	
	R_TRIG_SetCorr(CLK:= xPositionerValvesSetoPositionAll);
	IF R_TRIG_SetCorr.Q THEN
		FOR inx:= 1 TO MAX_NR_NOZZLES DO
			machine.vBurkPos[inx].setPosition();	
		END_FOR
	END_IF
ELSE
	machine.CorrectPositions.ClearCorrection();
END_IF

rTotalDose := wMB_Plc_TotalDoseL + wMB_Plc_TotalDoseH*16#FFFF;

machine.CorrectPositions.param.deadband:=wMB_PosValveCorrDeadband;//10.0;
//machine.CorrectPositions.param.dose:=(wMB_Plc_TotalDoseL + wMB_Plc_TotalDoseH*16#FFFF)/10;

IF xMB_AutoVentingStart AND machine.fillerAutoVenting.state.firstNozzleTestCycles THEN
	machine.CorrectPositions.param.dosingTime:=1000.0/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;//dosingtime;
	machine.CorrectPositions.param.dose:=100.0;
ELSIF xMB_AutoVentingStart AND NOT machine.fillerAutoVenting.state.firstNozzleTestCycles THEN
	machine.CorrectPositions.param.dosingTime:=1000.0/(rTotalDose)*WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;//dosingtime;
	machine.CorrectPositions.param.dose:=100.0;
ELSE
	machine.CorrectPositions.param.dosingTime:=WORD_TO_REAL(wMB_PosValveCorrDosingTime)/10.0;//dosingtime;
machine.CorrectPositions.param.dose:=(wMB_Plc_TotalDoseL + wMB_Plc_TotalDoseH*16#FFFF)/10;
END_IF

machine.CorrectPositions.param.positionChange:=wMB_PosValveCorrDeltaPos;//0.5;
machine.CorrectPositions.param.positionChangeProduction:=wMB_PosValveDeltaPosProduction;//0.5;
//IF (wMB_BurkertAllSetPoint > 500) THEN
machine.CorrectPositions.param.minCorr:= 130.0-WORD_TO_REAL(wMB_BurkertAllSetPoint);
machine.CorrectPositions.param.maxCorr:= 1000.0-WORD_TO_REAL(wMB_BurkertAllSetPoint);

machine.CorrectPositions(
	AvgFlowSpeed:= avgFlow,
	param:=machine.CorrectPositions.param,
	Correction := machine.correctionValves,
	vBurkPos:= machine.vBurkPos,
	ProductionMode:= fl_production,
	SetPositionAll:=xPositionerValvesSetoPositionAll);
	
(*xMB_ClearPosCorrection := R40053.2;
IF xClrCorDosing(*xMB_ClearPosCorrection*) THEN
	//R40053:= R40053 AND ( 2#1111_1111_1111_1011);
	machine.CorrectPositions.ClearCorrection();
END_IF*)
