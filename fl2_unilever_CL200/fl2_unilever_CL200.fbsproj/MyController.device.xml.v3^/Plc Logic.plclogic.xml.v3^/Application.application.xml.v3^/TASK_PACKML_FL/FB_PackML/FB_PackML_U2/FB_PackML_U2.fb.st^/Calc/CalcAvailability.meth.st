__METADATA__
{
  "v3Meta": {
    "objectGuid": "6910fe50-f6ac-4663-996c-3cc9bafb84b6",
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
METHOD PRIVATE CalcAvailability : REAL
VAR_INPUT
	stateTimes : PackML_TimesRegister_Type;
END_VAR
VAR
	nProductionTime : REAL;
	nFailureStateTime : REAL;
END_VAR
__IMPLEMENTATION__
CalcAvailability := 0;

nProductionTime := DINT_TO_REAL(stateTimes.state.execute + stateTimes.state.holding + stateTimes.state.suspending);
nFailureStateTime := nProductionTime + DINT_TO_REAL(stateTimes.state.held + stateTimes.state.stopped + stateTimes.state.aborted);
IF nFailureStateTime > 0 THEN
	CalcAvailability := nProductionTime / nFailureStateTime;
END_IF

RETURN ;
