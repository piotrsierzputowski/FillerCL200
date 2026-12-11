__METADATA__
{
  "v3Meta": {
    "objectGuid": "ae3ff9b9-db81-46c4-be37-c3222dacac81",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
MachinePackTag.Command.UnitMode := Filler1_Command.UnitMode;
MachinePackTag.Command.UnitModeChangeRequest := Filler1_Command.UnitModeChangeRequest;
MachinePackTag.Command.MachSpeed := Filler1_Command.MachSpeed;
Filler1_Command.MaterialInterlock;
FOR i:=0 TO 15 DO
	IF Filler1_Command.CntrlCmd = EXPT(2,i) THEN	
		MachinePackTag.Command.CntrlCmd := i;
	END_IF
END_FOR
MachinePackTag.Command.CmdChangeRequest := Filler1_Command.CmdChangeRequest;
Filler1_Command.Parameter.ID;
Filler1_Command.Parameter.Name;
Filler1_Command.Parameter.Unit;
Filler1_Command.Parameter.Value;

MachinePackTag.Command.ProdDefectiveCountReset:=Filler1_Command.ProdDefectiveCountReset;
MachinePackTag.Command.ProdProcessedCountReset:=Filler1_Command.ProdProcessedCountReset;
