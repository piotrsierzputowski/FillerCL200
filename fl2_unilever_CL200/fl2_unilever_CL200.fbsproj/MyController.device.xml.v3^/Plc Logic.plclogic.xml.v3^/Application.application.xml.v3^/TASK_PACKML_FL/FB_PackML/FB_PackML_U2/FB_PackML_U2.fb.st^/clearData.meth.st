__METADATA__
{
  "v3Meta": {
    "objectGuid": "c92b187a-e9d1-4409-a10c-a9f5ac6a8755",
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
METHOD PUBLIC clearData
VAR_INPUT
END_VAR
__IMPLEMENTATION__
nOldTimeBefReset := packMLAdmin.ModeCumulativeTime[packMLStatus.UnitModeCurrent];

state.statistics.prodProcessedCount := 0;
state.statistics.prodDefectiveCount := 0;

xReset := TRUE;
