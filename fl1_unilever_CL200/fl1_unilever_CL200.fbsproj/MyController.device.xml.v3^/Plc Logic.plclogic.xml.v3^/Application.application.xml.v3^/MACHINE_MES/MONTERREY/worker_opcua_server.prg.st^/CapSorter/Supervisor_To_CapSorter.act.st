__METADATA__
{
  "v3Meta": {
    "objectGuid": "10adc7c6-15a4-4433-9755-621b661966b8",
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
CapSorter_Command.UnitMode := Supervisor_To_CapSorter_Dint[0];
CapSorter_Command.UnitModeChangeRequest := Supervisor_To_CapSorter_Dint[1].0;
CapSorter_Command.MaterialInterlock := Supervisor_To_CapSorter_Dint[1].1;
CapSorter_Command.CmdChangeRequest := Supervisor_To_CapSorter_Dint[1].2;
CapSorter_Command.CntrlCmd := Supervisor_To_CapSorter_Dint[2];
CapSorter_Command.Parameter.ID := Supervisor_To_CapSorter_Dint[3];

(**********************************************************REAL data type****************************************************)
CapSorter_Command.MachSpeed := Supervisor_To_CapSorter_Real[0];
CapSorter_Command.Parameter.Value := Supervisor_To_CapSorter_Real[1];

(**********************************************************STRING data type****************************************************)
CapSorter_Command.Parameter.Name := Supervisor_To_CapSorter_String[0];
CapSorter_Command.Parameter.Unit := Supervisor_To_CapSorter_String[1];
