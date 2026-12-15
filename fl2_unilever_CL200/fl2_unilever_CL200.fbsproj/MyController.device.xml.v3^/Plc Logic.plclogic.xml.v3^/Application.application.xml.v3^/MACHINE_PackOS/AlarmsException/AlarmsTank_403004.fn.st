__METADATA__
{
  "v3Meta": {
    "objectGuid": "f63810f9-c020-40eb-92d5-d96bd1994ab6",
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
FUNCTION AlarmsTank_403004 : alrData
(*
	Purpose     : Maps bits of Modbus alarm word 403004 to pressure-tank alarm texts and IDs 216-231 (mostly placeholders, bit 7 rinse valve Y).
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
IF wExceptionCode.0 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.16'; AlarmsTank_403004.dExceptionID:= 216; END_IF;	
IF wExceptionCode.1 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.17'; AlarmsTank_403004.dExceptionID:= 217; END_IF;	
IF wExceptionCode.2 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.18'; AlarmsTank_403004.dExceptionID:= 218; END_IF;
IF wExceptionCode.3 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.19'; AlarmsTank_403004.dExceptionID:= 219; END_IF;	
IF wExceptionCode.4 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.20'; AlarmsTank_403004.dExceptionID:= 220; END_IF;	 
IF wExceptionCode.5 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.21'; AlarmsTank_403004.dExceptionID:= 221; END_IF;	
IF wExceptionCode.6 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.22'; AlarmsTank_403004.dExceptionID:= 222; END_IF;
IF wExceptionCode.7 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.23 Rinse valve Y close error'; AlarmsTank_403004.dExceptionID:= 223; END_IF;
IF wExceptionCode.8 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.24'; AlarmsTank_403004.dExceptionID:= 224; END_IF; 
IF wExceptionCode.9 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.25'; AlarmsTank_403004.dExceptionID:= 225; END_IF;
IF wExceptionCode.10 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.26'; AlarmsTank_403004.dExceptionID:= 226; END_IF;
IF wExceptionCode.11 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.27'; AlarmsTank_403004.dExceptionID:= 227; END_IF;	
IF wExceptionCode.12 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.28'; AlarmsTank_403004.dExceptionID:= 228; END_IF;	
IF wExceptionCode.13 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.29'; AlarmsTank_403004.dExceptionID:= 229; END_IF;	
IF wExceptionCode.14 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.30'; AlarmsTank_403004.dExceptionID:= 230; END_IF;
IF wExceptionCode.15 THEN AlarmsTank_403004.strException:= 'PTANK1.ALARM.31'; AlarmsTank_403004.dExceptionID:= 231; END_IF;	


