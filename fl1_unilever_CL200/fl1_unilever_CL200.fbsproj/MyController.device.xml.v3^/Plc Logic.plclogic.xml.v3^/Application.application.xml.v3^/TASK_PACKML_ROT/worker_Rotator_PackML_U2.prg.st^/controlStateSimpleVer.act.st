__METADATA__
{
  "v3Meta": {
    "objectGuid": "172ac283-6eed-48e0-8f5f-2c5aee093fb2",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF machine.state.globalAlarm OR (NOT machine.state.emergencyDelayed) THEN
	rotatorMachine.rotator_packML_u2.drive.changeStateSimplePackML(select := PackML.ET_States.Aborted);
	distep_PackMLState:= 0;
END_IF
