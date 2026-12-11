__METADATA__
{
  "v3Meta": {
    "objectGuid": "b134c388-54ed-4d68-94d5-7d40abb89a18",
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
METHOD PRIVATE CalcQuality : REAL
VAR_INPUT
	stats : PackML_EverallStatistics_Type;
END_VAR
__IMPLEMENTATION__
CalcQuality := 0;

IF stats.prodConsumedCount > 0 THEN CalcQuality := DINT_TO_REAL(stats.prodProcessedCount) / DINT_TO_REAL(stats.prodConsumedCount); END_IF
	
RETURN ;
