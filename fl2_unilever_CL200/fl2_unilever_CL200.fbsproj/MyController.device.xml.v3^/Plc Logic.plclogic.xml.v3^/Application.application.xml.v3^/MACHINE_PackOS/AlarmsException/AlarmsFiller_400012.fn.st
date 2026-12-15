__METADATA__
{
  "v3Meta": {
    "objectGuid": "5e090c38-e43a-473e-ac08-77aa491fd36a",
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
FUNCTION AlarmsFiller_400012 : alrData
(*
	Purpose     : Maps bits of filler alarm word 400012 to PackML exception text and ID (centring sensors, leak detection, alarms 144-159).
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
IF wExceptionCode.0 THEN AlarmsFiller_400012.strException:= 'FL1.ALARM.144 Center device - no signal FROM open sensors'; 	AlarmsFiller_400012.dExceptionID:= 144; END_IF;	
IF wExceptionCode.1 THEN AlarmsFiller_400012.strException:= 'FL1.ALARM.145 Center device - no signal from close sensors'; 	AlarmsFiller_400012.dExceptionID:= 145; END_IF;	
IF wExceptionCode.2 THEN AlarmsFiller_400012.strException:= 'FL1.ALARM.146 Leak detection - please check all nozzles'; 		AlarmsFiller_400012.dExceptionID:= 146; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 147; END_IF;	
IF wExceptionCode.4 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 148; END_IF;	 
IF wExceptionCode.5 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 149; END_IF;	
IF wExceptionCode.6 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 150; END_IF;
IF wExceptionCode.7 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 151; END_IF;
IF wExceptionCode.8 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 152; END_IF; 
IF wExceptionCode.9 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 153; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 154; END_IF;
IF wExceptionCode.11 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 155; END_IF;	
IF wExceptionCode.12 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 156; END_IF;	
IF wExceptionCode.13 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 157; END_IF;	
IF wExceptionCode.14 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 158; END_IF;
IF wExceptionCode.15 THEN AlarmsFiller_400012.strException:= ''; AlarmsFiller_400012.dExceptionID:= 159; END_IF;	



	
