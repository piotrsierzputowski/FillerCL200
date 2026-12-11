__METADATA__
{
  "v3Meta": {
    "objectGuid": "6d65eff5-5bee-4dfb-a648-4d7b828cb434",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(**********************************************************DINT data type****************************************************)
CapSorter_To_Supervisor_Dint[0] := CapSorter_Status.UnitMode;
CapSorter_To_Supervisor_Dint[1] := CapSorter_Status.StateCurrent;
CapSorter_To_Supervisor_Dint[2].0 := CapSorter_Status.EquipmentInterlock.Blocked;
CapSorter_To_Supervisor_Dint[2].1 := CapSorter_Status.EquipmentInterlock.Starved;
CapSorter_To_Supervisor_Dint[2].2 := CapSorter_Admin.StopReason.Trigger;
CapSorter_To_Supervisor_Dint[2].3 := CapSorter_Admin.Alarm.Trigger;
CapSorter_To_Supervisor_Dint[2].4 := CapSorter_Admin.Warning.Trigger;
CapSorter_To_Supervisor_Dint[3] := CapSorter_Status.Parameter.ID;
CapSorter_To_Supervisor_Dint[4] := CapSorter_Admin.ProdProcessedCount;
for i:=0 TO 5 DO
	CapSorter_To_Supervisor_Dint[5+i] := CapSorter_Admin.ProdDefectiveCount[i];
end_for;
CapSorter_To_Supervisor_Dint[11] := CapSorter_Admin.StopReason.ID;
CapSorter_To_Supervisor_Dint[12] := CapSorter_Admin.StopReason.Value;
CapSorter_To_Supervisor_Dint[13] := CapSorter_Admin.StopReason.Category;
for i:=0 TO 6 DO
	CapSorter_To_Supervisor_Dint[14+i] := CapSorter_Admin.StopReason.DateTime[i];
end_for;
for i:=0 TO 6 DO
	CapSorter_To_Supervisor_Dint[21+i] := CapSorter_Admin.StopReason.AckDateTime[i];
end_for;
CapSorter_To_Supervisor_Dint[28] := CapSorter_Admin.Alarm.ID;
CapSorter_To_Supervisor_Dint[29] := CapSorter_Admin.Alarm.Value;
CapSorter_To_Supervisor_Dint[30] := CapSorter_Admin.Alarm.Category;
for i:=0 TO 6 DO
	CapSorter_To_Supervisor_Dint[31+i] := CapSorter_Admin.Alarm.DateTime[i];
end_for;
for i:=0 TO 6 DO
	CapSorter_To_Supervisor_Dint[38+i] := CapSorter_Admin.Alarm.AckDateTime[i];
END_FOR;
CapSorter_To_Supervisor_Dint[45] := CapSorter_Admin.Warning.ID;
CapSorter_To_Supervisor_Dint[46] := CapSorter_Admin.Warning.Value;
CapSorter_To_Supervisor_Dint[47] := CapSorter_Admin.Warning.Category;
for i:=0 TO 6 DO
	CapSorter_To_Supervisor_Dint[48+i] := CapSorter_Admin.Warning.DateTime[i];
end_for;
for i:=0 TO 6 DO
	CapSorter_To_Supervisor_Dint[55+i] := CapSorter_Admin.Warning.AckDateTime[i];
END_FOR;
FOR i:=0 TO 6 DO
	CapSorter_To_Supervisor_Dint[62+i] := CapSorter_Admin.PLCDateTime[i];
END_FOR;

(**********************************************************REAL data type****************************************************)
CapSorter_To_Supervisor_Real[0] := CapSorter_Status.MachSpeed;
CapSorter_To_Supervisor_Real[1] := CapSorter_Status.CurMachSpeed;
CapSorter_To_Supervisor_Real[2] := CapSorter_Status.Parameter.Value;
CapSorter_To_Supervisor_Real[3] := CapSorter_Admin.MachDesignSpeed;

(**********************************************************STRING data type****************************************************)
CapSorter_To_Supervisor_String[0] := CapSorter_Status.Parameter.Name;
CapSorter_To_Supervisor_String[1] := CapSorter_Status.Parameter.Unit;
CapSorter_To_Supervisor_String[2] := CapSorter_Admin.StopReason.Message;
CapSorter_To_Supervisor_String[3] := CapSorter_Admin.Alarm.Message;
CapSorter_To_Supervisor_String[4] := CapSorter_Admin.Warning.Message;

