__METADATA__
{
  "v3Meta": {
    "objectGuid": "8dc4056a-ae42-4315-8980-033e7db7e9ef",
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
FUNCTION AlarmsFiller_400005 : alrData
(*
	Purpose     : Maps bits of filler alarm word 400005 (vacuum pumps, CPX, rotator, PSE centring) to PackOS alarm text and ID.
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
IF wExceptionCode.0 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.32 Slide vacuum pump fault. Please check inverter.'; 			AlarmsFiller_400005.dExceptionID:= 32; END_IF;
IF wExceptionCode.1 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.33 Rotator vacuum pump fault. Please check inverter.';			AlarmsFiller_400005.dExceptionID:= 33; END_IF;
IF wExceptionCode.2 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.34 Filler 1 break valve - air pressure out of range'; 			AlarmsFiller_400005.dExceptionID:= 34; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.35 Filler 2 break valve - air pressure out of range'; 			AlarmsFiller_400005.dExceptionID:= 35; END_IF;	
IF wExceptionCode.4 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.36 CPX communication error'; 									AlarmsFiller_400005.dExceptionID:= 36; END_IF;
IF wExceptionCode.5 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.37 Rotator servodrive axis error.'; 								AlarmsFiller_400005.dExceptionID:= 37; END_IF;
IF wExceptionCode.6 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.38 Rotator servodrive timeout error.'; 							AlarmsFiller_400005.dExceptionID:= 38; END_IF;
IF wExceptionCode.7 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.39 Rotator servodrive maximum torque error.'; 					AlarmsFiller_400005.dExceptionID:= 39; END_IF;
IF wExceptionCode.8 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.40 Communication error with CPU'; 								AlarmsFiller_400005.dExceptionID:= 40; END_IF;
IF wExceptionCode.9 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.41 No liquid in auto cleaning system'; 							AlarmsFiller_400005.dExceptionID:= 41; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.42 Pax approach sensor error - check sensor'; 					AlarmsFiller_400005.dExceptionID:= 42; END_IF;	
IF wExceptionCode.11 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.43 PSE Filler left centering drive error'; 						AlarmsFiller_400005.dExceptionID:= 43; END_IF;	
IF wExceptionCode.12 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.44 PSE Filler middle centering drive error'; 					AlarmsFiller_400005.dExceptionID:= 44; END_IF;	
IF wExceptionCode.13 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.45 PSE Filler right centering drive error'; 					AlarmsFiller_400005.dExceptionID:= 45; END_IF;
IF wExceptionCode.14 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.46 PSE Filler centering drive missing power'; 					AlarmsFiller_400005.dExceptionID:= 46; END_IF;	
IF wExceptionCode.15 THEN AlarmsFiller_400005.strException:= 'FL1.ALARM.47 PSE Filler centering drive - motors in diffrent position'; 	AlarmsFiller_400005.dExceptionID:= 47; END_IF;	

