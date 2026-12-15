__METADATA__
{
  "v3Meta": {
    "objectGuid": "dc74ab92-69fb-4587-8a96-00601565d8eb",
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
FUNCTION AlarmsFiller_400004 : alrData
(*
	Purpose     : Maps bits of filler alarm word 400004 to PackML exception text and ID (alarms 16-31, e.g. tank overflow, centring).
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
IF wExceptionCode.0 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.16 Frequency conveyor error'; AlarmsFiller_400004.dExceptionID:= 16; END_IF;																			//StatusReg="[b:[PLC]400004.0]" ClearReg="[w:[PLC]400088]" ClearVal="1" > </node> 
IF wExceptionCode.1 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.17 Dripping tray error'; AlarmsFiller_400004.dExceptionID:= 17; END_IF;																						//StatusReg="[b:[PLC]400004.1]" ClearReg="[w:[PLC]400088]" ClearVal="2" > </node> 
IF wExceptionCode.2 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.18 Buffer tank overflowed'; AlarmsFiller_400004.dExceptionID:= 18; END_IF;																			//StatusReg="[b:[PLC]400004.2]" ClearReg="[w:[PLC]400088]" ClearVal="4" > </node> 
IF wExceptionCode.3 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.19 Dosing module not ready'; AlarmsFiller_400004.dExceptionID:= 19; END_IF;																			//StatusReg="[b:[PLC]400004.3]" ClearReg="[w:[PLC]400088]" ClearVal="8" > </node> 
IF wExceptionCode.4 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.20 '; AlarmsFiller_400004.dExceptionID:= 20; END_IF;																									//StatusReg="[b:[PLC]400004.4]" ClearReg="[w:[PLC]400088]" ClearVal="16" > </node> 
IF wExceptionCode.5 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.21 Positioner initialization error'; AlarmsFiller_400004.dExceptionID:= 21; END_IF;																	//StatusReg="[b:[PLC]400004.5]" ClearReg="[w:[PLC]400088]" ClearVal="32" > </node> 
IF wExceptionCode.6 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.22 Positioner drive error'; AlarmsFiller_400004.dExceptionID:= 22; END_IF;																			//StatusReg="[b:[PLC]400004.6]" ClearReg="[w:[PLC]400088]" ClearVal="64" > </node> 
IF wExceptionCode.7 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.23 Filling pipes and positioner collision. Reduce filling pipes speed or increase positioner speed'; AlarmsFiller_400004.dExceptionID:= 23; END_IF;	//StatusReg="[b:[PLC]400004.7]" ClearReg="[w:[PLC]400088]" ClearVal="128" > </node> 
IF wExceptionCode.8 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.24 Filling pipes/positioner movement NOT possible. Check drive FINAL position'; AlarmsFiller_400004.dExceptionID:= 24; END_IF;							//StatusReg="[b:[PLC]400004.8]" ClearReg="[w:[PLC]400088]" ClearVal="256" > </node> 
IF wExceptionCode.9 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.25 No liquid in infeed pump'; AlarmsFiller_400004.dExceptionID:= 25; END_IF;																			//StatusReg="[b:[PLC]400004.9]" ClearReg="[w:[PLC]400088]" ClearVal="512" > </node> 
IF wExceptionCode.10 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.26 Nozzles cycle time exceeded'; AlarmsFiller_400004.dExceptionID:= 26; END_IF;																		//StatusReg="[b:[PLC]400004.10]" ClearReg="[w:[PLC]400088]" ClearVal="1024" > </ode> 
IF wExceptionCode.11 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.27 Fluid in the drain dripping tray (under dosing nozzles)'; AlarmsFiller_400004.dExceptionID:= 27; END_IF;													//StatusReg="[b:[PLC]400004.11]" ClearReg="[w:[PLC]400088]" ClearVal="2048" > </node> 
IF wExceptionCode.12 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.28 Centring device not closed properly'; AlarmsFiller_400004.dExceptionID:= 28; END_IF;																//StatusReg="[b:[PLC]400004.12]" ClearReg="[w:[PLC]400088]" ClearVal="4096" > </node> 
IF wExceptionCode.13 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.29 Main air valve fault. Check valve'; AlarmsFiller_400004.dExceptionID:= 29; END_IF;																	//StatusReg="[b:[PLC]400004.13]" ClearReg="[w:[PLC]400088]" ClearVal="8192" > </node> 
IF wExceptionCode.14 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.30 Tank filler 1 air valve fault. Check valve'; AlarmsFiller_400004.dExceptionID:= 30;  END_IF;												//StatusReg="[b:[PLC]400004.14]" ClearReg="[w:[PLC]400088]" ClearVal="16384" > </node> 	
IF wExceptionCode.15 THEN AlarmsFiller_400004.strException:= 'FL1.ALARM.31 Tank filler 2 air valve fault. Check valve'; AlarmsFiller_400004.dExceptionID:= 31; END_IF;																				//StatusReg="[b:[PLC]400004.15]" ClearReg="[w:[PLC]400088]" ClearVal="32768" > </node> 		

