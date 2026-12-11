__METADATA__
{
  "v3Meta": {
    "objectGuid": "9e2d9448-46b8-4411-b586-b7f451b432a0",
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
METHOD PRIVATE CalcPerformance : REAL
VAR_INPUT
	stats : PackML_EverallStatistics_Type;
	stateTimes : PackML_TimesRegister_Type;
END_VAR
VAR
	nVal : REAL;
END_VAR
__IMPLEMENTATION__
CalcPerformance := 0;

// design speed in ppm
nVal := (DINT_TO_REAL(stateTimes.state.execute) / 60.0) * packMLAdmin.MachDesignSpeed;
IF nVal > 0 THEN CalcPerformance := DINT_TO_REAL(stats.prodProcessedCount) / nVal; END_IF

RETURN ;
