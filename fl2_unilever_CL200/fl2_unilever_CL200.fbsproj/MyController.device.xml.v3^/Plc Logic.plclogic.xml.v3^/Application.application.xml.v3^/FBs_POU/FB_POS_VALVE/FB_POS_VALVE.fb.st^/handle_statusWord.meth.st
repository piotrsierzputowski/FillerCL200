__METADATA__
{
  "v3Meta": {
    "objectGuid": "daa5b68f-6a23-4720-bcfa-1ec5acdd5686",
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
METHOD handle_statusWord : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
sw.Normal:=statusWord.0;
sw.Diagnostics_active:=statusWord.1;
sw.Maintenance_required:=statusWord.2;
sw.Out_Of_specification:=statusWord.3;
sw.Warning:=statusWord.4;
sw.Error:=statusWord.5;

sw.position_controlling:=statusWord.8;
sw.Cutoff_position_up:=statusWord.9;
sw.Cutoff_position_down:=statusWord.10;
sw.Safepos_up:=statusWord.11;
sw.Safepos_down:=statusWord.12;
sw.Safepos_controlling:=statusWord.13;
sw.Manual_mode:=statusWord.14;
sw.XTune:=statusWord.15;
