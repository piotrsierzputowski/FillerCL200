__METADATA__
{
  "v3Meta": {
    "objectGuid": "b13c671a-4885-4b06-b4ac-8f0233bed7c6",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
Filler2_To_Supervisor_Dint[0].0 := MachineMES.Status.ResetDataCountersDone;
Filler2_To_Supervisor_Dint[1] := MachineMES.Status.CurrentEquipmentMode := machine.packML_u2.state.workMode.nMode;
Filler2_To_Supervisor_Dint[2] := MachineMES.Status.CurrentEquipmentState;
Filler2_To_Supervisor_Dint[3] := MachineMES.Command.SetpointBPMOfLine;
Filler2_To_Supervisor_Dint[4] := MachineMES.Status.DefectiveProducts := MachinePackTag.Admin.ProdDefectiveCount[0].Count;
Filler2_To_Supervisor_Dint[6].0 := MachineMES.Status.MaterialsLow := (machine.packML_u2.state.workState.execute AND MachinePackTag.Status.EquipmentInterlock.Starved);
Filler2_To_Supervisor_Dint[7].0 := MachineMES.Status.MaterialsReady := (machine.packML_u2.state.workState.execute AND NOT MachinePackTag.Status.EquipmentInterlock.Starved);
Filler2_To_Supervisor_Dint[9] := MachineMES.Status.ProductsProcessed := MachinePackTag.Admin.ProdProcessedCount[0].Count;
Filler2_To_Supervisor_Dint[11] := MachineMES.Status.ReasonIndex := MachinePackTag.Admin.StopReason.Category;
Filler2_To_Supervisor_Dint[12] := MachineMES.Status.ReasonCodeSupplemental := MachinePackTag.Admin.StopReason.ID;
Filler2_To_Supervisor_Real[0] := MachineMES.Status.CurrentMachineSpeed := MachinePackTag.Status.CurMachSpeed;
Filler2_To_Supervisor_String[0] := MachineMES.Status.ReasonText := MachinePackTag.Admin.StopReason.Message;
Filler2_To_Supervisor_Dint[14].0 := MachineMES.Status.RunPermissiveReceived;
Filler2_To_Supervisor_Dint[14].2 := MachineMES.Status.EnableLineControlReceived;
Filler2_To_Supervisor_Dint[14].4 := MachineMES.Status.ResetDataCountersReceived;
Filler2_To_Supervisor_Dint[25].0 := MachineMES.Status.HeartbeatCommunications;
Filler2_To_Supervisor_Dint[26] := MachineMES.Status.RecipeNumber;
Filler2_To_Supervisor_Dint[27] := MachineMES.Status.SetpointBPMOfLine := machine.packML_u2.config.machDesignSpeed;
Filler2_To_Supervisor_Dint[28] := MachineMES.Status.ParameterNumber;
Filler2_To_Supervisor_Dint[29] := MachineMES.Status.ParameterValue_DINT;
Filler2_To_Supervisor_Real[1] := MachineMES.Status.ParameterValue_REAL;

Filler2_To_Supervisor_Dint[30].0 := MachineMES.Status.Running := (machine.packML_u2.state.workState.execute OR
																		machine.packML_u2.state.workState.holding OR machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.unholding OR
																		machine.packML_u2.state.workState.suspending OR machine.packML_u2.state.workState.suspended OR machine.packML_u2.state.workState.unsuspending) AND
																		NOT MachineMES.Status.Waiting AND NOT MachineMES.Status.Blocked;
Filler2_To_Supervisor_Dint[30].1 := MachineMES.Status.Stopped := (NOT machine.packML_u2.state.workState.execute AND NOT
																		machine.packML_u2.state.workState.holding AND NOT machine.packML_u2.state.workState.held AND NOT machine.packML_u2.state.workState.unholding AND NOT
																		machine.packML_u2.state.workState.suspending AND NOT machine.packML_u2.state.workState.suspended AND NOT machine.packML_u2.state.workState.unsuspending);
Filler2_To_Supervisor_Dint[30].2 := MachineMES.Status.Waiting := MachinePackTag.Status.EquipmentInterlock.Starved;
Filler2_To_Supervisor_Dint[30].3 := MachineMES.Status.Blocked := MachinePackTag.Status.EquipmentInterlock.Blocked;
Filler2_To_Supervisor_Dint[30].4 := MachineMES.Status.Fault := MachinePackTag.Admin.StopReason.Trigger;
Filler2_To_Supervisor_Dint[31] := MachineMES.Status.Total_Parts := MachinePackTag.Admin.ProdProcessedCount[0].Count;
Filler2_To_Supervisor_Dint[32] := MachineMES.Status.Good_Parts := (MachinePackTag.Admin.ProdProcessedCount[0].Count - MachinePackTag.Admin.ProdDefectiveCount[0].Count);
Filler2_To_Supervisor_Dint[34] := MachineMES.Status.Rej_Count_1 := MachinePackTag.Admin.ProdDefectiveCount[0].Count;
Filler2_To_Supervisor_Dint[38] := MachineMES.Status.Alarm_Num := MachinePackTag.Admin.StopReason.ID;
Filler2_To_Supervisor_Real[12] := MachineMES.Status.Speed_SP := MachinePackTag.Status.MachSpeed;
Filler2_To_Supervisor_Real[13] := MachineMES.Status.Speed_ACT := MachinePackTag.Status.CurMachSpeed;
Filler2_To_Supervisor_String[1] := MachineMES.Status.Alarm_Desc := MachinePackTag.Admin.StopReason.Message;

Filler2_To_Supervisor_Dint[23] := MachineMES.Status.BadgeNumber;
Filler2_To_Supervisor_Dint[24].2 := MachineMES.Status.BadgeLookUpRequest;

