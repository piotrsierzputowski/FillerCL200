__METADATA__
{
  "v3Meta": {
    "objectGuid": "610f4a0c-009e-4c23-83fb-d9b7415ffb08",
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
BottleSorter_To_Supervisor_Dint[0] := BottleSorter_Status.UnitMode;
BottleSorter_To_Supervisor_Dint[1] := BottleSorter_Status.StateCurrent;
BottleSorter_To_Supervisor_Dint[2].0 := BottleSorter_Status.EquipmentInterlock.Blocked;
BottleSorter_To_Supervisor_Dint[2].1 := BottleSorter_Status.EquipmentInterlock.Starved;
BottleSorter_To_Supervisor_Dint[2].2 := BottleSorter_Admin.StopReason.Trigger;
BottleSorter_To_Supervisor_Dint[2].3 := BottleSorter_Admin.Alarm.Trigger;
BottleSorter_To_Supervisor_Dint[2].4 := BottleSorter_Admin.Warning.Trigger;
BottleSorter_To_Supervisor_Dint[3] := BottleSorter_Status.Parameter.ID;
BottleSorter_To_Supervisor_Dint[4] := BottleSorter_Admin.ProdProcessedCount;
for i:=0 TO 5 DO
	BottleSorter_To_Supervisor_Dint[5+i] := BottleSorter_Admin.ProdDefectiveCount[i];
end_for;
BottleSorter_To_Supervisor_Dint[11] := BottleSorter_Admin.StopReason.ID;
BottleSorter_To_Supervisor_Dint[12] := BottleSorter_Admin.StopReason.Value;
BottleSorter_To_Supervisor_Dint[13] := BottleSorter_Admin.StopReason.Category;
for i:=0 TO 6 DO
	BottleSorter_To_Supervisor_Dint[14+i] := BottleSorter_Admin.StopReason.DateTime[i];
end_for;
for i:=0 TO 6 DO
	BottleSorter_To_Supervisor_Dint[21+i] := BottleSorter_Admin.StopReason.AckDateTime[i];
end_for;
BottleSorter_To_Supervisor_Dint[28] := BottleSorter_Admin.Alarm.ID;
BottleSorter_To_Supervisor_Dint[29] := BottleSorter_Admin.Alarm.Value;
BottleSorter_To_Supervisor_Dint[30] := BottleSorter_Admin.Alarm.Category;
for i:=0 TO 6 DO
	BottleSorter_To_Supervisor_Dint[31+i] := BottleSorter_Admin.Alarm.DateTime[i];
end_for;
for i:=0 TO 6 DO
	BottleSorter_To_Supervisor_Dint[38+i] := BottleSorter_Admin.Alarm.AckDateTime[i];
END_FOR;
BottleSorter_To_Supervisor_Dint[45] := BottleSorter_Admin.Warning.ID;
BottleSorter_To_Supervisor_Dint[46] := BottleSorter_Admin.Warning.Value;
BottleSorter_To_Supervisor_Dint[47] := BottleSorter_Admin.Warning.Category;
for i:=0 TO 6 DO
	BottleSorter_To_Supervisor_Dint[48+i] := BottleSorter_Admin.Warning.DateTime[i];
end_for;
for i:=0 TO 6 DO
	BottleSorter_To_Supervisor_Dint[55+i] := BottleSorter_Admin.Warning.AckDateTime[i];
END_FOR;
FOR i:=0 TO 6 DO
	BottleSorter_To_Supervisor_Dint[62+i] := BottleSorter_Admin.PLCDateTime[i];
END_FOR;
BottleSorter_To_Supervisor_Dint[69] := Machine_Safety_EStop;
BottleSorter_To_Supervisor_Dint[70] := Machine_Safety_Door;
BottleSorter_To_Supervisor_Dint[71] := Machine_Safety_TrapLock;

(**********************************************************REAL data type****************************************************)
BottleSorter_To_Supervisor_Real[0] := BottleSorter_Status.MachSpeed;
BottleSorter_To_Supervisor_Real[1] := BottleSorter_Status.CurMachSpeed;
BottleSorter_To_Supervisor_Real[2] := BottleSorter_Status.Parameter.Value;
BottleSorter_To_Supervisor_Real[3] := BottleSorter_Admin.MachDesignSpeed;

(**********************************************************STRING data type****************************************************)
BottleSorter_To_Supervisor_String[0] := BottleSorter_Status.Parameter.Name;
BottleSorter_To_Supervisor_String[1] := BottleSorter_Status.Parameter.Unit;
BottleSorter_To_Supervisor_String[2] := BottleSorter_Admin.StopReason.Message;
BottleSorter_To_Supervisor_String[3] := BottleSorter_Admin.Alarm.Message;
BottleSorter_To_Supervisor_String[4] := BottleSorter_Admin.Warning.Message;

