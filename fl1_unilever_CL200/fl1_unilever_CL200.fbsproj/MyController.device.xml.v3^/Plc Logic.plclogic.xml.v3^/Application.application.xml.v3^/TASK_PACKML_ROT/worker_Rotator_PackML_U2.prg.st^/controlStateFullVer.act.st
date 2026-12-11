__METADATA__
{
  "v3Meta": {
    "objectGuid": "50733cf1-3f62-4eab-aefa-48c1e1df1dd7",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__


IF rotatorMachine.state.globalAlarm THEN
	IF (NOT rotatorMachine.rotator_packML_u2.state.workState.aborted) AND (NOT rotatorMachine.rotator_packML_u2.state.workState.aborting) AND
		(NOT rotatorMachine.rotator_packML_u2.state.workState.clearing) THEN
		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);	
		wPackML_RotAbort:= 10;
		iCnrAbortR1:= iCnrAbortR1 + 1;
	END_IF
END_IF



IF (NOT rotatorMachine.rotator_packML_u2.state.workState.stopped) THEN
	IF (NOT machine.safetyStatus.multicarrierRDY) THEN
		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);	
		wPackML_RotAbort:= 20;
		iCnrAbortR2:= iCnrAbortR2 +1;
	END_IF	
END_IF

IF (NOT machine.safetyStatus.estopComplete) THEN
	IF (NOT rotatorMachine.rotator_packML_u2.state.workState.aborted) AND (NOT rotatorMachine.rotator_packML_u2.state.workState.aborting) THEN
		rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);	
		wPackML_RotAbort:= 30;
	END_IF
END_IF

