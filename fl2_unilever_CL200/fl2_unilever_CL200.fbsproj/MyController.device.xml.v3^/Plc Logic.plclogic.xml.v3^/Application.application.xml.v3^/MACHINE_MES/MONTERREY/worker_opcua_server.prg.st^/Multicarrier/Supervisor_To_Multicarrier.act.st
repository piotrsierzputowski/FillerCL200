__METADATA__
{
  "v3Meta": {
    "objectGuid": "7434bb99-0a56-45b9-b332-aed350ecdebc",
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
Multicarrier_Command.UnitMode := Supervisor_To_Multicarrier_Dint[0];
Multicarrier_Command.UnitModeChangeRequest := Supervisor_To_Multicarrier_Dint[1].0;
Multicarrier_Command.MaterialInterlock := Supervisor_To_Multicarrier_Dint[1].1;
Multicarrier_Command.CmdChangeRequest := Supervisor_To_Multicarrier_Dint[1].2;
Multicarrier_Command.CntrlCmd := Supervisor_To_Multicarrier_Dint[2];
Multicarrier_Command.Parameter.ID := Supervisor_To_Multicarrier_Dint[3];

(**********************************************************REAL data type****************************************************)
Multicarrier_Command.MachSpeed := Supervisor_To_Multicarrier_Real[0];
Multicarrier_Command.Parameter.Value := Supervisor_To_Multicarrier_Real[1];

(**********************************************************STRING data type****************************************************)
Multicarrier_Command.Parameter.Name := Supervisor_To_Multicarrier_String[0];
Multicarrier_Command.Parameter.Unit := Supervisor_To_Multicarrier_String[1];
