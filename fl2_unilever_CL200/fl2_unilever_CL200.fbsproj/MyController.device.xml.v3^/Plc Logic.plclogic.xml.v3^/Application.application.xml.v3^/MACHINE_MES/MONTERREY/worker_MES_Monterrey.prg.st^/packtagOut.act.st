__METADATA__
{
  "v3Meta": {
    "objectGuid": "af322249-ca88-4532-ada4-ceefead6392d",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(*Administration structure*)
Filler1_Admin.ProdProcessedCount := MachinePackTag.Admin.ProdProcessedCount[0].Count;
Filler1_Admin.ProdDefectiveCount[0] := MachinePackTag.Admin.ProdDefectiveCount[0].Count;
Filler1_Admin.ProdDefectiveCount[1] := MachinePackTag.Admin.ProdDefectiveCount[1].Count;
Filler1_Admin.ProdDefectiveCount[2] := MachinePackTag.Admin.ProdDefectiveCount[2].Count;
Filler1_Admin.ProdDefectiveCount[3] := MachinePackTag.Admin.ProdDefectiveCount[3].Count;
Filler1_Admin.ProdDefectiveCount[4] := MachinePackTag.Admin.ProdDefectiveCount[4].Count;
Filler1_Admin.ProdDefectiveCount[5] := MachinePackTag.Admin.ProdDefectiveCount[5].Count;
Filler1_Admin.Alarm.Trigger := MachinePackTag.Admin.StopReason.Trigger;
Filler1_Admin.Alarm.ID := MachinePackTag.Admin.StopReason.ID;
Filler1_Admin.Alarm.Value := 0;
Filler1_Admin.Alarm.Category := MachinePackTag.Admin.StopReason.Category;
Filler1_Admin.Alarm.Message := MachinePackTag.Admin.StopReason.Message;
Filler1_Admin.Alarm.DateTime := MachinePackTag.Admin.StopReason.DateTime;
Filler1_Admin.Alarm.AckDateTime := MachinePackTag.Admin.StopReason.AckDateTime;
Filler1_Admin.MachDesignSpeed := DINT_TO_REAL(machine.packML_u2.config.machDesignSpeed);
Filler1_Admin.PLCDateTime := PackML.FC_GetDateTimeAsArray();

(*Status structure*)
Filler1_Status.UnitMode := MachinePackTag.Status.UnitModeCurrent;
Filler1_Status.StateCurrent.0 := MachinePackTag.Status.StateCurrent=4;
Filler1_Status.StateCurrent.1 := MachinePackTag.Status.StateCurrent=6;
Filler1_Status.StateCurrent.2 := MachinePackTag.Status.StateCurrent=2;
Filler1_Status.StateCurrent.3 := MachinePackTag.Status.StateCurrent=3;
Filler1_Status.StateCurrent.4 := MachinePackTag.Status.StateCurrent=17;
Filler1_Status.StateCurrent.5 := MachinePackTag.Status.StateCurrent=15;
Filler1_Status.StateCurrent.6 := MachinePackTag.Status.StateCurrent=13;
Filler1_Status.StateCurrent.7 := MachinePackTag.Status.StateCurrent=14;
Filler1_Status.StateCurrent.8 := MachinePackTag.Status.StateCurrent=16;
Filler1_Status.StateCurrent.9 := MachinePackTag.Status.StateCurrent=10;
Filler1_Status.StateCurrent.10 := MachinePackTag.Status.StateCurrent=12;
Filler1_Status.StateCurrent.11 := MachinePackTag.Status.StateCurrent=8;
Filler1_Status.StateCurrent.12 := MachinePackTag.Status.StateCurrent=1;
Filler1_Status.StateCurrent.13 := MachinePackTag.Status.StateCurrent=7;
Filler1_Status.StateCurrent.14 := MachinePackTag.Status.StateCurrent=11;
Filler1_Status.StateCurrent.15 := MachinePackTag.Status.StateCurrent=9;
Filler1_Status.StateCurrent.16 := MachinePackTag.Status.StateCurrent=5;
Filler1_Status.MachSpeed := MachinePackTag.Command.MachSpeed;
Filler1_Status.CurMachSpeed := MachinePackTag.Status.CurMachSpeed;
Filler1_Status.EquipmentInterlock.Blocked := MachinePackTag.Status.EquipmentInterlock.Blocked;
Filler1_Status.EquipmentInterlock.Starved := MachinePackTag.Status.EquipmentInterlock.Starved;
Filler1_Status.Parameter.ID;
Filler1_Status.Parameter.Name;
Filler1_Status.Parameter.Unit;
Filler1_Status.Parameter.Value;





