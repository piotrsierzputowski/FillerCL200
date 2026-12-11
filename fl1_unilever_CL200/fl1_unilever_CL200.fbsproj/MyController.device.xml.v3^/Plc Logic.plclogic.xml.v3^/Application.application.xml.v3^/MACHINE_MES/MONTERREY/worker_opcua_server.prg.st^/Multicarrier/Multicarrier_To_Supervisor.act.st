__METADATA__
{
  "v3Meta": {
    "objectGuid": "0322070e-056f-4c16-bc5f-ea40052624a2",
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
Multicarrier_To_Supervisor_Dint[0] := Multicarrier_Status.UnitMode;
Multicarrier_To_Supervisor_Dint[1] := Multicarrier_Status.StateCurrent;
Multicarrier_To_Supervisor_Dint[2].0 := Multicarrier_Status.EquipmentInterlock.Blocked;
Multicarrier_To_Supervisor_Dint[2].1 := Multicarrier_Status.EquipmentInterlock.Starved;
Multicarrier_To_Supervisor_Dint[2].2 := Multicarrier_Admin.StopReason.Trigger;
Multicarrier_To_Supervisor_Dint[2].3 := Multicarrier_Admin.Alarm.Trigger;
Multicarrier_To_Supervisor_Dint[2].4 := Multicarrier_Admin.Warning.Trigger;
Multicarrier_To_Supervisor_Dint[3] := Multicarrier_Status.Parameter.ID;
Multicarrier_To_Supervisor_Dint[4] := Multicarrier_Admin.ProdProcessedCount;
for i:=0 TO 5 DO
	Multicarrier_To_Supervisor_Dint[5+i] := Multicarrier_Admin.ProdDefectiveCount[i];
end_for;
Multicarrier_To_Supervisor_Dint[11] := Multicarrier_Admin.StopReason.ID;
Multicarrier_To_Supervisor_Dint[12] := Multicarrier_Admin.StopReason.Value;
Multicarrier_To_Supervisor_Dint[13] := Multicarrier_Admin.StopReason.Category;
for i:=0 TO 6 DO
	Multicarrier_To_Supervisor_Dint[14+i] := Multicarrier_Admin.StopReason.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Multicarrier_To_Supervisor_Dint[21+i] := Multicarrier_Admin.StopReason.AckDateTime[i];
end_for;
Multicarrier_To_Supervisor_Dint[28] := Multicarrier_Admin.Alarm.ID;
Multicarrier_To_Supervisor_Dint[29] := Multicarrier_Admin.Alarm.Value;
Multicarrier_To_Supervisor_Dint[30] := Multicarrier_Admin.Alarm.Category;
for i:=0 TO 6 DO
	Multicarrier_To_Supervisor_Dint[31+i] := Multicarrier_Admin.Alarm.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Multicarrier_To_Supervisor_Dint[38+i] := Multicarrier_Admin.Alarm.AckDateTime[i];
END_FOR;
Multicarrier_To_Supervisor_Dint[45] := Multicarrier_Admin.Warning.ID;
Multicarrier_To_Supervisor_Dint[46] := Multicarrier_Admin.Warning.Value;
Multicarrier_To_Supervisor_Dint[47] := Multicarrier_Admin.Warning.Category;
for i:=0 TO 6 DO
	Multicarrier_To_Supervisor_Dint[48+i] := Multicarrier_Admin.Warning.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Multicarrier_To_Supervisor_Dint[55+i] := Multicarrier_Admin.Warning.AckDateTime[i];
END_FOR;
FOR i:=0 TO 6 DO
	Multicarrier_To_Supervisor_Dint[62+i] := Multicarrier_Admin.PLCDateTime[i];
END_FOR;

(**********************************************************REAL data type****************************************************)
Multicarrier_To_Supervisor_Real[0] := Multicarrier_Status.MachSpeed;
Multicarrier_To_Supervisor_Real[1] := Multicarrier_Status.CurMachSpeed;
Multicarrier_To_Supervisor_Real[2] := Multicarrier_Status.Parameter.Value;
Multicarrier_To_Supervisor_Real[3] := Multicarrier_Admin.MachDesignSpeed;

(**********************************************************STRING data type****************************************************)
Multicarrier_To_Supervisor_String[0] := Multicarrier_Status.Parameter.Name;
Multicarrier_To_Supervisor_String[1] := Multicarrier_Status.Parameter.Unit;
Multicarrier_To_Supervisor_String[2] := Multicarrier_Admin.StopReason.Message;
Multicarrier_To_Supervisor_String[3] := Multicarrier_Admin.Alarm.Message;
Multicarrier_To_Supervisor_String[4] := Multicarrier_Admin.Warning.Message;

