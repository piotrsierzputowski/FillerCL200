__METADATA__
{
  "v3Meta": {
    "objectGuid": "c9a84ac5-25f2-44b6-b666-c12e5b891f4e",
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
FUNCTION AlarmsFiller_400003 : alrData;
(*
	Purpose     : Maps filler alarm word 400003 bits to alarm text and ID (HMI comms, servo, pumping/dosing time, doors, air pressure, E-stop).
	Called from : worker_PackOS
	Returns     : alrData;
	Inputs      : wExceptionCode
*)
VAR_INPUT
	wExceptionCode	: WORD;
END_VAR
VAR
END_VAR
__IMPLEMENTATION__
IF wExceptionCode.1 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.1 Lack of communication with HMI.'; 	AlarmsFiller_400003.dExceptionID:= 1;		END_IF;	
IF wExceptionCode.2 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.2 Filling pipes servo-drive error.'; AlarmsFiller_400003.dExceptionID:= 2;		END_IF;	
IF wExceptionCode.3 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.3 Filling pipes servo-drive error. Initialization not possible.'; AlarmsFiller_400003.dExceptionID:= 3; END_IF;
IF wExceptionCode.4 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.4 Piston initialization time exceeded.';	 AlarmsFiller_400003.dExceptionID:= 4;	END_IF;	
IF wExceptionCode.5 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.5 Maximal pumping time exceeded.'; 	AlarmsFiller_400003.dExceptionID:= 5; 		END_IF;				
IF wExceptionCode.6 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.6 Maximal dosing time exceeded.'; 	AlarmsFiller_400003.dExceptionID:= 6;		END_IF;				
IF wExceptionCode.7 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.7 Nozzle raised.'; 					AlarmsFiller_400003.dExceptionID:= 7; 		END_IF;		
IF wExceptionCode.8 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.8 Front door open during active state.'; AlarmsFiller_400003.dExceptionID:= 8;	END_IF;			
IF wExceptionCode.9 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.9 Tank filler 1 - air pressure out of range'; AlarmsFiller_400003.dExceptionID:= 9;	END_IF;			
IF wExceptionCode.10 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.10 Air pressure out of range'; 		AlarmsFiller_400003.dExceptionID:= 10;	END_IF;				
IF wExceptionCode.11 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.11 FTank filler 2 - air pressure out OF range'; AlarmsFiller_400003.dExceptionID:= 11;END_IF;			
IF wExceptionCode.12 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.12 EMERGENCY STOP! Release emergency button and press reset switch';AlarmsFiller_400003.dExceptionID:= 12; END_IF;
IF wExceptionCode.13 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.13 HMI not ready'; 	AlarmsFiller_400003.dExceptionID:= 13; 	END_IF;
IF wExceptionCode.14 THEN AlarmsFiller_400003.strException:= 'FL1.ALARM.14 No packages in PAX'; AlarmsFiller_400003.dExceptionID:= 14; 	END_IF;	


