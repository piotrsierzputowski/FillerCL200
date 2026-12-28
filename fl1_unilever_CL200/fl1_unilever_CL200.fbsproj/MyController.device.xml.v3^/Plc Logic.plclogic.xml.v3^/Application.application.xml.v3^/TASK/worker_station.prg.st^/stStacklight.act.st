__METADATA__
{
  "v3Meta": {
    "objectGuid": "905f4dc1-ca09-4ded-a21e-3c8f71872bea",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF machine.param.fl1_production THEN
	nStackState:= machine.packML_u2.state.workState.nState;
ELSE
	nStackState:= ETH_FL2ToFL1_State.workState.nState;
END_IF

machine.stacklight(
	state := nStackState,
	starved := MachinePackTag.Status.EquipmentInterlock.Starved,
	blocked := MachinePackTag.Status.EquipmentInterlock.Blocked,
	lowMaterial := (NOT xStackTankLow) OR xMB_FirstCycle (*Filler1_Command.MaterialInterlock*) );

IF machine.param.fl1_production THEN
	xStackTankLow:= machine.tankVolume.state.tankLowLevel;
ELSE
	xStackTankLow:= ETH_FL2ToFL1_tankLowLevel;
END_IF
