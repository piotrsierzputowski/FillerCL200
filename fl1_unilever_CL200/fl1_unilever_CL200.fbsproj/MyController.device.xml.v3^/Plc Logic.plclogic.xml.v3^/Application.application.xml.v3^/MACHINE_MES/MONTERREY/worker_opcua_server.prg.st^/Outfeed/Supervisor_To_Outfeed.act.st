__METADATA__
{
  "v3Meta": {
    "objectGuid": "7181b412-3a71-46a8-9001-3c2eb0779eba",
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
Outfeed_Command.UnitMode := Supervisor_To_Outfeed_Dint[0];
Outfeed_Command.UnitModeChangeRequest := Supervisor_To_Outfeed_Dint[1].0;
Outfeed_Command.MaterialInterlock := Supervisor_To_Outfeed_Dint[1].1;
Outfeed_Command.CmdChangeRequest := Supervisor_To_Outfeed_Dint[1].2;
Outfeed_Command.CntrlCmd := Supervisor_To_Outfeed_Dint[2];
Outfeed_Command.Parameter.ID := Supervisor_To_Outfeed_Dint[3];

(**********************************************************REAL data type****************************************************)
Outfeed_Command.MachSpeed := Supervisor_To_Outfeed_Real[0];
Outfeed_Command.Parameter.Value := Supervisor_To_Outfeed_Real[1];

(**********************************************************STRING data type****************************************************)
Outfeed_Command.Parameter.Name := Supervisor_To_Outfeed_String[0];
Outfeed_Command.Parameter.Unit := Supervisor_To_Outfeed_String[1];
