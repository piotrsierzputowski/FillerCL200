__METADATA__
{
  "v3Meta": {
    "objectGuid": "67c83765-93b7-4f7a-9530-313a87d3aadc",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD init
VAR_INPUT
END_VAR
__IMPLEMENTATION__
clrErr ();
xInitAccDcc:= TRUE;
q_xAlarm := FALSE;
q_sErrorString:= '';
(*
THIS^.iDriveNumber := THIS^.stat_iDrivesCounter;
THIS^.stat_iDrivesCounter := THIS^.stat_iDrivesCounter + 1;
*)
(*
IF ADR(THIS^) <> 0 THEN
	G_arrDrives[iDriveNumber] := ADR(THIS^);
END_IF
*)
