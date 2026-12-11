__METADATA__
{
  "v3Meta": {
    "objectGuid": "701b11d3-cd64-41a8-b4a3-e866edcb66e0",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (NOT i_stParam.config) THEN
	RETURN;	
END_IF

// Error Code lookup for ATV320 Drive Error
(*
Fault type group
0 - no fault
1 - Fault detection codes which require a power reset after the detected fault is cleared (22 faults)
2- Fault detection codes that can be cleared with the automatic restart function after the cause has disappeared (29  faults)
3- Fault detection codes that can be cleared with the automatic restart function after the cause has disappeared (9 faults)
*)

fbReadSDO_LFT(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	ENABLE:= q_stState.can_OK AND fbControlATV.q_xAlrm, 
	TIMEOUT:= , 
	CONFIRM=> , 
	ERROR=> , 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	CHANNEL:= , 
	INDEX:= 16#2029, 
	SUBINDEX:= 16#16,
	DATA:= ADR(arrayReadLastFault), 
	DATALENGTH:= uiDataSize, 
	ERRORINFO=> );

stConvLastFault.abValue := arrayReadLastFault;

sAuxString := Concat('A;',INT_TO_STRING(i_iDynamicTextNumber));
sAuxString := Concat(sAuxString,';');
sAuxString := Concat(sAuxString,i_sDriveName);
sAuxString := Concat(sAuxString, ' - ');
//sAuxString := Concat(i_sDriveName, ' - ');

fbTON_EStopFilter(IN:= NOT q_stState.emergencyStop AND q_stState.can_OK AND (xCmdRunFwd OR xCmdRunRev),
			PT := T#200MS);
			
fbTON_PwrFilter(in := NOT q_stState.pwrStatus AND q_stState.can_OK, PT := T#200MS);

IF fbTON_EStopFilter.Q THEN
	sAuxString := Concat(sAuxString, 'STATE - STO [Safe Torque Off] - Safety Torque off / Quick stop (cleared with automatic restart) '); 
	//q_wErrorID := 1000; 
	q_xAlarm := TRUE;
END_IF
IF q_stState.errTorque AND q_stState.can_OK THEN 
	sAuxString := Concat(sAuxString, 'STATE - Max user set torque exceeded. Check for blockage (cleared with automatic restart) ');
	//q_wErrorID := 1001;
	q_xAlarm := TRUE;
END_IF
//IF NOT q_stState.pwrStatus AND q_stState.can_OK  THEN 
IF fbTON_PwrFilter.Q THEN 
	sAuxString := Concat(sAuxString, 'STATE - No main supply power (cleared with automatic restart) ');
	//q_wErrorID := 1002;
	q_xAlarm := TRUE;
END_IF
IF fbControlATV.q_xAlrm AND q_stState.can_OK AND NOT xAuxCanErrorPresent THEN
	q_wErrorID := UINT_TO_WORD(stConvLastFault.rValue);
	q_xAlarm := TRUE;
END_IF
//IF fbCanErrorDetection.Q  THEN
IF NOT q_stState.can_OK THEN
	q_wErrorID := 34;
	q_xAlarm := TRUE;
	xAuxCanErrorPresent := TRUE;
END_IF

//IF q_xAlarm AND xAuxReset THEN 
(*
IF xAuxReset THEN 
	q_xAlarm := FALSE;
	xAuxCanErrorPresent := FALSE;
	q_wErrorID := 0;
END_IF
*)	


CASE q_wErrorID OF 
0: q_sErrorString := ' ';
2: q_sErrorString := 'EEF1 [Control Eeprom] -  EEprom control fault (power reset required)';
3: q_sErrorString := 'CFF [Incorrect config.] -  Incorrect configuration (cleared with automatic restart)';
4: q_sErrorString := 'CFI [Invalid config.] -  Invalid config parameters (cleared with automatic restart)';
5: q_sErrorString := 'SLF1 [Modbus com.] -  Modbus coms fault (cleared with automatic restart)';
6: q_sErrorString := 'ILF [int. com.link] -  Com Internal link fault (power reset required)';
7: q_sErrorString := 'CNF [Com. network] -  Network fault (cleared with automatic restart)';
8: q_sErrorString := 'EPF1 [External flt-LI/Bit] -  External fault logic input (cleared with automatic restart)';
9: q_sErrorString := 'OCF [Overcurrent] -  Overcurrent fault (cleared with automatic restart)';
10: q_sErrorString := 'CRF1 [Precharge] -  Precharge (power reset required)';
11: q_sErrorString := 'SPF [Speed fdback loss] -  Speed feedback loss (power reset required)';
12: q_sErrorString := 'ANF [Load slipping] -  Output speed <> ref (power reset required)';
16: q_sErrorString := 'OHF [Drive overheat] -  Drive overheating fault (cleared with automatic restart)';
17: q_sErrorString := 'OLF [Motor overload] -  Motor overload fault (cleared with automatic restart)';
18: q_sErrorString := 'OBF [Overbraking] -  DC bus overvoltage fault (cleared with automatic restart)';
19: q_sErrorString := 'OSF [Mains overvoltage] -  Supply overvoltage fault (cleared with automatic restart)';
20: q_sErrorString := 'OPF1 [1 output phase loss] -  1 motor phase loss fault (cleared with automatic restart)';
21: q_sErrorString := 'PHF [Input phase loss] -  Supply phase loss fault (cleared with automatic restart)';
22: q_sErrorString := 'USF [Undervoltage] -  Supply undervolt fault (cleared with automatic restart)';
23: q_sErrorString := 'SCF1 [Motor short circuit] -  Motor short circuit (cleared with automatic restart)';
24: q_sErrorString := 'SOF [Overspeed] -  Motor overspeed fault (power reset required)';
25: q_sErrorString := 'TNF [Auto-tuning ] -  Auto-tuning fault (cleared with automatic restart)';
26: q_sErrorString := 'INF1 [Rating error] -  Rating error (power reset required)';
27: q_sErrorString := 'INF2 [PWR Calib.] -  Incompatible control card (power reset required)';
28: q_sErrorString := 'INF3 [Int.serial link] -  Internal coms link fault (power reset required)';
29: q_sErrorString := 'INF4 [Int.Mfg area] -  Internal manu zone fault (power reset required)';
30: q_sErrorString := 'EEF2 [Power Eeprom] -  EEprom power fault (power reset required)';
32: q_sErrorString := 'SCF3 [Ground short circuit] -  Ground short circuit (cleared with automatic restart)';
33: q_sErrorString := 'OPF2 [3out ph loss] -  3 motor phase loss fault (cleared with automatic restart)';
34: q_sErrorString := 'COF [CAN com.] -  Comms fault CANopen (cleared with automatic restart)';
35: q_sErrorString := 'BLF [Brake control] -  Brake control fault (power reset required)';
38: q_sErrorString := 'EPF2 [External fault com.] -  External fault comms (cleared with automatic restart)';
41: q_sErrorString := 'BRF [Brake feedback] -  Brake feedback fault (power reset required)';
42: q_sErrorString := 'SLF2 [PC com.] -  PC coms fault (cleared with automatic restart)';
44: q_sErrorString := 'SSF [Torque/current lim] -  Torque/current limit fault (cleared with automatic restart)';
45: q_sErrorString := 'SLF3 [HMI com.] -  HMI coms fault (cleared with automatic restart)';
49: q_sErrorString := 'PTFL [LI6=PTC probe] -  LI6=PTC failed (cleared with automatic restart)';
50: q_sErrorString := 'OTFL [PTC fault] -  LI6=PTC overheat fault (cleared with automatic restart)';
51: q_sErrorString := 'INF9 [Internal- I measure] -  Internal I measure fault (power reset required)';
52: q_sErrorString := 'INFA [Internal-mains circuit] -  Internal i/p volt circuit flt (power reset required)';
53: q_sErrorString := 'INFB [Internal- th. sensor] -  Internal temperature fault (power reset required)';
54: q_sErrorString := 'TJF [IGBT overheat] -  IGBT overheat fault (cleared with automatic restart)';
55: q_sErrorString := 'SCF4 [IGBT short circuit] -  IGBT short circuit fault (cleared with automatic restart)';
56: q_sErrorString := 'SCF5 [Motor short circuit] -  motor short circuit (cleared with automatic restart)';
58: q_sErrorString := 'FCF1 [Out. contact. stuck] -  Output cont close fault (power reset required)';
59: q_sErrorString := 'FCF2 [Out. contact. open.] -  Output cont open fault (cleared with automatic restart)';
64: q_sErrorString := 'LCF [input contactor] -  input contactor (cleared with automatic restart)';
67: q_sErrorString := 'HDF [IGBT desaturation] -  IGBT desaturation (power reset required)';
68: q_sErrorString := 'INF6 [Internal-option] -  Internal option fault (power reset required)';
69: q_sErrorString := 'INFE [internal- CPU ] -  internal- CPU  (power reset required)';
71: q_sErrorString := 'LFF3 [AI3 4-20mA loss] -  AI3 4-20mA loss (cleared with automatic restart)';
73: q_sErrorString := 'HCF [Cards pairing] -  Cards pairing (cleared with automatic restart)';
76: q_sErrorString := 'DLF [Load fault] -  Dynamic load fault (cleared with automatic restart)';
77: q_sErrorString := 'CFI2 [Bad conf] -  Interrupted config. (cleared with automatic restart)';
99: q_sErrorString := 'CSF [Ch.sw. fault] -  Channel switching fault (cleared with automatic restart)';
100: q_sErrorString := 'ULF [Pr.Underload.Flt] -  Process Underlaod Fault (cleared with automatic restart)';
101: q_sErrorString := 'OLC [Proc.Overload Flt] -  Process Overload Fault (cleared with automatic restart)';
105: q_sErrorString := 'ASF [Angle error] -  Angle error (power reset required)';
107: q_sErrorString := 'SAFF [Safety fault] -  Safety fault (power reset required)';
108: q_sErrorString := 'FBE [FB fault] -  FB fault (cleared with automatic restart)';
109: q_sErrorString := 'FBES [FB stop flt.] -  FB stop fault (cleared with automatic restart)';   
1000: q_sErrorString := 'STATE - STO [Safe Torque Off] - Safety Torque off / Quick stop (cleared with automatic restart)'; 
1001: q_sErrorString := 'STATE - Max user set torque exceeded (cleared with automatic restart)'; 
1002: q_sErrorString := 'STATE - No main supply power (cleared with automatic restart)';
ELSE

q_sErrorString := 'unknown ErrorID' ;	
	
END_CASE

q_sErrorString := Concat(sAuxString, q_sErrorString);
q_sErrorString := Concat(q_sErrorString,' ;');
//q_stState.error := q_wErrorID <>0;
q_stState.error := q_xAlarm;
