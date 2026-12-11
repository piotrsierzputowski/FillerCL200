__METADATA__
{
  "v3Meta": {
    "objectGuid": "87e2504c-7146-485d-9c8f-3ba17d45f79c",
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
METHOD PRIVATE CalcStatistics
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.statistics.prodConsumedCount	:= state.statistics.prodProcessedCount + state.statistics.prodDefectiveCount;

// availability
state.statistics.availability		:= CalcAvailability(stateTimes := state.workTime.auto.total);

// performance
state.statistics.performance		:= CalcPerformance(stats := state.statistics, stateTimes := state.workTime.auto.total);

// quality
state.statistics.quality 			:= CalcQuality(stats := state.statistics);

//=================================================================================
state.statistics.OEE	:= state.statistics.availability * state.statistics.performance * state.statistics.quality;
