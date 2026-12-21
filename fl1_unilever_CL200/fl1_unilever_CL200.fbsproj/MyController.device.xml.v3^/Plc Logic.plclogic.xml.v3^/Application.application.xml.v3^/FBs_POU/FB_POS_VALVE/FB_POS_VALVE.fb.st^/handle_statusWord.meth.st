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
// Burkert status word (as in CL100, FIL-61): bits 0..7 = NAMUR status code, bit 8 = closed, bit 9 = opened,
// bits 10..15 = device state code. The codes are values, not single bits.
bNamur:=WORD_TO_BYTE(statusWord);
bStatus:=WORD_TO_BYTE(SHR(statusWord,10));

sw.Opened:=statusWord.9;
sw.Closed:=statusWord.8;

sw.Normal:=FALSE;
sw.Diagnostics_active:=FALSE;
sw.Maintenance_required:=FALSE;
sw.Out_Of_specification:=FALSE;
sw.Warning:=FALSE;
sw.Error:=FALSE;

CASE bNamur OF
	0: sw.Normal:=TRUE;
	1: sw.Diagnostics_active:=TRUE;
	2: sw.Maintenance_required:=TRUE;
	3: sw.Out_Of_specification:=TRUE;
	4: sw.Warning:=TRUE;
	5: sw.Error:=TRUE;
END_CASE

sw.position_controlling:=FALSE;
sw.Cutoff_position_up:=FALSE;
sw.Cutoff_position_down:=FALSE;
sw.Safepos_up:=FALSE;
sw.Safepos_down:=FALSE;
sw.Safepos_controlling:=FALSE;
sw.Manual_mode:=FALSE;
sw.XTune:=FALSE;

CASE bStatus OF
	1: sw.position_controlling:=TRUE;
	2: sw.Cutoff_position_up:=TRUE;
	3: sw.Cutoff_position_down:=TRUE;
	4: sw.Safepos_up:=TRUE;
	5: sw.Safepos_down:=TRUE;
	6: sw.Safepos_controlling:=TRUE;
	7: sw.Manual_mode:=TRUE;
	8: sw.XTune:=TRUE;
END_CASE
