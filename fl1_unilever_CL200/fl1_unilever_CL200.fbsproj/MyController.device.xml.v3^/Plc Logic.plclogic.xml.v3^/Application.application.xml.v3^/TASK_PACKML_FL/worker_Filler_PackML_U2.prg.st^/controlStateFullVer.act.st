__METADATA__
{
  "v3Meta": {
    "objectGuid": "67bb7955-124c-4d0a-8136-1a500ae21cd1",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(*External control*)
R_TRIG_CmdChangeRequest(CLK:=MachinePackTag.Command.CmdChangeRequest);
IF R_TRIG_CmdChangeRequest.Q THEN;
	machine.packML_u2.drive.changeStateFullPackML(cmd := MachinePackTag.Command.CntrlCmd);
END_IF

IF machine.state.globalAlarm  THEN
	machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
	iCntAbort4:= iCntAbort4 + 1;
END_IF

IF (NOT machine.state.emergencyDelayed) AND machine.state.active  THEN
	IF (NOT machine.packML_u2.state.workState.stopped) AND (NOT machine.packML_u2.state.workState.aborted) THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);	
		iCntAbort1:= iCntAbort1 + 1;
	END_IF		
END_IF

IF (NOT machine.safetyStatus.estopComplete) THEN
	IF (NOT machine.packML_u2.state.workState.aborted) 	AND (NOT machine.packML_u2.state.workState.aborting) THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);		
		iCntAbort3:= iCntAbort3 + 1;
	END_IF
END_IF

F_TRIG_Init(CLK:= machine.state.initializationStatus, Q=> );
IF F_TRIG_Init.Q  AND (NOT machine.state.initializationRunning) AND (NOT machine.packML_u2.state.workState.resetting) THEN
	IF (NOT machine.packML_u2.state.workState.idle) AND (NOT  machine.packML_u2.state.workState.stopped) AND
		(NOT machine.packML_u2.state.workState.stopping) AND (NOT machine.packML_u2.state.workState.completing) AND
			(NOT machine.packML_u2.state.workState.complete) THEN

		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);	
		iCntAbort2:= iCntAbort2 + 1;
	ELSE
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);
	END_IF

	IF (NOT rotatorMachine.rotator_packML_u2.state.workState.idle) AND (NOT  rotatorMachine.rotator_packML_u2.state.workState.stopped) AND
		(NOT rotatorMachine.rotator_packML_u2.state.workState.stopping) AND (NOT rotatorMachine.rotator_packML_u2.state.workState.completing) AND
			(NOT rotatorMachine.rotator_packML_u2.state.workState.complete) THEN

		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);	
		iCntAbort2:= iCntAbort2 + 1;
	ELSE
		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);
	END_IF
END_IF



IF machine.packML_u2.state.workState.execute AND machine.packML_u2.state.workMode.auto THEN
	IF (NOT fillerMachine.fillerModule.state.readyForFilling) OR xMB_FirstCycle THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Hold);
	END_IF 
END_IF

IF machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.holding OR 
	machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted  THEN
	IF fillerMachine.fillerModule.state.readyForFilling AND (NOT xMB_FirstCycle) THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.UnHold);	
	END_IF
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF machine.packML_u2.state.workState.execute AND machine.packML_u2.state.workMode.auto THEN
	IF machine.state.suspendCondition THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Suspend);
	END_IF 
END_IF

IF machine.packML_u2.state.workState.suspended OR machine.packML_u2.state.workState.suspending OR 
	machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted  THEN
	IF (NOT machine.state.suspendCondition) THEN
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.UnSuspend);	
	END_IF
END_IF

(* ############################################################################################################## *)
(* ############################################################################################################## *)
IF machine.packML_u2.state.workMode.cleaning OR machine.packML_u2.state.workMode.venting THEN
	IF machine.packML_u2.state.workState.execute THEN
		IF (NOT xMB_AutoCleaning) AND (NOT xMB_AutoVentingStart) THEN
			machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);	
		END_IF
	END_IF	
END_IF

IF xMB_AutoCleaning OR xMB_AutoVentingStart THEN
	IF machine.packML_u2.state.workState.aborted THEN
		xMB_AutoCleaning:= FALSE;	
		xMB_AutoVentingStart:= FALSE;
	END_IF
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
actFillerMode:= machine.param.fl1_workMode;

(* ############################################################################################################## *)
CASE distep_CheckFillerMode OF
	
0:
IF (oldFillerMode <> actFillerMode) THEN
	distep_CheckFillerMode:= 10;	
END_IF

10:
machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
distep_CheckFillerMode:= 20;

20:
oldFillerMode:= actFillerMode;
distep_CheckFillerMode:= 30;

30:
IF (actFillerMode = 0) THEN
	xMB_AutoVentingStart:= FALSE;
	xMB_AutoCleaning:= FALSE;
	machine.packML_u2.drive.changeWorkMode(select := ET_UnitModes.Production);
ELSIF (actFillerMode = 1) THEN
	xMB_AutoVentingStart:= FALSE;
	machine.packML_u2.drive.changeWorkMode(select := ET_UnitModes.Cleaning);
ELSIF (actFillerMode = 2) THEN
	xMB_AutoCleaning:= FALSE;
	machine.packML_u2.drive.changeWorkMode(select := ET_UnitModes.Venting);
ELSIF (actFillerMode = 3) THEN
	xMB_AutoVentingStart:= FALSE;
	xMB_AutoCleaning:= FALSE;
	machine.packML_u2.drive.changeWorkMode(select := ET_UnitModes.Manual);
ELSE
	xMB_AutoVentingStart:= FALSE;
	xMB_AutoCleaning:= FALSE;
	machine.packML_u2.drive.changeWorkMode(select := ET_UnitModes.Production);
END_IF
distep_CheckFillerMode:= 0;


END_CASE
