__METADATA__
{
  "v3Meta": {
    "objectGuid": "2222d7ab-5fa1-4570-b56e-be24c3d59573",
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
FUNCTION AlarmsTank_403003 : alrData
(*
	Purpose     : Maps bits of buffer tank alarm word 403003 (temperature, level, pressure) to PackOS alarm text and ID.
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
IF wExceptionCode.1 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.1'; AlarmsTank_403003.dExceptionID:= 201; END_IF;	
IF wExceptionCode.2 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.2 Temperature too high'; AlarmsTank_403003.dExceptionID:= 202; END_IF;
IF wExceptionCode.3 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.3'; AlarmsTank_403003.dExceptionID:= 203; END_IF;	
IF wExceptionCode.4 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.4'; AlarmsTank_403003.dExceptionID:= 204; END_IF;	 
IF wExceptionCode.5 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.5 Liquid level in the tank exceeded maximum level'; AlarmsTank_403003.dExceptionID:= 205; END_IF;	
IF wExceptionCode.6 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.6 Pressure in the tank exceeded maximum value'; AlarmsTank_403003.dExceptionID:= 206; END_IF;
IF wExceptionCode.7 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.7'; AlarmsTank_403003.dExceptionID:= 207; END_IF;
IF wExceptionCode.8 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.8'; AlarmsTank_403003.dExceptionID:= 208; END_IF; 
IF wExceptionCode.9 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.9'; AlarmsTank_403003.dExceptionID:= 209; END_IF;
IF wExceptionCode.10 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.10'; AlarmsTank_403003.dExceptionID:= 210; END_IF;
IF wExceptionCode.11 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.11 Too high level in tank to start nozzle cleaning'; AlarmsTank_403003.dExceptionID:= 211; END_IF;	
IF wExceptionCode.12 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.12'; AlarmsTank_403003.dExceptionID:= 212; END_IF;	
IF wExceptionCode.13 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.13'; AlarmsTank_403003.dExceptionID:= 213; END_IF;	
IF wExceptionCode.14 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.14'; AlarmsTank_403003.dExceptionID:= 214; END_IF;
IF wExceptionCode.15 THEN AlarmsTank_403003.strException:= 'PTANK1.ALARM.15'; AlarmsTank_403003.dExceptionID:= 215; END_IF;	


