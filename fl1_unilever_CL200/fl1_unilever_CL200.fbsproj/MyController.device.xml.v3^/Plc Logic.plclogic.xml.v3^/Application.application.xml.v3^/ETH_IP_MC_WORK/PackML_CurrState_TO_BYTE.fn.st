__METADATA__
{
  "v3Meta": {
    "objectGuid": "2ee3c765-6a09-4960-a522-fc05cb1c1923",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION PackML_CurrState_TO_BYTE : BYTE
VAR_INPUT
	nState				: packml.ET_States;
END_VAR
VAR
END_VAR
__IMPLEMENTATION__
IF (nState = packml.ET_States.Undefined) THEN
	PackML_CurrState_TO_BYTE:= 0;
ELSIF (nState = packml.ET_States.Clearing) THEN	
	PackML_CurrState_TO_BYTE:= 1;
ELSIF (nState = packml.ET_States.Stopped) THEN	
	PackML_CurrState_TO_BYTE:= 2;
ELSIF (nState = packml.ET_States.Starting) THEN	
	PackML_CurrState_TO_BYTE:= 3;
ELSIF (nState = packml.ET_States.Idle) THEN	
	PackML_CurrState_TO_BYTE:= 4;
ELSIF (nState = packml.ET_States.Suspended) THEN	
	PackML_CurrState_TO_BYTE:= 5;
ELSIF (nState = packml.ET_States.Execute) THEN	
	PackML_CurrState_TO_BYTE:= 6;
ELSIF (nState = packml.ET_States.Stopping) THEN	
	PackML_CurrState_TO_BYTE:= 7;
ELSIF (nState = packml.ET_States.Aborting) THEN	
	PackML_CurrState_TO_BYTE:= 8;
ELSIF (nState = packml.ET_States.Aborted) THEN	
	PackML_CurrState_TO_BYTE:= 9;
ELSIF (nState = packml.ET_States.Holding) THEN	
	PackML_CurrState_TO_BYTE:= 10;
ELSIF (nState = packml.ET_States.Held) THEN	
	PackML_CurrState_TO_BYTE:= 11;
ELSIF (nState = packml.ET_States.UnHolding) THEN	
	PackML_CurrState_TO_BYTE:= 12;
ELSIF (nState = packml.ET_States.Suspending) THEN	
	PackML_CurrState_TO_BYTE:= 13;
ELSIF (nState = packml.ET_States.UnSuspending) THEN	
	PackML_CurrState_TO_BYTE:= 14;
ELSIF (nState = packml.ET_States.Resetting) THEN	
	PackML_CurrState_TO_BYTE:= 15;
ELSIF (nState = packml.ET_States.Completing) THEN	
	PackML_CurrState_TO_BYTE:= 16;
ELSIF (nState = packml.ET_States.Complete) THEN	
	PackML_CurrState_TO_BYTE:= 17;
END_IF
