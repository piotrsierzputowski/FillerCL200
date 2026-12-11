__METADATA__
{
  "v3Meta": {
    "objectGuid": "73339fe4-1b8d-4b01-84c1-ec140d597311",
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
PROGRAM MAN_CENTR_POS
VAR
	distep_ManMoveCentr 	: DINT:= 0;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
xMBRun_CENTR_Poz_Ocz				:= R40059.6;
xMBRun_CENTR_Poz_Chw				:= R40059.7;

xMBStop_CENTR_Poz_Ocz			:= R40060.6;
xMBStop_CENTR_Poz_Chw			:= R40060.7;

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
CASE distep_ManMoveCentr OF

(* ################### *)
0:
IF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_CENTR_Poz_Ocz THEN
	CLR_MAN_GO_POS ();
	xMB_CENTR_Poz_Ocz:= TRUE;
	machine.MovePos_C1.param.speed:=  500;
	machine.MovePos_C1.param.target:= WORD_TO_REAL (wMB_CENTR_Poz_Oczekiwania);
	distep_ManMoveCentr:= 10;
ELSIF (NOT machine.state.active) AND machine.state.initializationStatus AND xMBRun_CENTR_Poz_Chw THEN
	CLR_MAN_GO_POS ();	
	xMB_CENTR_Poz_Chw:= TRUE;
	machine.MovePos_C1.param.speed:=  500;
	machine.MovePos_C1.param.target:= WORD_TO_REAL (wMB_CENTR_Poz_Chwytania);
	distep_ManMoveCentr:= 10;
ELSIF machine.state.active OR (NOT machine.state.initializationStatus) THEN
	IF xMBRun_CENTR_Poz_Ocz OR xMBRun_CENTR_Poz_Chw THEN
		distep_ManMoveCentr:= 1000;	
	END_IF
END_IF

(* ################### *)
10:
IF machine.MovePos_C1.state.actPos > machine.MovePos_C1.param.target AND (NOT xIn_TrayInSens)THEN
	xMB_NozzleColision:=TRUE;
	distep_ManMoveCentr:= 1000;
ELSE
	machine.MovePos_C1.drive.init ();
	distep_ManMoveCentr:= 20;
END_IF
(* ################### *)
20:
machine.MovePos_C1.drive.startMove ();
IF machine.MovePos_C1.state.done THEN
	machine.MovePos_C1.drive.init ();
	distep_ManMoveCentr:= 50;
ELSIF machine.MovePos_C1.state.error THEN
	machine.MovePos_C1.drive.init ();
	distep_ManMoveCentr:= 1000;
ELSIF machine.state.globalAlarm THEN
	machine.MovePos_C1.drive.stopMove ();
	machine.MovePos_C1.drive.init ();
	distep_ManMoveCentr:= 1000;
ELSIF xMBStop_CENTR_Poz_Ocz OR xMBStop_CENTR_Poz_Chw THEN
	machine.MovePos_C1.drive.stopMove ();
	machine.MovePos_C1.drive.init ();
	distep_ManMoveCentr:= 1000;
END_IF


(* ################### *)
50:
distep_ManMoveCentr:= 1000;


(* ################### *)
1000:
CLR_MAN_GO_POS ();
distep_ManMoveCentr:= 0;



END_CASE
(* ################################################################################################################################ *)








(* ################################################################################################################################ *)
(* ################################################################################################################################ *)







(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
