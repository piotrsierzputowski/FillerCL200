__METADATA__
{
  "v3Meta": {
    "objectGuid": "65c71042-92a7-49c6-8fcc-cd1394b0e825",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD PRIVATE Changeover
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF diEnterMode = ET_UnitModes.Changeover THEN
	IF config.packMLType = PACKML_SIMPLE THEN
		SetCurrentStateSimplePackML();
	ELSIF config.packMLType = PACKML_FULL THEN
		SetCurrentStateFullPackML();
	END_IF
	IF packMLCommand.UnitModeChangeRequest THEN xModeChangeDone := TRUE; ELSE xModeChangeDone := FALSE; END_IF
END_IF

