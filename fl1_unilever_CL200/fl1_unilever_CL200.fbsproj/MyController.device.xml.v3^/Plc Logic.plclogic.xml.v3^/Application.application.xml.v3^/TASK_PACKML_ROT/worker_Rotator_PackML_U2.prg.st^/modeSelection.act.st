__METADATA__
{
  "v3Meta": {
    "objectGuid": "15e7f3de-ed7b-476a-82dd-e4894aff8fb8",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF rotatorMachine.rotator_packML_u2.state.workState.stopped OR rotatorMachine.rotator_packML_u2.state.workState.aborted OR 
	rotatorMachine.rotator_packML_u2.state.workState.undefined OR rotatorMachine.rotator_packML_u2.state.workState.idle THEN
	(*IF machine.state.manualMode THEN 
		IF machine.rotator_packML_u2.state.workMode.auto 
		OR machine.rotator_packML_u2.state.workMode.undefined THEN 
		machine.rotator_packML_u2.drive.changeWorkMode(select := PackML.ET_Modes.Manual); END_IF
	ELSE
		IF machine.rotator_packML_u2.state.workMode.manual 
		OR machine.rotator_packML_u2.state.workMode.undefined THEN 
		machine.rotator_packML_u2.drive.changeWorkMode(select := PackML.ET_Modes.Producing); END_IF
	END_IF*)
	IF (NOT rotatorMachine.rotator_packML_u2.state.workMode.auto ) THEN
		rotatorMachine.rotator_packML_u2.drive.changeWorkMode(select := PackML.ET_Modes.Producing); 	
	END_IF
END_IF
