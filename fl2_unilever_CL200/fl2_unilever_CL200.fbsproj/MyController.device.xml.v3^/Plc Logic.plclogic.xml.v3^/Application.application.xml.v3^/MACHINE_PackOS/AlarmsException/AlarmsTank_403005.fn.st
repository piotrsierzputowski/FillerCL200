__METADATA__
{
  "v3Meta": {
    "objectGuid": "fe66ee33-3b1f-4b04-9e79-486c0a2c0c4d",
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
FUNCTION AlarmsTank_403005 : alrData
(*
	Purpose     : Maps tank alarm word 403005 bits to alarm text and ID for open/close errors of tank valves F, T, O, P, R, S, J1 and A.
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
IF wExceptionCode.0 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.32 Tank drain valve F open error'; AlarmsTank_403005.dExceptionID:= 232; END_IF;	
IF wExceptionCode.1 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.33 Tank drain valve F close error'; AlarmsTank_403005.dExceptionID:= 233; END_IF;	
IF wExceptionCode.2 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.34 CIP valve T open error'; AlarmsTank_403005.dExceptionID:= 234; END_IF;
IF wExceptionCode.3 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.35 CIP valve T close error'; AlarmsTank_403005.dExceptionID:= 235; END_IF;	
IF wExceptionCode.4 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.36 Manifold cleaning valve O open error'; AlarmsTank_403005.dExceptionID:= 236; END_IF;	 
IF wExceptionCode.5 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.37 Manifold cleaning valve O close error'; AlarmsTank_403005.dExceptionID:= 237; END_IF;	
IF wExceptionCode.6 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.38 Manifold cleaning valve P open error'; AlarmsTank_403005.dExceptionID:= 238; END_IF;
IF wExceptionCode.7 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.39 Manifold cleaning valve P close error'; AlarmsTank_403005.dExceptionID:= 239; END_IF;
IF wExceptionCode.8 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.40 Manifold cleaning valve R open error'; AlarmsTank_403005.dExceptionID:= 240; END_IF; 
IF wExceptionCode.9 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.41 Manifold cleaning valve R close error'; AlarmsTank_403005.dExceptionID:= 241; END_IF;
IF wExceptionCode.10 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.42 Manifold cleaning valve S open error'; AlarmsTank_403005.dExceptionID:= 242; END_IF;
IF wExceptionCode.11 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.43 Manifold cleaning valve S close error'; AlarmsTank_403005.dExceptionID:= 243; END_IF;	
IF wExceptionCode.12 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.44 Colector drain valve J1 open error'; AlarmsTank_403005.dExceptionID:= 244; END_IF;	
IF wExceptionCode.13 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.45 Colector drain valve J1 close error'; AlarmsTank_403005.dExceptionID:= 245; END_IF;	
IF wExceptionCode.14 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.46 Inlet valve A open error'; AlarmsTank_403005.dExceptionID:= 246; END_IF;
IF wExceptionCode.15 THEN AlarmsTank_403005.strException:= 'PTANK1.ALARM.47 Inlet valve A close error'; AlarmsTank_403005.dExceptionID:= 247; END_IF;	

