__METADATA__
{
  "v3Meta": {
    "objectGuid": "39a769b0-3109-4fdc-b1f9-01dfb888ca47",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
CASE diStep_MCComplete OF
	
0:
	IF machine.packML_u2.state.workState.execute OR machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.suspended THEN
		IF ETH_PackMLToFl_MCpackMLState.complete THEN
			machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Complete);
			diStep_MCComplete := 20;
		END_IF
	END_IF
	IF xTestComplete THEN
		xTestComplete := FALSE;
		machine.packML_u2.drive.changeStateFullPackML(cmd := PackML.ET_Cmd.Complete);
	END_IF
	
20:
	IF NOT ETH_PackMLToFl_MCpackMLState.complete THEN
		diStep_MCComplete := 0;
	END_IF

END_CASE
