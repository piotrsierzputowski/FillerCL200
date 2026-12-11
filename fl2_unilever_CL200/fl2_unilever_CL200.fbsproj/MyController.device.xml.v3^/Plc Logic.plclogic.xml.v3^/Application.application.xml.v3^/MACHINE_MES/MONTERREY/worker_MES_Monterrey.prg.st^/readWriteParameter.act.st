__METADATA__
{
  "v3Meta": {
    "objectGuid": "cb8c98fe-f836-48a8-926c-23d250945709",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__

CASE step_RW OF 
	
	0:
		IF Filler1_Command.CntrlCmd.12 THEN
			step_RW := 1;
		END_IF
		IF Filler1_Command.CntrlCmd.13 THEN
			step_RW := 2;
		END_IF
		
	1:
		parameter_P := Filler1_Command.Parameter.ID;
		step_RW := 3;
		
	2:
		parameter_P := Filler1_Command.Parameter.ID;
		step_RW := 5;
		
	3:
		Filler1_Status.Parameter := parameter[parameter_P];
		step_RW := 4;
		
	4:
		Filler1_Status.StateCurrent.19 := TRUE;
		r_Status_Read(IN:=TRUE, PT:=T#250MS);
		IF r_Status_Read.Q THEN
			r_Status_Read(IN:=FALSE, PT:=T#0MS);
			Filler1_Status.StateCurrent.19 := FALSE;
			step_RW := 0;
		END_IF
		
	5:
		parameter[parameter_P] := Filler1_Command.Parameter;
		step_RW := 6;
		
	6:
		Filler1_Status.StateCurrent.20 := TRUE;
		r_Cmd_Write(IN:=TRUE, PT:=T#250MS);
		IF r_Cmd_Write.Q THEN
			r_Cmd_Write(IN:=FALSE, PT:=T#0MS);
			Filler1_Status.StateCurrent.20 := FALSE;
			step_RW := 0;
		END_IF
			

END_CASE
