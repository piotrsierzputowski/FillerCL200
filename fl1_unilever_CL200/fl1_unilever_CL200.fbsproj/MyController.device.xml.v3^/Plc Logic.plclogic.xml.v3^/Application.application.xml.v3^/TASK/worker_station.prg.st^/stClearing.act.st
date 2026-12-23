__METADATA__
{
  "v3Meta": {
    "objectGuid": "e0054a4b-1e3a-4e8c-a334-81059e65c302",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Rotator camera not in work position -> rotator aborted
IF (NOT rotatorMachine.pseRotatorCamera.state.inWorkPosition) THEN
	rotatorMachine.rotator_packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Abort);
END_IF
