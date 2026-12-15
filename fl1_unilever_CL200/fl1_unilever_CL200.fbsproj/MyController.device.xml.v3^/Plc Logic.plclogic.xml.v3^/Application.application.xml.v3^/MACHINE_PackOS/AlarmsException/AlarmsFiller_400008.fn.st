__METADATA__
{
  "v3Meta": {
    "objectGuid": "2823f693-9060-4a4a-b464-2f8ee243d881",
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
FUNCTION AlarmsFiller_400008 : alrData
(*
	Purpose     : Maps bits of filler alarm word 400008 to PackML exception text and ID (Burkert positioner valves 17-32, alarms 80-95).
	Called from : worker_PackOS
	Returns     : alrData
	Inputs      : wExceptionCode
*)
VAR_INPUT
	wExceptionCode	: WORD;
END_VAR
VAR
END_VAR
__IMPLEMENTATION__
IF wExceptionCode.0 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.80 Burkert 17 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 80; END_IF;	
IF wExceptionCode.1 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.81 Burkert 18 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 81; END_IF;	
IF wExceptionCode.2 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.82 Burkert 19 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 82; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.83 Burkert 20 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 83; END_IF;	
IF wExceptionCode.4 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.84 Burkert 21 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 84; END_IF;	 
IF wExceptionCode.5 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.85 Burkert 22 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 85; END_IF;	
IF wExceptionCode.6 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.86 Burkert 23 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 86; END_IF;
IF wExceptionCode.7 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.87 Burkert 24 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 87; END_IF;
IF wExceptionCode.8 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.88 Burkert 25 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 88; END_IF; 
IF wExceptionCode.9 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.89 Burkert 26 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 89; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.90 Burkert 27 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 90; END_IF;
IF wExceptionCode.11 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.91 Burkert 28 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 91; END_IF;	
IF wExceptionCode.12 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.92 Burkert 29 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 92; END_IF;	
IF wExceptionCode.13 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.93 Burkert 30 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 93; END_IF;	
IF wExceptionCode.14 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.94 Burkert 31 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 94; END_IF;
IF wExceptionCode.15 THEN AlarmsFiller_400008.strException:= 'FL1.ALARM.95 Burkert 32 positioner valve error.'; AlarmsFiller_400008.dExceptionID:= 95; END_IF;	
