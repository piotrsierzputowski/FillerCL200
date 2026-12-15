__METADATA__
{
  "v3Meta": {
    "objectGuid": "9cb10679-87c3-47b7-9414-985637004d64",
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
FUNCTION AlarmsFiller_400007 : alrData
(*
	Purpose     : Maps filler alarm word 400007 bits to alarm text and ID for Burkert 1-16 positioner valve errors (alarms 64-79).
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
IF wExceptionCode.0 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.64 Burkert 1 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 64; END_IF;	
IF wExceptionCode.1 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.65 Burkert 2 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 65; END_IF;	
IF wExceptionCode.2 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.66 Burkert 3 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 66; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.67 Burkert 4 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 67; END_IF;	
IF wExceptionCode.4 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.68 Burkert 5 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 68; END_IF;	 
IF wExceptionCode.5 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.69 Burkert 6 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 69; END_IF;	
IF wExceptionCode.6 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.70 Burkert 7 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 70; END_IF;
IF wExceptionCode.7 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.71 Burkert 8 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 71; END_IF;
IF wExceptionCode.8 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.72 Burkert 9 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 72; END_IF; 
IF wExceptionCode.9 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.73 Burkert 10 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 73; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.74 Burkert 11 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 74; END_IF;
IF wExceptionCode.11 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.75 Burkert 12 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 75; END_IF;	
IF wExceptionCode.12 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.76 Burkert 13 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 76; END_IF;	
IF wExceptionCode.13 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.77 Burkert 14 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 77; END_IF;	
IF wExceptionCode.14 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.78 Burkert 15 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 78; END_IF;
IF wExceptionCode.15 THEN AlarmsFiller_400007.strException:= 'FL1.ALARM.79 Burkert 16 positioner valve error.'; 	AlarmsFiller_400007.dExceptionID:= 79; END_IF;	


