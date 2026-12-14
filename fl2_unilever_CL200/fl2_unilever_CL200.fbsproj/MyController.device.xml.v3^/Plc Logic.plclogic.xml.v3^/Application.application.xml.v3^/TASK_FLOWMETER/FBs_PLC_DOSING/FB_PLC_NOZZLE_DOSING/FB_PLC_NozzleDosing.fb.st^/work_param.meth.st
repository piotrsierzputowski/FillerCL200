__METADATA__
{
  "v3Meta": {
    "objectGuid": "2d18baaa-f249-41ca-8a03-95eaea7413e7",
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
METHOD work_param
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
rPresetDose			:= param.totalDose + param.nozzleCorrection;
rInitialDose		:= rPresetDose * param.initialDose;
rMainDose			:= rPresetDose * param.mainDose;
rCorrectionDose		:= param.nozzleCorrection;
rDoseDeficiency     := param.deficiencyDose;

dwPresetDose		:= REAL_TO_DWORD(rPresetDose);
dwTotalDose			:= REAL_TO_DWORD(param.totalDose);
dwInitialDose		:= REAL_TO_DWORD(rInitialDose);
dwMainDose			:= REAL_TO_DWORD(rMainDose);
dwCalcDose			:= REAL_TO_DWORD(rCalcDose);

dwLeakLevel			:= REAL_TO_DWORD(param.leakDetectionLevel);
dwLeakFlowLevel		:= REAL_TO_DWORD(param.leakDetectionFlow);
(* ################################################################################################################# *)

