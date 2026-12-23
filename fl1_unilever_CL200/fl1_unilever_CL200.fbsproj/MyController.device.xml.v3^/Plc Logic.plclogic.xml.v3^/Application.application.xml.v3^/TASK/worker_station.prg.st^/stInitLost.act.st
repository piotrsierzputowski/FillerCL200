__METADATA__
{
  "v3Meta": {
    "objectGuid": "455178d1-ba53-4a9f-9cea-f6aa05ccde85",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Filler initialisation lost -> rotator stopped or aborted
IF (NOT rotatorMachine.rotator_packML_u2.state.workState.idle) AND (NOT rotatorMachine.rotator_packML_u2.state.workState.stopped) AND
	(NOT rotatorMachine.rotator_packML_u2.state.workState.stopping) AND (NOT rotatorMachine.rotator_packML_u2.state.workState.completing) AND
		(NOT rotatorMachine.rotator_packML_u2.state.workState.complete) THEN
	rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
ELSE
	rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Stop);
END_IF
