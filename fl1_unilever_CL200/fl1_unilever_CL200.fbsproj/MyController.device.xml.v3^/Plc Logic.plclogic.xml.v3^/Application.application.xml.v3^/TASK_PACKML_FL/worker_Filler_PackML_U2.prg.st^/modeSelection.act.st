__METADATA__
{
  "v3Meta": {
    "objectGuid": "42e62278-1bd6-4748-8af9-f435c69b143f",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(*Force Production mode when Undefined mode*)

IF machine.packML_u2.state.workMode.undefined THEN
	machine.packML_u2.drive.changeWorkMode(select := PackML.ET_Modes.Producing);
END_IF

IF machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted THEN
	(*External control*)
	R_TRIG_UnitModeChangeRequest(CLK:=MachinePackTag.Command.UnitModeChangeRequest);
	IF R_TRIG_UnitModeChangeRequest.Q THEN
		machine.packML_u2.drive.changeWorkMode(select := MachinePackTag.Command.UnitMode);
	END_IF
	(*HMI control*)
	R_TRIG_HMIManualMode(CLK:=machine.state.manualMode);
	IF R_TRIG_HMIManualMode.Q THEN 
		IF (machine.packML_u2.state.workMode.auto) THEN 
			machine.packML_u2.drive.changeWorkMode(select := PackML.ET_Modes.Manual); 
		END_IF
	END_IF
	F_TRIG_HMIManualMode(CLK:=machine.state.manualMode);
	IF F_TRIG_HMIManualMode.Q THEN 
		IF (machine.packML_u2.state.workMode.manual) THEN 
			machine.packML_u2.drive.changeWorkMode(select := PackML.ET_Modes.Producing); 
		END_IF
	END_IF
END_IF

