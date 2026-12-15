__METADATA__
{
  "v3Meta": {
    "objectGuid": "957d227e-89e8-4df6-a206-03f7c6538710",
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
FUNCTION AlarmsTank_403006 : alrData
(*
	Purpose     : Maps bits of buffer tank alarm word 403006 to PackML exception text and ID (inlet, drain, manifold, sprayball valve errors).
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
IF wExceptionCode.0 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.48 Inlet valve L open error'; AlarmsTank_403006.dExceptionID:= 248; END_IF;	
IF wExceptionCode.1 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.49 Inlet valve L close error'; AlarmsTank_403006.dExceptionID:= 249; END_IF;	
IF wExceptionCode.2 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.50 Inlet drain valve D open error'; AlarmsTank_403006.dExceptionID:= 250; END_IF;
IF wExceptionCode.3 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.51 Inlet drain valve D close error'; AlarmsTank_403006.dExceptionID:= 251; END_IF;	
IF wExceptionCode.4 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.52 Colector drain valve J2 open error'; AlarmsTank_403006.dExceptionID:= 252; END_IF;	 
IF wExceptionCode.5 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.53 Colector drain valve J2 close error'; AlarmsTank_403006.dExceptionID:= 253; END_IF;	
IF wExceptionCode.6 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.54 Manifold valve N open error'; AlarmsTank_403006.dExceptionID:= 254; END_IF;
IF wExceptionCode.7 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.55 Manifold valve N close error'; AlarmsTank_403006.dExceptionID:= 255; END_IF;
IF wExceptionCode.8 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.56 Sprayball valve H open error'; AlarmsTank_403006.dExceptionID:= 256; END_IF; 
IF wExceptionCode.9 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.57 Sprayball valve H close error'; AlarmsTank_403006.dExceptionID:= 257; END_IF;
IF wExceptionCode.10 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.58 Sprayball valve I open error'; AlarmsTank_403006.dExceptionID:= 258; END_IF;
IF wExceptionCode.11 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.59 Sprayball valve I close error'; AlarmsTank_403006.dExceptionID:= 259; END_IF;	
IF wExceptionCode.12 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.60 Rinse valve Z open error'; AlarmsTank_403006.dExceptionID:= 260; END_IF;	
IF wExceptionCode.13 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.61 Rinse valve Z close error'; AlarmsTank_403006.dExceptionID:= 261; END_IF;	
IF wExceptionCode.14 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.62'; AlarmsTank_403006.dExceptionID:= 262; END_IF;
IF wExceptionCode.15 THEN AlarmsTank_403006.strException:= 'PTANK1.ALARM.63'; AlarmsTank_403006.dExceptionID:= 263; END_IF;	

