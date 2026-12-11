__METADATA__
{
  "v3Meta": {
    "objectGuid": "ddb2dff5-f2ea-49db-8f8d-7b29ffd8b745",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (machine.packML_u2.state.workMode.undefined OR machine.packML_u2.state.workState.undefined) THEN
	MachineMES.Status.CurrentEquipmentState := 1;
ELSIF (machine.packML_u2.state.workState.stopped) THEN
	MachineMES.Status.CurrentEquipmentState := 2;
ELSIF (machine.packML_u2.state.workState.idle) THEN
	MachineMES.Status.CurrentEquipmentState := 4;
ELSIF (machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.suspended) THEN
	MachineMES.Status.CurrentEquipmentState := 5;
ELSIF (machine.packML_u2.state.workState.execute) THEN
	MachineMES.Status.CurrentEquipmentState := 6;
ELSIF (machine.packML_u2.state.workState.aborted) THEN
	MachineMES.Status.CurrentEquipmentState := 12;
ELSIF (machine.packML_u2.state.workState.execute AND MachinePackTag.Status.EquipmentInterlock.Starved) THEN
	MachineMES.Status.CurrentEquipmentState := 13;
END_IF
