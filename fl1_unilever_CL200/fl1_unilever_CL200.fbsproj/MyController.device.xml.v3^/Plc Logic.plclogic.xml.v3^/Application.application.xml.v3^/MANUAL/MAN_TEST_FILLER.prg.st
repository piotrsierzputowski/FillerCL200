__METADATA__
{
  "v3Meta": {
    "objectGuid": "1004e487-5d1a-4ffc-adbd-c4c30b1018e1",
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
PROGRAM MAN_TEST_FILLER
(*
	Purpose     : Runs an HMI-triggered demo/test cycle sequence of timed dummy steps while the filler is inactive.
	Called from : MAN_WORK
*)
VAR
	distep_ManDemoTest		: DINT:= 0;
	xDemoWork				: BOOL;
	TON_NextCycle			: TON;
	TON_WaitNextStep: TON;
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
xMBRun_TestFiller			:= wMBRun_Cleaning.14;
xMBStop_TestFiller			:= wMBStop_Cleaning.14;


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
IF xMBRun_TestFiller THEN
	xMBRun_TestFiller:= FALSE;
	xDemoWork:= TRUE;
	wMBRun_Cleaning.14 := FALSE;	
END_IF

IF xMBStop_TestFiller THEN
	xMBStop_TestFiller:= FALSE;
	xDemoWork:= FALSE;
	wMBStop_Cleaning.14 := FALSE;	
END_IF


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
CASE distep_ManDemoTest OF

(* ################### *)
0:
IF (NOT machine.state.active)  AND xDemoWork THEN
	distep_ManDemoTest:= 10;	
END_IF

(* ################### *)
10:
distep_ManDemoTest:= 40;

(* ################### *)
40:
TON_WaitNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitNextStep.Q) THEN
	distep_ManDemoTest:= 50;	
END_IF

(* ################### *)
50:
TON_WaitNextStep(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_WaitNextStep.Q THEN
	distep_ManDemoTest:= 100;	
END_IF

(* ################### *)
100:
distep_ManDemoTest:= 120;

(* ################### *)
120:
TON_WaitNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitNextStep.Q) THEN
	distep_ManDemoTest:= 130;	
END_IF

(* ################### *)
130:
TON_WaitNextStep(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_WaitNextStep.Q THEN
	distep_ManDemoTest:= 200;	
END_IF


(* ################### *)
200:
distep_ManDemoTest:= 230;

(* ################### *)
230:
machine.state.inputConveyorSlowDown:= FALSE;
machine.state.inputConveyorEndSlowDown:= FALSE;
TON_WaitNextStep(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitNextStep.Q) THEN
	distep_ManDemoTest:= 240;	
END_IF

(* ################### *)
240:
TON_WaitNextStep(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_WaitNextStep.Q THEN
	distep_ManDemoTest:= 100;
ELSIF (NOT 	xDemoWork) THEN
	distep_ManDemoTest:= 1000;
END_IF



(* ################### *)
1000:
xDemoWork:= FALSE;
distep_ManDemoTest:= 0;




END_CASE
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
