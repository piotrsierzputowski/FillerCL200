__METADATA__
{
  "v3Meta": {
    "objectGuid": "57e33d6a-aabf-4288-988c-f137816f5638",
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
FUNCTION AlarmsFiller_400009 : alrData
(*
	Purpose     : Maps bits of filler alarm word 400009 (nozzles 1-16 raised) to PackOS alarm text and ID.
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
IF wExceptionCode.0 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.96  Nozzle 1 raised'; AlarmsFiller_400009.dExceptionID:= 96; END_IF;	
IF wExceptionCode.1 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.97  Nozzle 2 raised'; AlarmsFiller_400009.dExceptionID:= 97; END_IF;	
IF wExceptionCode.2 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.98  Nozzle 3 raised'; AlarmsFiller_400009.dExceptionID:= 98; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.99  Nozzle 4 raised'; AlarmsFiller_400009.dExceptionID:= 99; END_IF;	
IF wExceptionCode.4 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.100 Nozzle 5 raised'; AlarmsFiller_400009.dExceptionID:= 100; END_IF;	 
IF wExceptionCode.5 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.101 Nozzle 6 raised'; AlarmsFiller_400009.dExceptionID:= 101; END_IF;	
IF wExceptionCode.6 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.102 Nozzle 7 raised'; AlarmsFiller_400009.dExceptionID:= 102; END_IF;
IF wExceptionCode.7 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.103 Nozzle 8 raised'; AlarmsFiller_400009.dExceptionID:= 103; END_IF;
IF wExceptionCode.8 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.104 Nozzle 9 raised'; AlarmsFiller_400009.dExceptionID:= 104; END_IF; 
IF wExceptionCode.9 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.105 Nozzle 10 raised'; AlarmsFiller_400009.dExceptionID:= 105; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.106 Nozzle 11 raised'; AlarmsFiller_400009.dExceptionID:= 106; END_IF;
IF wExceptionCode.11 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.107 Nozzle 12 raised'; AlarmsFiller_400009.dExceptionID:= 107; END_IF;	
IF wExceptionCode.12 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.108 Nozzle 13 raised'; AlarmsFiller_400009.dExceptionID:= 108; END_IF;	
IF wExceptionCode.13 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.109 Nozzle 14 raised'; AlarmsFiller_400009.dExceptionID:= 109; END_IF;	
IF wExceptionCode.14 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.110 Nozzle 15 raised'; AlarmsFiller_400009.dExceptionID:= 110; END_IF;
IF wExceptionCode.15 THEN AlarmsFiller_400009.strException:= 'FL1.ALARM.111 Nozzle 16 raised'; AlarmsFiller_400009.dExceptionID:= 111; END_IF;	
