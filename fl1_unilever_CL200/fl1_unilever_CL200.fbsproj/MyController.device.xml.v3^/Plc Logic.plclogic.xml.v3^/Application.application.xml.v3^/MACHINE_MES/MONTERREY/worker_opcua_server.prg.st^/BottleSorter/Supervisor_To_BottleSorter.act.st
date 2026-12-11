__METADATA__
{
  "v3Meta": {
    "objectGuid": "2a5c8882-aab5-42b5-8c82-0fd558e48451",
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
BottleSorter_Command.UnitMode := Supervisor_To_BottleSorter_Dint[0];
BottleSorter_Command.UnitModeChangeRequest := Supervisor_To_BottleSorter_Dint[1].0;
BottleSorter_Command.MaterialInterlock := Supervisor_To_BottleSorter_Dint[1].1;
BottleSorter_Command.CmdChangeRequest := Supervisor_To_BottleSorter_Dint[1].2;
BottleSorter_Command.CntrlCmd := Supervisor_To_BottleSorter_Dint[2];
BottleSorter_Command.Parameter.ID := Supervisor_To_BottleSorter_Dint[3];

(**********************************************************REAL data type****************************************************)
BottleSorter_Command.MachSpeed := Supervisor_To_BottleSorter_Real[0];
BottleSorter_Command.Parameter.Value := Supervisor_To_BottleSorter_Real[1];

(**********************************************************STRING data type****************************************************)
BottleSorter_Command.Parameter.Name := Supervisor_To_BottleSorter_String[0];
BottleSorter_Command.Parameter.Unit := Supervisor_To_BottleSorter_String[1];
