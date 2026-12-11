__METADATA__
{
  "v3Meta": {
    "objectGuid": "cb314440-a89a-47ea-9459-5300e7d50170",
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
METHOD PRIVATE CmdInterpretation
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF config.packMLType = PACKML_SIMPLE THEN
	
	IF packMLStatus.UnitModeCurrent <> 0 THEN
		PackML.FC_CheckCmd2(
			i_diCmd					:= packMLCommand.CntrlCmd,	
			i_diStateCurrent		:= packMLStatus.StateCurrent,			
			i_stUnitModeDefinition	:= astMode[packMLStatus.UnitModeCurrent],		
			q_xCommandAcknowledge	=> xCommandAcknowledge,
			q_diStateRequested		=> diStateRequested
		);
		IF xCommandAcknowledge THEN
			packMLStatus.StateRequested := diStateRequested;
		END_IF
	ELSE
		packMLStatus.StateRequested := 0;
		packMLStatus.StateCurrent := 0;
	END_IF
	packMLCommand.CntrlCmd := 0;
	
ELSIF config.packMLType = PACKML_FULL THEN
	
	IF packMLStatus.UnitModeCurrent > 0 AND packMLStatus.UnitModeCurrent <= numberOfModes THEN
		PackML.FC_CheckCmd2(
			i_diCmd					:= packMLCommand.CntrlCmd,	
			i_diStateCurrent		:= packMLStatus.StateCurrent,			
			i_stUnitModeDefinition	:= astMode[packMLStatus.UnitModeCurrent],		
			q_xCommandAcknowledge	=> packMLCommand.CmdChangeRequest,
			q_diStateRequested		=> diStateRequested);
	END_IF
	
	IF packMLCommand.CmdChangeRequest THEN
		packMLStatus.StateRequested	:= diStateRequested;
	END_IF

END_IF
