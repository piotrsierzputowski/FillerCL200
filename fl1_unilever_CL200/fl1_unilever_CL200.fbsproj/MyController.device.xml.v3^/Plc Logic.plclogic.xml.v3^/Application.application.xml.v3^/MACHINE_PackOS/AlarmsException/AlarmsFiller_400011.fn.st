__METADATA__
{
  "v3Meta": {
    "objectGuid": "3d5cdd93-586e-438f-89ff-7a73b96ab671",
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
FUNCTION AlarmsFiller_400011 : alrData
(*
	Purpose     : Maps filler alarm word 400011 bits to alarm text and ID (nozzle drive, FL2/PDP/MC comms, rotator camera PSE, filling mode).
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
IF wExceptionCode.0 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.128 Horizontal nozzle drive axis error'; 									AlarmsFiller_400011.dExceptionID:= 128; END_IF;	
IF wExceptionCode.1 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.129 Horizontal nozzle drive timeout';										AlarmsFiller_400011.dExceptionID:= 129; END_IF;	
IF wExceptionCode.2 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.130 Horizontal nozzle drive overload'; 										AlarmsFiller_400011.dExceptionID:= 130; END_IF;
IF wExceptionCode.3 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.131 Horizontal nozzle drive stop - no safety sensor signal'; 				AlarmsFiller_400011.dExceptionID:= 131; END_IF;	
IF wExceptionCode.4 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.132 Horizontal nozzle drive collision'; 										AlarmsFiller_400011.dExceptionID:= 132; END_IF;	 
IF wExceptionCode.5 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.133 Communication error with Filler 2'; 										AlarmsFiller_400011.dExceptionID:= 133; END_IF;	
IF wExceptionCode.6 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.134 Communication error with PDP'; 											AlarmsFiller_400011.dExceptionID:= 134; END_IF;
IF wExceptionCode.7 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.135 Communication error with MC'; 											AlarmsFiller_400011.dExceptionID:= 135; END_IF;
IF wExceptionCode.8 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.136 Dosing time not achieved during test cycles'; 							AlarmsFiller_400011.dExceptionID:= 136; END_IF; 
IF wExceptionCode.9 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.137 '; 																		AlarmsFiller_400011.dExceptionID:= 137; END_IF;
IF wExceptionCode.10 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.138 Rotator camera PSE motor adjustment fault'; 							AlarmsFiller_400011.dExceptionID:= 138; END_IF;
IF wExceptionCode.11 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.139 Rotator camera PSE motor - missing power'; 								AlarmsFiller_400011.dExceptionID:= 139; END_IF;	
IF wExceptionCode.12 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.140 Filler 2 in collision position - please change position of filler 2'; 	AlarmsFiller_400011.dExceptionID:= 140; END_IF;	
IF wExceptionCode.13 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.141 Burker valve init fault'; 												AlarmsFiller_400011.dExceptionID:= 141; END_IF;	
IF wExceptionCode.14 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.142 Filling mode filler 1 and 2 wrong setting'; 							AlarmsFiller_400011.dExceptionID:= 142; END_IF;
IF wExceptionCode.15 THEN AlarmsFiller_400011.strException:= 'FL1.ALARM.143 PSE rotator camera drive error'; 										AlarmsFiller_400011.dExceptionID:= 143; END_IF;	


