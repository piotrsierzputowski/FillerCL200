__METADATA__
{
  "v3Meta": {
    "objectGuid": "56f1553a-6e25-463b-9b3f-6fe5a9b9a2cf",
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
{attribute 'conditionalshow_all_locals'}
METHOD PROTECTED Clearing
VAR_INPUT
	i_xIsFirstCycle	: BOOL;
	i_ifCommands	: PackML.IF_StateCommands;
	i_ifUnitMode	: PackML.IF_UnitMode;
END_VAR
__IMPLEMENTATION__
TimerActingStateAutoComplete (i_xStartTimer := i_xIsFirstCycle, q_xTimerDone => xTimerDone);
IF xTimerDone THEN
	i_ifCommands.StateComplete ();
END_IF
