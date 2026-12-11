__METADATA__
{
  "v3Meta": {
    "objectGuid": "d3c49a5e-05de-4deb-a99d-ad47c9d90525",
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
Filler1_Command.UnitMode := Supervisor_To_Filler1_Dint[0];
Filler1_Command.UnitModeChangeRequest := Supervisor_To_Filler1_Dint[1].0;
Filler1_Command.MaterialInterlock := Supervisor_To_Filler1_Dint[1].1;
Filler1_Command.CmdChangeRequest := Supervisor_To_Filler1_Dint[1].2;
Filler1_Command.CntrlCmd := Supervisor_To_Filler1_Dint[2];
Filler1_Command.Parameter.ID := Supervisor_To_Filler1_Dint[3];

TKR_TO_FLL_1.RT_TANK_1_READY := Supervisor_To_Filler1_Dint[4].0;
TKR_TO_FLL_1.RT_PRODUCT_REQUEST := Supervisor_To_Filler1_Dint[4].1;
TKR_TO_FLL_1.RT_TANK_LOW_LEVEL := Supervisor_To_Filler1_Dint[4].2;
TKR_TO_FLL_1.RT_ROUTE_OK := Supervisor_To_Filler1_Dint[4].3;
TKR_TO_FLL_1.RT_PUMP_RUNNING := Supervisor_To_Filler1_Dint[4].4;
TKR_TO_FLL_1.RT_TANK_COMPLETION := Supervisor_To_Filler1_Dint[4].5;
TKR_TO_FLL_1.Spare_Bool_07 := Supervisor_To_Filler1_Dint[4].6;
TKR_TO_FLL_1.Spare_Bool_08 := Supervisor_To_Filler1_Dint[4].7;
TKR_TO_FLL_1.Spare_Bool_09 := Supervisor_To_Filler1_Dint[4].8;
TKR_TO_FLL_1.Spare_Bool_10 := Supervisor_To_Filler1_Dint[4].9;
TKR_TO_FLL_1.Spare_Bool_11 := Supervisor_To_Filler1_Dint[4].10;
TKR_TO_FLL_1.Spare_Bool_12 := Supervisor_To_Filler1_Dint[4].11;
TKR_TO_FLL_1.Spare_Bool_13 := Supervisor_To_Filler1_Dint[4].12;
TKR_TO_FLL_1.Spare_Bool_14 := Supervisor_To_Filler1_Dint[4].13;
TKR_TO_FLL_1.Spare_Bool_15 := Supervisor_To_Filler1_Dint[4].14;
TKR_TO_FLL_1.Spare_Bool_16 := Supervisor_To_Filler1_Dint[4].15;
TKR_TO_FLL_1.RT_RELAY_SELECTION := Supervisor_To_Filler1_Dint[5];
TKR_TO_FLL_1.RT_FILLER_OBJECT := Supervisor_To_Filler1_Dint[6];
TKR_TO_FLL_1.RT_PUMP_SPEED := Supervisor_To_Filler1_Dint[7];
TKR_TO_FLL_1.RT_TANK_LEVEL := Supervisor_To_Filler1_Dint[8];
//Supervisor_To_Filler1_Dint[9];
CIP_TKR_TO_FLL_1.RT_CIP_READY := Supervisor_To_Filler1_Dint[10].0;
CIP_TKR_TO_FLL_1.FM_CIP_COMPLETION := Supervisor_To_Filler1_Dint[10].1;
CIP_TKR_TO_FLL_1.RT_ROUTE_OK := Supervisor_To_Filler1_Dint[10].2;
CIP_TKR_TO_FLL_1.RT_CIP_SUPPLY_PUMP_RUNNING := Supervisor_To_Filler1_Dint[10].3;
CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING := Supervisor_To_Filler1_Dint[10].4;
CIP_TKR_TO_FLL_1.RT_TANK_LOW_LEVEL := Supervisor_To_Filler1_Dint[10].5;
CIP_TKR_TO_FLL_1.RT_CIP_RUNNING := Supervisor_To_Filler1_Dint[10].6;
CIP_TKR_TO_FLL_1.RT_DRAIN_ROUTE_OPENED := Supervisor_To_Filler1_Dint[10].7;
CIP_TKR_TO_FLL_1.RT_READY_TO_PURGE := Supervisor_To_Filler1_Dint[10].8;
CIP_TKR_TO_FLL_1.RT_STEP_FINISHED := Supervisor_To_Filler1_Dint[10].9;
CIP_TKR_TO_FLL_1.Spare_Bool_11 := Supervisor_To_Filler1_Dint[10].10;
CIP_TKR_TO_FLL_1.Spare_Bool_12 := Supervisor_To_Filler1_Dint[10].11;
CIP_TKR_TO_FLL_1.Spare_Bool_13 := Supervisor_To_Filler1_Dint[10].12;
CIP_TKR_TO_FLL_1.Spare_Bool_14 := Supervisor_To_Filler1_Dint[10].13;
CIP_TKR_TO_FLL_1.Spare_Bool_15 := Supervisor_To_Filler1_Dint[10].14;
CIP_TKR_TO_FLL_1.Spare_Bool_16 := Supervisor_To_Filler1_Dint[10].15;
CIP_TKR_TO_FLL_1.RT_FILLER_OBJECT := Supervisor_To_Filler1_Dint[11];
CIP_TKR_TO_FLL_1.FM_SUPPLY_SPEED_FEEDBACK := Supervisor_To_Filler1_Dint[12];
CIP_TKR_TO_FLL_1.FM_RETURN_SPEED_FEEDBACK := Supervisor_To_Filler1_Dint[13];
CIP_TKR_TO_FLL_1.RT_TANK_LEVEL := Supervisor_To_Filler1_Dint[14];
CIP_TKR_TO_FLL_1.RT_MODE := Supervisor_To_Filler1_Dint[15];
CIP_TKR_TO_FLL_1.RT_CURRENT_TIME := Supervisor_To_Filler1_Dint[16];
CIP_TKR_TO_FLL_1.RT_TOTAL_TIME := Supervisor_To_Filler1_Dint[17];
//Supervisor_To_Filler1_Dint_1.Data[18];

(**********************************************************REAL data type****************************************************)
Filler1_Command.MachSpeed := Supervisor_To_Filler1_Real[0];
Filler1_Command.Parameter.Value := Supervisor_To_Filler1_Real[1];

(**********************************************************STRING data type****************************************************)
Filler1_Command.Parameter.Name := Supervisor_To_Filler1_String[0];
Filler1_Command.Parameter.Unit := Supervisor_To_Filler1_String[1];
//Supervisor_To_Filler1_String[2];
//Supervisor_To_Filler1_String[3];
TKR_TO_FLL_1.RT_PRODUCTION_ORDER := Supervisor_To_Filler1_String[4];
TKR_TO_FLL_1.RT_PRODUCT_ID := Supervisor_To_Filler1_String[5];
