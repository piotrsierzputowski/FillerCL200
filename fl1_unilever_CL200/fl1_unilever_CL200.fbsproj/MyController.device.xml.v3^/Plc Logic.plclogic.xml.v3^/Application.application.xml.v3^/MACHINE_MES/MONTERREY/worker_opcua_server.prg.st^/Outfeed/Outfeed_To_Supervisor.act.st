__METADATA__
{
  "v3Meta": {
    "objectGuid": "b1cde4b0-9148-4598-9861-671bacd39b90",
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
Outfeed_To_Supervisor_Dint[0] := Outfeed_Status.UnitMode;
Outfeed_To_Supervisor_Dint[1] := Outfeed_Status.StateCurrent;
Outfeed_To_Supervisor_Dint[2].0 := Outfeed_Status.EquipmentInterlock.Blocked;
Outfeed_To_Supervisor_Dint[2].1 := Outfeed_Status.EquipmentInterlock.Starved;
Outfeed_To_Supervisor_Dint[2].2 := Outfeed_Admin.StopReason.Trigger;
Outfeed_To_Supervisor_Dint[2].3 := Outfeed_Admin.Alarm.Trigger;
Outfeed_To_Supervisor_Dint[2].4 := Outfeed_Admin.Warning.Trigger;
Outfeed_To_Supervisor_Dint[3] := Outfeed_Status.Parameter.ID;
Outfeed_To_Supervisor_Dint[4] := Outfeed_Admin.ProdProcessedCount;
for i:=0 TO 5 DO
	Outfeed_To_Supervisor_Dint[5+i] := Outfeed_Admin.ProdDefectiveCount[i];
end_for;
Outfeed_To_Supervisor_Dint[11] := Outfeed_Admin.StopReason.ID;
Outfeed_To_Supervisor_Dint[12] := Outfeed_Admin.StopReason.Value;
Outfeed_To_Supervisor_Dint[13] := Outfeed_Admin.StopReason.Category;
for i:=0 TO 6 DO
	Outfeed_To_Supervisor_Dint[14+i] := Outfeed_Admin.StopReason.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Outfeed_To_Supervisor_Dint[21+i] := Outfeed_Admin.StopReason.AckDateTime[i];
end_for;
Outfeed_To_Supervisor_Dint[28] := Outfeed_Admin.Alarm.ID;
Outfeed_To_Supervisor_Dint[29] := Outfeed_Admin.Alarm.Value;
Outfeed_To_Supervisor_Dint[30] := Outfeed_Admin.Alarm.Category;
for i:=0 TO 6 DO
	Outfeed_To_Supervisor_Dint[31+i] := Outfeed_Admin.Alarm.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Outfeed_To_Supervisor_Dint[38+i] := Outfeed_Admin.Alarm.AckDateTime[i];
END_FOR;
Outfeed_To_Supervisor_Dint[45] := Outfeed_Admin.Warning.ID;
Outfeed_To_Supervisor_Dint[46] := Outfeed_Admin.Warning.Value;
Outfeed_To_Supervisor_Dint[47] := Outfeed_Admin.Warning.Category;
for i:=0 TO 6 DO
	Outfeed_To_Supervisor_Dint[48+i] := Outfeed_Admin.Warning.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Outfeed_To_Supervisor_Dint[55+i] := Outfeed_Admin.Warning.AckDateTime[i];
END_FOR;
FOR i:=0 TO 6 DO
	Outfeed_To_Supervisor_Dint[62+i] := Outfeed_Admin.PLCDateTime[i];
END_FOR;

(**********************************************************REAL data type****************************************************)
Outfeed_To_Supervisor_Real[0] := Outfeed_Status.MachSpeed;
Outfeed_To_Supervisor_Real[1] := Outfeed_Status.CurMachSpeed;
Outfeed_To_Supervisor_Real[2] := Outfeed_Status.Parameter.Value;
Outfeed_To_Supervisor_Real[3] := Outfeed_Admin.MachDesignSpeed;

(**********************************************************STRING data type****************************************************)
Outfeed_To_Supervisor_String[0] := Outfeed_Status.Parameter.Name;
Outfeed_To_Supervisor_String[1] := Outfeed_Status.Parameter.Unit;
Outfeed_To_Supervisor_String[2] := Outfeed_Admin.StopReason.Message;
Outfeed_To_Supervisor_String[3] := Outfeed_Admin.Alarm.Message;
Outfeed_To_Supervisor_String[4] := Outfeed_Admin.Warning.Message;

