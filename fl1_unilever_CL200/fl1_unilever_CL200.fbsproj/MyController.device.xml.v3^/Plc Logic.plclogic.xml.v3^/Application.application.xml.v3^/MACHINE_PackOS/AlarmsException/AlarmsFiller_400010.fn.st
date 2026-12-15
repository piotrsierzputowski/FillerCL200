__METADATA__
{
  "v3Meta": {
    "objectGuid": "ce940537-76ca-47b9-812f-57944185ec05",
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
FUNCTION AlarmsFiller_400010 : alrData
(*
	Purpose     : Maps bits of Modbus alarm word 400010 to filler alarm texts and IDs 112-127 (nozzle 17-32 raised).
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
IF wExceptionCode.0 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.112 Nozzle 17 raised'; AlarmsFiller_400010.dExceptionID:= 112; END_IF;	
IF wExceptionCode.1 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.113 Nozzle 18 raised'; AlarmsFiller_400010.dExceptionID:= 113; END_IF;	
IF wExceptionCode.2 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.114 Nozzle 19 raised'; AlarmsFiller_400010.dExceptionID:= 114; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.115 Nozzle 20 raised'; AlarmsFiller_400010.dExceptionID:= 115; END_IF;	
IF wExceptionCode.4 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.116 Nozzle 21 raised'; AlarmsFiller_400010.dExceptionID:= 116; END_IF;	 
IF wExceptionCode.5 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.117 Nozzle 22 raised'; AlarmsFiller_400010.dExceptionID:= 117; END_IF;	
IF wExceptionCode.6 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.118 Nozzle 23 raised'; AlarmsFiller_400010.dExceptionID:= 118; END_IF;
IF wExceptionCode.7 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.119 Nozzle 24 raised'; AlarmsFiller_400010.dExceptionID:= 119; END_IF;
IF wExceptionCode.8 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.120 Nozzle 25 raised'; AlarmsFiller_400010.dExceptionID:= 120; END_IF; 
IF wExceptionCode.9 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.121 Nozzle 26 raised'; AlarmsFiller_400010.dExceptionID:= 121; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.122 Nozzle 27 raised'; AlarmsFiller_400010.dExceptionID:= 122; END_IF;
IF wExceptionCode.11 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.123 Nozzle 28 raised'; AlarmsFiller_400010.dExceptionID:= 123; END_IF;	
IF wExceptionCode.12 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.124 Nozzle 29 raised'; AlarmsFiller_400010.dExceptionID:= 124; END_IF;	
IF wExceptionCode.13 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.125 Nozzle 30 raised'; AlarmsFiller_400010.dExceptionID:= 125; END_IF;	
IF wExceptionCode.14 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.126 Nozzle 31 raised'; AlarmsFiller_400010.dExceptionID:= 126; END_IF;
IF wExceptionCode.15 THEN AlarmsFiller_400010.strException:= 'FL1.ALARM.127 Nozzle 32 raised'; AlarmsFiller_400010.dExceptionID:= 127; END_IF;	
