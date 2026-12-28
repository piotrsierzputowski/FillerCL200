__METADATA__
{
  "v3Meta": {
    "objectGuid": "b4d9913a-fb54-4e5e-8b0f-58861f179f91",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
TON_CentrWork(IN:= FALSE, PT:= , Q=> , ET=> );
xCentrInWorkPos:= ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) < CENTR_WORK_SKIP_TOL;
