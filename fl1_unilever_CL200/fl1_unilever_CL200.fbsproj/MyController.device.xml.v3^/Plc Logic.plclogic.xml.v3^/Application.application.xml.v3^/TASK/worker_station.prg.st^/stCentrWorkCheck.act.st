__METADATA__
{
  "v3Meta": {
    "objectGuid": "2683556b-9749-46aa-b65c-d225fad82a86",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
xCentrInWorkPos:= ABS (machine.pseCentrFiller.state.actualPos_mm - machine.pseCentrFiller.param.targetPos) < CENTR_WORK_SKIP_TOL;
