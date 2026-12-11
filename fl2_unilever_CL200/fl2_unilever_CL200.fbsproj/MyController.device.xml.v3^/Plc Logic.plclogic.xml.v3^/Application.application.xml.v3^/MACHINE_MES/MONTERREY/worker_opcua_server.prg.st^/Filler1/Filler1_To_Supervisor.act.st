__METADATA__
{
  "v3Meta": {
    "objectGuid": "5f72bf2f-63e5-4c27-bac3-feb9d0f19fe9",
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
Filler1_To_Supervisor_Dint[0] := Filler1_Status.UnitMode;
Filler1_To_Supervisor_Dint[1] := Filler1_Status.StateCurrent;
Filler1_To_Supervisor_Dint[2].0 := Filler1_Status.EquipmentInterlock.Blocked;
Filler1_To_Supervisor_Dint[2].1 := Filler1_Status.EquipmentInterlock.Starved;
Filler1_To_Supervisor_Dint[2].2 := Filler1_Admin.StopReason.Trigger;
Filler1_To_Supervisor_Dint[2].3 := Filler1_Admin.Alarm.Trigger;
Filler1_To_Supervisor_Dint[2].4 := Filler1_Admin.Warning.Trigger;
Filler1_To_Supervisor_Dint[3] := Filler1_Status.Parameter.ID;
Filler1_To_Supervisor_Dint[4] := Filler1_Admin.ProdProcessedCount;
for i:=0 TO 5 DO
	Filler1_To_Supervisor_Dint[5+i] := Filler1_Admin.ProdDefectiveCount[i];
end_for;
Filler1_To_Supervisor_Dint[11] := Filler1_Admin.StopReason.ID;
Filler1_To_Supervisor_Dint[12] := Filler1_Admin.StopReason.Value;
Filler1_To_Supervisor_Dint[13] := Filler1_Admin.StopReason.Category;
for i:=0 TO 6 DO
	Filler1_To_Supervisor_Dint[14+i] := Filler1_Admin.StopReason.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Filler1_To_Supervisor_Dint[21+i] := Filler1_Admin.StopReason.AckDateTime[i];
end_for;
Filler1_To_Supervisor_Dint[28] := Filler1_Admin.Alarm.ID;
Filler1_To_Supervisor_Dint[29] := Filler1_Admin.Alarm.Value;
Filler1_To_Supervisor_Dint[30] := Filler1_Admin.Alarm.Category;
for i:=0 TO 6 DO
	Filler1_To_Supervisor_Dint[31+i] := Filler1_Admin.Alarm.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Filler1_To_Supervisor_Dint[38+i] := Filler1_Admin.Alarm.AckDateTime[i];
END_FOR;
Filler1_To_Supervisor_Dint[45] := Filler1_Admin.Warning.ID;
Filler1_To_Supervisor_Dint[46] := Filler1_Admin.Warning.Value;
Filler1_To_Supervisor_Dint[47] := Filler1_Admin.Warning.Category;
for i:=0 TO 6 DO
	Filler1_To_Supervisor_Dint[48+i] := Filler1_Admin.Warning.DateTime[i];
end_for;
for i:=0 TO 6 DO
	Filler1_To_Supervisor_Dint[55+i] := Filler1_Admin.Warning.AckDateTime[i];
END_FOR;
FOR i:=0 TO 6 DO
	Filler1_To_Supervisor_Dint[62+i] := Filler1_Admin.PLCDateTime[i];
END_FOR;
//Filler1_To_Supervisor_Dint[69];
//Filler1_To_Supervisor_Dint[70];
//Filler1_To_Supervisor_Dint[71];
//Filler1_To_Supervisor_Dint[72];
//Filler1_To_Supervisor_Dint[73];
//Filler1_To_Supervisor_Dint[74];
Filler1_To_Supervisor_Dint[75].0 := FLL_1_TO_TKR.FM_SUPPLY_REQUEST;
Filler1_To_Supervisor_Dint[75].1 := FLL_1_TO_TKR.FM_PRODUCT_REQUEST;
Filler1_To_Supervisor_Dint[75].2 := FLL_1_TO_TKR.FM_LEVEL_HIGH_ALARM;
Filler1_To_Supervisor_Dint[75].3 := FLL_1_TO_TKR.FM_LEVEL_LOW_ALARM;
Filler1_To_Supervisor_Dint[75].4 := FLL_1_TO_TKR.FM_WORK_WITHOUT_MES;
Filler1_To_Supervisor_Dint[75].5 := FLL_1_TO_TKR.Spare_Bool_06;
Filler1_To_Supervisor_Dint[75].6 := FLL_1_TO_TKR.Spare_Bool_07;
Filler1_To_Supervisor_Dint[75].7 := FLL_1_TO_TKR.Spare_Bool_08;
Filler1_To_Supervisor_Dint[75].8 := FLL_1_TO_TKR.Spare_Bool_09;
Filler1_To_Supervisor_Dint[75].9 := FLL_1_TO_TKR.Spare_Bool_10;
Filler1_To_Supervisor_Dint[75].10 := FLL_1_TO_TKR.Spare_Bool_11;
Filler1_To_Supervisor_Dint[75].11 := FLL_1_TO_TKR.Spare_Bool_12;
Filler1_To_Supervisor_Dint[75].12 := FLL_1_TO_TKR.Spare_Bool_13;
Filler1_To_Supervisor_Dint[75].13 := FLL_1_TO_TKR.Spare_Bool_14;
Filler1_To_Supervisor_Dint[75].14 := FLL_1_TO_TKR.Spare_Bool_15;
Filler1_To_Supervisor_Dint[75].15 := FLL_1_TO_TKR.Spare_Bool_16;
Filler1_To_Supervisor_Dint[76] := FLL_1_TO_TKR.FM_RELAY_SELECTION;
Filler1_To_Supervisor_Dint[77] := FLL_1_TO_TKR.FM_FILLER_OBJECT;
Filler1_To_Supervisor_Dint[78] := FLL_1_TO_TKR.FM_PUMP_SPEED;
Filler1_To_Supervisor_Dint[79] := FLL_1_TO_TKR.FM_MODE;
//Filler1_To_Supervisor_Dint[80];
Filler1_To_Supervisor_Dint[81].0 := CIP_FLL_1_TO_TKR.FM_RETURN_REQUEST;
Filler1_To_Supervisor_Dint[81].1 := CIP_FLL_1_TO_TKR.FM_CIP_REQUEST;
Filler1_To_Supervisor_Dint[81].2 := CIP_FLL_1_TO_TKR.FM_SUPPLY_REQUEST;
Filler1_To_Supervisor_Dint[81].3 := CIP_FLL_1_TO_TKR.FM_DRAIN_REQUEST;
Filler1_To_Supervisor_Dint[81].4 := CIP_FLL_1_TO_TKR.FM_PURGE_REQUEST;
Filler1_To_Supervisor_Dint[81].5 := CIP_FLL_1_TO_TKR.FM_SHAMPOO_WAY;
Filler1_To_Supervisor_Dint[81].6 := CIP_FLL_1_TO_TKR.FM_CONDITIONER_WAY;
Filler1_To_Supervisor_Dint[81].7 := CIP_FLL_1_TO_TKR.FM_DRAIN_IBC_WAY;
Filler1_To_Supervisor_Dint[81].8 := CIP_FLL_1_TO_TKR.FM_BLOWING_ACTIVE;
Filler1_To_Supervisor_Dint[81].9 := CIP_FLL_1_TO_TKR.Spare_Bool_10;
Filler1_To_Supervisor_Dint[81].10 := CIP_FLL_1_TO_TKR.Spare_Bool_11;
Filler1_To_Supervisor_Dint[81].11 := CIP_FLL_1_TO_TKR.Spare_Bool_12;
Filler1_To_Supervisor_Dint[81].12 := CIP_FLL_1_TO_TKR.Spare_Bool_13;
Filler1_To_Supervisor_Dint[81].13 := CIP_FLL_1_TO_TKR.Spare_Bool_14;
Filler1_To_Supervisor_Dint[81].14 := CIP_FLL_1_TO_TKR.Spare_Bool_15;
Filler1_To_Supervisor_Dint[81].15 := CIP_FLL_1_TO_TKR.Spare_Bool_16;
Filler1_To_Supervisor_Dint[82] := CIP_FLL_1_TO_TKR.FM_FILLER_OBJECT;
Filler1_To_Supervisor_Dint[83] := CIP_FLL_1_TO_TKR.FM_MODE;
//Filler1_To_Supervisor_Dint.Data[84];

(**********************************************************REAL data type****************************************************)
Filler1_To_Supervisor_Real[0] := Filler1_Status.MachSpeed;
Filler1_To_Supervisor_Real[1] := Filler1_Status.CurMachSpeed;
Filler1_To_Supervisor_Real[2] := Filler1_Status.Parameter.Value;
Filler1_To_Supervisor_Real[3] := Filler1_Admin.MachDesignSpeed;

(**********************************************************STRING data type****************************************************)
Filler1_To_Supervisor_String[0] := Filler1_Status.Parameter.Name;
Filler1_To_Supervisor_String[1] := Filler1_Status.Parameter.Unit;
Filler1_To_Supervisor_String[2] := Filler1_Admin.StopReason.Message;
Filler1_To_Supervisor_String[3] := Filler1_Admin.Alarm.Message;
Filler1_To_Supervisor_String[4] := Filler1_Admin.Warning.Message;
//Filler1_To_Supervisor_String[5];
//Filler1_To_Supervisor_String[6];
Filler1_To_Supervisor_String[7] := FLL_1_TO_TKR.FM_PRODUCTION_ORDER;
Filler1_To_Supervisor_String[8] := FLL_1_TO_TKR.FM_PRODUCT_ID;

