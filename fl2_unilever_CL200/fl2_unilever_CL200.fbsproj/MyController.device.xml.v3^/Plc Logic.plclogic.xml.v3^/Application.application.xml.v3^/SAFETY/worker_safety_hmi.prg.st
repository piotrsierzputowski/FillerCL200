__METADATA__
{
  "v3Meta": {
    "objectGuid": "1c9b7043-4284-4f2d-801d-a0fc5a131570",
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
PROGRAM worker_safety_hmi
(*
	Purpose     : Builds e-stop, door and traplock status words and popup sequence for the HMI after safety events.
	Called from : worker_machine
*)
VAR
	distep_hmiSafetyStat: DINT := 0;
	TON_WaitForSafety: TON;
	TON_estopPopup: TON;
	TON_doorsPopup: TON;
	xTrapLockComplete : BOOL;
	wEstopStatus : DWORD;
	
END_VAR
__IMPLEMENTATION__
(* ######################################################################################################################### *)
IF (NOT machine.config.safetySim) THEN
	wMB_HmiEstopStatus1:= DWORD_TO_WORD (machine.state.hmiSafetyStatus.estopStatus);
	wMB_HmiEstopStatus2:= DWORD_TO_WORD (SHR(machine.state.hmiSafetyStatus.estopStatus,16));
	wMB_HmiDoors1Status:= DWORD_TO_WORD (machine.state.hmiSafetyStatus.doorsStatus);
	wMB_HmiDoors2Status:= DWORD_TO_WORD  (SHR(machine.state.hmiSafetyStatus.doorsStatus,16));
	wMB_HmiTraplockStatus:= machine.state.hmiSafetyStatus.traplockStatus;
ELSE
	wMB_HmiEstopStatus1:= 0;
	wMB_HmiEstopStatus2:= 0;
	wMB_HmiDoors1Status:= 0;
	wMB_HmiDoors2Status:= 0;
	wMB_HmiTraplockStatus:= 0;
END_IF

xTrapLockComplete:= machine.safetyStatus.traplockStatus.0 AND machine.safetyStatus.traplockStatus.1 
					AND	machine.safetyStatus.traplockStatus.2 AND machine.safetyStatus.traplockStatus.3 
					AND	machine.safetyStatus.traplockStatus.4 AND machine.safetyStatus.traplockStatus.5;

(* ######################################################################################################################### *)

(* ######################################################################################################################### *)
xMBStr_ConfirmEstopDoorsPopup		:= wMBStr_Misc.3;

IF xMBStr_ConfirmEstopDoorsPopup  THEN
	xMBStr_ConfirmEstopDoorsPopup:= FALSE;
	machine.state.hmiSafetyStatus.estopStatus:= 0;
	machine.state.hmiSafetyStatus.doorsStatus:= 0;
	wMBStr_Misc.3 := FALSE;
END_IF;

(* ######################################################################################################################### *)
(* ######################################################################################################################### *)
CASE distep_hmiSafetyStat OF
	
(* ##################################################### *)
0: // clear HMI safety status words, wait for global/HMI reset, go 10
machine.state.hmiSafetyStatus.estopStatus:= 0;
machine.state.hmiSafetyStatus.doorsStatus:= 0;
machine.state.hmiSafetyStatus.traplockStatus:= 0;
IF machine.safetyStatus.globalReset OR machine.state.hmiReset THEN
	machine.state.hmiReset:= FALSE;
	distep_hmiSafetyStat:= 10;	
END_IF

(* ##################################################### *)
10: // reset safety wait timer, go 20
TON_WaitForSafety(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForSafety.Q) THEN
	distep_hmiSafetyStat:= 20;	
END_IF

(* ##################################################### *)
20: // wait 500 ms: all safety OK go 500, else go 30 to evaluate
TON_WaitForSafety(IN:= TRUE, PT:= T#500MS, Q=> , ET=> );
IF machine.safetyStatus.estopComplete AND machine.safetyStatus.doorsComplete AND xTrapLockComplete THEN
	distep_hmiSafetyStat:= 500;	
ELSIF TON_WaitForSafety.Q THEN
	distep_hmiSafetyStat:= 30;
END_IF

(* ##################################################### *)
30: // e-stop circuit OK go 200 (doors/traplock), else go 100
IF machine.safetyStatus.estopComplete THEN
	distep_hmiSafetyStat:= 200;	
ELSE
	distep_hmiSafetyStat:= 100;
END_IF

(* ##################################################### *)
100: // latch inverted e-stop, door and traplock status for HMI popup
// Estop pressed
wEstopStatus:= machine.safetyStatus.estopStatus OR 2#1111_1111_1100_0000_0000_0000_0000_0000;
machine.state.hmiSafetyStatus.estopStatus:= (NOT wEstopStatus);

machine.state.hmiSafetyStatus.doorsStatus:= (NOT machine.safetyStatus.doorsStatus);
machine.state.hmiSafetyStatus.traplockStatus:= (NOT machine.safetyStatus.traplockStatus);
distep_hmiSafetyStat:= 110;

(* ##################################################### *)
110: // reset e-stop popup timer, go 120
TON_estopPopup(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_estopPopup.Q) THEN
	distep_hmiSafetyStat:= 120;	
END_IF

(* ##################################################### *)
120: // show e-stop popup up to 10 s or until e-stop/status cleared, go 500
TON_estopPopup(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF machine.safetyStatus.estopComplete  THEN
	distep_hmiSafetyStat:= 500;	
ELSIF (machine.state.hmiSafetyStatus.estopStatus = 0) AND (machine.state.hmiSafetyStatus.doorsStatus = 0) AND
	machine.state.hmiSafetyStatus.traplockStatus.0 AND machine.state.hmiSafetyStatus.traplockStatus.1 AND
		machine.state.hmiSafetyStatus.traplockStatus.2 AND machine.state.hmiSafetyStatus.traplockStatus.3 AND
			machine.state.hmiSafetyStatus.traplockStatus.4  THEN
	distep_hmiSafetyStat:= 500;
ELSIF TON_estopPopup.Q THEN
	distep_hmiSafetyStat:= 500;
END_IF


(* ############################################################################# *)
(* ##################################################### *)
200: // traplocks complete go 400 (doors check), else go 210
IF xTrapLockComplete THEN
	distep_hmiSafetyStat:= 400;		
ELSE
	distep_hmiSafetyStat:= 210;	
END_IF

(* ##################################################### *)
210: // doors and traplocks complete go 500, else go 220
IF machine.safetyStatus.doorsComplete AND xTrapLockComplete THEN
	distep_hmiSafetyStat:= 500;	
ELSE
	distep_hmiSafetyStat:= 220;
END_IF

(* ##################################################### *)
220: // latch inverted traplock status for HMI popup, go 230
// traplock open
machine.state.hmiSafetyStatus.traplockStatus:= (NOT machine.safetyStatus.traplockStatus);
distep_hmiSafetyStat:= 230;

(* ##################################################### *)
230: // reset doors popup timer, go 240
TON_doorsPopup(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_doorsPopup.Q) THEN
	distep_hmiSafetyStat:= 240;	
END_IF

(* ##################################################### *)
240: // show traplock popup up to 10 s or until safety/status OK, go 500
TON_doorsPopup(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF machine.safetyStatus.estopComplete AND machine.safetyStatus.doorsComplete AND xTrapLockComplete THEN
	distep_hmiSafetyStat:= 500;	
ELSIF (machine.state.hmiSafetyStatus.estopStatus = 0) AND (machine.state.hmiSafetyStatus.doorsStatus = 0)  AND
	(machine.state.hmiSafetyStatus.traplockStatus = 0) THEN
	distep_hmiSafetyStat:= 500;
ELSIF TON_doorsPopup.Q THEN
	distep_hmiSafetyStat:= 500;
END_IF


(* ############################################################################# *)
(* ##################################################### *)
400: // doors complete go 500, else go 410
IF machine.safetyStatus.doorsComplete THEN
	distep_hmiSafetyStat:= 500;	
ELSE
	distep_hmiSafetyStat:= 410;
END_IF


(* ##################################################### *)
410: // reset doors popup timer, go 420
TON_doorsPopup(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_doorsPopup.Q) THEN
	distep_hmiSafetyStat:= 420;	
END_IF

(* ##################################################### *)
420: // wait 2 s: then 430; e-stop lost go 500; doors closed go 0
TON_doorsPopup(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF TON_doorsPopup.Q THEN
	distep_hmiSafetyStat:= 430;	
ELSIF (NOT machine.safetyStatus.estopComplete) THEN
	distep_hmiSafetyStat:= 500;
ELSIF machine.safetyStatus.doorsComplete THEN
	distep_hmiSafetyStat:= 0;	
END_IF

(* ##################################################### *)
430: // latch inverted door status for HMI popup, go 440
// doors open
machine.state.hmiSafetyStatus.doorsStatus:= (NOT machine.safetyStatus.doorsStatus);
distep_hmiSafetyStat:= 440;

(* ##################################################### *)
440: // reset doors popup timer, go 450
TON_doorsPopup(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_doorsPopup.Q) THEN
	distep_hmiSafetyStat:= 450;	
END_IF

(* ##################################################### *)
450: // show doors popup up to 10 s or until safety/status OK, go 500
TON_doorsPopup(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
IF machine.safetyStatus.estopComplete AND machine.safetyStatus.doorsComplete AND xTrapLockComplete THEN
	distep_hmiSafetyStat:= 500;	
ELSIF (machine.state.hmiSafetyStatus.estopStatus = 0) AND (machine.state.hmiSafetyStatus.doorsStatus = 0)  AND
	machine.state.hmiSafetyStatus.traplockStatus.0  THEN
	distep_hmiSafetyStat:= 500;
ELSIF TON_doorsPopup.Q THEN
	distep_hmiSafetyStat:= 500;
END_IF



(* ##################################################### *)
500: // wait for global safety reset signal to drop, go 510
IF (NOT machine.safetyStatus.globalReset) THEN
	distep_hmiSafetyStat:= 510;	
END_IF

(* ##################################################### *)
510: // clear e-stop/door HMI status and HMI reset flag, return to 0
machine.state.hmiSafetyStatus.estopStatus:= 0;
machine.state.hmiSafetyStatus.doorsStatus:= 0;
machine.state.hmiReset:= FALSE;
distep_hmiSafetyStat:= 0;




END_CASE



(* ######################################################################################################################### *)
(* ######################################################################################################################### *)

