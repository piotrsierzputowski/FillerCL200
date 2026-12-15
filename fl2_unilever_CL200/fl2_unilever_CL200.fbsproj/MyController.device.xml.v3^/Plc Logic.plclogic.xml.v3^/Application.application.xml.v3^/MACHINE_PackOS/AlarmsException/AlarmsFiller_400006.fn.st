__METADATA__
{
  "v3Meta": {
    "objectGuid": "8e2e723b-f8dd-4957-90f1-7bf2cd921d57",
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
FUNCTION AlarmsFiller_400006 : alrData
(*
	Purpose     : Maps bits of Modbus alarm word 400006 to filler alarm texts and IDs 48-63 (pushing/conveyor servo, capper, pax feeder).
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
IF wExceptionCode.0 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.48 Pushing servodrive error during operation - timeout'; 		AlarmsFiller_400006.dExceptionID:= 48; END_IF;
IF wExceptionCode.1 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.49 Pushing servodrive error. Push move is not safety.'; 			AlarmsFiller_400006.dExceptionID:= 49; END_IF;
IF wExceptionCode.2 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.50 Conveyor servodrive axis error'; 								AlarmsFiller_400006.dExceptionID:= 50; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.51 Conveyor servodrive error. Pushing motor in wrong position.'; AlarmsFiller_400006.dExceptionID:= 51; END_IF;
IF wExceptionCode.4 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.52 Conveyor servodrive error - overload'; 						AlarmsFiller_400006.dExceptionID:= 52; END_IF;
IF wExceptionCode.5 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.53 Conveyor servodrive error - output sensor active'; 			AlarmsFiller_400006.dExceptionID:= 53; END_IF;
IF wExceptionCode.6 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.54 Outfeed overflow'; 											AlarmsFiller_400006.dExceptionID:= 54; END_IF;	
IF wExceptionCode.7 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.55 Defective product 2'; 										AlarmsFiller_400006.dExceptionID:= 55; END_IF;	
IF wExceptionCode.8 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.56 Conveyor servodrive error - no signal from home sensor'; 		AlarmsFiller_400006.dExceptionID:= 56; END_IF;
IF wExceptionCode.9 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.57 Capper machine active during filler initialization'; 			AlarmsFiller_400006.dExceptionID:= 57; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.58 Pushing motor in capper in wrong position'; 					AlarmsFiller_400006.dExceptionID:= 58; END_IF;
IF wExceptionCode.11 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.59 Too much paxes in pushing area - remove paxes'; 				AlarmsFiller_400006.dExceptionID:= 59; END_IF;
IF wExceptionCode.12 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.60 Pax cage conveyor in wrong position'; 						AlarmsFiller_400006.dExceptionID:= 60; END_IF;
IF wExceptionCode.13 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.61 No sensor signal from the pusher'; 							AlarmsFiller_400006.dExceptionID:= 61; END_IF;
IF wExceptionCode.14 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.62 Conveyor servodrive error - timeout'; 						AlarmsFiller_400006.dExceptionID:= 62; END_IF;
IF wExceptionCode.15 THEN AlarmsFiller_400006.strException:= 'FL1.ALARM.63 Input paxes in wrong position. Check paxes.'; 				AlarmsFiller_400006.dExceptionID:= 63; END_IF;



