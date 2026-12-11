__METADATA__
{
  "v3Meta": {
    "objectGuid": "79cfebb3-bc58-433a-8e79-0257dff5e949",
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
METHOD worker_stacklight
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF machine.param.fl1_production THEN
	fl_nState:= machine.packML_u2.state.workState.nState;
ELSE
	fl_nState:= ETH_FL2ToFL1_State.workState.nState;
END_IF

machine.stacklight(
	state := fl_nState,
	starved := MachinePackTag.Status.EquipmentInterlock.Starved,
	blocked := MachinePackTag.Status.EquipmentInterlock.Blocked,
	lowMaterial := (NOT tankLowLevel) OR xMB_FirstCycle (*Filler1_Command.MaterialInterlock*) (*AND bunkerSensor*));
	
IF machine.param.fl1_production THEN
	tankLowLevel:= machine.tankVolume.state.tankLowLevel;
ELSE
	tankLowLevel:= ETH_FL2ToFL1_tankLowLevel;
END_IF
	
	
	
