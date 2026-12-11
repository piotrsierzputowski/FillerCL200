__METADATA__
{
  "v3Meta": {
    "objectGuid": "791b8c7d-e0b2-4b46-83f8-ab8dbc0691c8",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
MachineMES.Command.RunPermissive := Supervisor_To_Filler2_Dint[0].0;
MachineMES.Command.EnableLineControl := Supervisor_To_Filler2_Dint[0].2;
MachineMES.Command.DisableLineControl := Supervisor_To_Filler2_Dint[0].3;
MachineMES.Command.ResetDataCounters := Supervisor_To_Filler2_Dint[0].4;
MachineMES.Command.HeartbeatCommunications := Supervisor_To_Filler2_Dint[11].0;
MachineMES.Command.SetpointBPMOfLine := Supervisor_To_Filler2_Dint[13];
MachineMES.Command.ParameterNumber := Supervisor_To_Filler2_Dint[14];
MachineMES.Command.ParameterValue_DINT := Supervisor_To_Filler2_Dint[15];
MachineMES.Command.ParameterValue_REAL := Supervisor_To_Filler2_Real[0];

MachineMES.Command.AccessLevelReturn := Supervisor_To_Filler2_Dint[9];
MachineMES.Command.BadgeLookUpComplete := Supervisor_To_Filler2_Dint[10].2;
