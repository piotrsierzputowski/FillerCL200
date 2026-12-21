__METADATA__
{
  "v3Meta": {
    "objectGuid": "8c17803d-6fa9-4a23-a2c7-4e232cc69d8a",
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
PROGRAM worker_ethip_params
(*
	Purpose     : Writes configuration and tuning parameters to Burkert nozzle positioner valves of FL1/FL2 over EtherNet/IP.
	Called from : POU_Tank_Main
*)
VAR
	NumberOfValves	: INT := 32;
	IPArr			: ARRAY [1..4] OF BYTE;
	IPAddress		: TCP_ADDR;
	
	xStartParamsFl2		: BOOL;
	xStartTuningFl2		: BOOL;	
	xStartParamsFl1		: BOOL;
	xStartTuningFl1		: BOOL;	

	idx					: USINT;
	port				: USINT;
	comm_step			: INT;
	WriteArr			: ARRAY [0..999] OF BYTE;	
	RealToBytes			: aByte_as_real;
	WriteInt			: UINT;
	dwInstanceNr		: DWORD;
	dwAttributeNr		: DWORD;
	wDataSize			: WORD;
	
	errorDevice			: INT;
	errorstep			: INT;
	
	WriteEthip				: EipDataExch;
	
	Comm_delay			: TON;
	
	// FIL-61 (from CL100): after the autotune the parameters are written again
	inx					: USINT;
	xTuningDone			: BOOL;
	TON_TuneMinWait		: TON;	// tuning flags (sw.XTune / NVL) need time to come up
	TON_TuneTimeout		: TON;	// tuning not finished -> give up, parameters not written (errorstep 120 / 1120)
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
	
xMBRun_BurkertAll_ConfigFl2:=wMBStr_PositionerAll.14;

IF xMBRun_BurkertAll_ConfigFl2 THEN
	xMBRun_BurkertAll_ConfigFl2:=FALSE;
	wMBStr_PositionerAll.14 := FALSE;
	xStartParamsFl2:=TRUE;
END_IF

(* ###################################################################################################################### *)
	
xMBRun_BurkertAll_TuneFl2:=wMBStr_PositionerAll.13;

IF xMBRun_BurkertAll_TuneFl2 THEN
	xMBRun_BurkertAll_TuneFl2:=FALSE;
	wMBStr_PositionerAll.13 := FALSE;
	xStartTuningFl2:=TRUE;
END_IF

(* ###################################################################################################################### *)
	
xMBRun_BurkertAll_ConfigFl1:=wMBStr_PositionerAll.12;

IF xMBRun_BurkertAll_ConfigFl1 THEN
	xMBRun_BurkertAll_ConfigFl1:=FALSE;
	wMBStr_PositionerAll.12 := FALSE;
	xStartParamsFl1:=TRUE;
END_IF

(* ###################################################################################################################### *)
	
xMBRun_BurkertAll_TuneFl1:=wMBStr_PositionerAll.11;

IF xMBRun_BurkertAll_TuneFl1 THEN
	xMBRun_BurkertAll_TuneFl1:=FALSE;
	wMBStr_PositionerAll.11 := FALSE;
	xStartTuningFl1:=TRUE;
END_IF

Comm_delay(IN:= NOT WriteEthip.i_xExecute, PT:=T#200MS);
TON_TuneMinWait(IN:= (comm_step = 120) OR (comm_step = 1120), PT:= T#5S);
TON_TuneTimeout(IN:= (comm_step = 120) OR (comm_step = 1120), PT:= T#10M);

//Parameter write queue

IPArr:=FL_CPX_1_RemoteAdapter.IpAddress;
IPAddress.A:=IPArr[1];
IPAddress.B:=IPArr[2];
IPAddress.C:=IPArr[3];

IF idx <= 16 THEN
	port:=idx;
ELSE
	port:=idx-16;
END_IF

NumberOfValves:=32;

CASE comm_step OF
	
	0:  IF xStartParamsFl2 THEN
			IPAddress.D:=83; //81, 82, 83, 84
			comm_step := 10;
			idx:=1;
			xStartParamsFl2:=FALSE;
		ELSIF xStartTuningFl2 THEN
			IPAddress.D:=83;
			comm_step := 100;
			idx:=1;
			xStartTuningFl2:=FALSE;		
		ELSIF xStartParamsFl1 THEN
			IPAddress.D:=81; //81, 82, 83, 84
			comm_step := 1010;
			idx:=1;
			xStartParamsFl1:=FALSE;
		ELSIF xStartTuningFl1 THEN
			IPAddress.D:=81;
			comm_step := 1100;
			idx:=1;
			xStartTuningFl1:=FALSE;		
		END_IF
		
			
	10:	//Write Control Deviation - 0,1 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=0.1; //Write Control Deviation - 0,1
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11314;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 15;
		END_IF
		
	15: IF Comm_delay.Q THEN
			comm_step := 20;
		END_IF
			
	20: 	//Write Control Bits - UI32 - 16#0000_0C80 (as in CL100)
	
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		
		WriteArr[1]:=0;
		WriteArr[2]:=0;
		WriteArr[3]:=0;
		WriteArr[4]:=12;
		WriteArr[5]:=128;
		
		dwInstanceNr:=11281;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 25;
		END_IF
		
	25: IF Comm_delay.Q THEN
			comm_step := 30;
		END_IF
			
	30: 	//Write Valve closed orange - 5
		
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=16;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=5;
		
		dwInstanceNr:=8481;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 35;
		END_IF
		
	35: IF Comm_delay.Q THEN
			comm_step := 40;
		END_IF
			
	40: 	//Write Valve middle white - 1
	
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=16;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=1;
		
		dwInstanceNr:=8481;
		dwAttributeNr:=2;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 45;
		END_IF
		
	45: IF Comm_delay.Q THEN
			comm_step := 50;
		END_IF
			
	50: 	//Write Valve opened green - 2
		
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=16;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=2;
		
		dwInstanceNr:=8481;
		dwAttributeNr:=3;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 55;
		END_IF
		
	55: IF Comm_delay.Q THEN
			comm_step := 60;
		END_IF

	60:	//Write Insensitivity range - 0,2 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=0.2; //Insensitivity range - 0,2
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11276;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 65;
		END_IF
		
	65: IF Comm_delay.Q THEN
			comm_step := 70;
		END_IF


	70:	//Write amplification factor - 10 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=10; //amplification factor - 10 (CL100)
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11276;
		dwAttributeNr:=2;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 75;
		END_IF
		
	75: IF Comm_delay.Q THEN
			comm_step := 80;
		END_IF


	80:	//Write amplification factor - 10 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=10; //amplification factor - 10 (CL100)
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11276;
		dwAttributeNr:=3;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 85;
		END_IF
		
	85: IF Comm_delay.Q THEN
			comm_step := 90;
		END_IF

	90: 
		WriteEthip.i_xExecute	:=FALSE;
		
		IF idx >= NumberOfValves THEN
			comm_step := 0;
			idx:=1;
		ELSE
			idx:=idx+1;
			IF idx <= 16 THEN
				IPAddress.D:=83; //82, 83, 84
			ELSIF idx <= 32 THEN
				IPAddress.D:=84; //82, 83, 84
			END_IF
			comm_step := 10;
		END_IF
	
	100: //autotune - 3	
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=3;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=0;
				
		dwInstanceNr:=11273;
		dwAttributeNr:=6;
		wDataSize:=3;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 105;
		END_IF
		
	105: IF Comm_delay.Q THEN
			comm_step := 110;
		END_IF
		

	110: 
		WriteEthip.i_xExecute	:=FALSE;
		
		IF idx >= NumberOfValves THEN
			comm_step := 120;	// FIL-61
			idx:=1;
		ELSE
			idx:=idx+1;
			IF idx <= 16 THEN
				IPAddress.D:=83; //82, 83, 84
			ELSIF idx <= 32 THEN
				IPAddress.D:=84;
			END_IF
			comm_step := 100;
		END_IF

	120: // FIL-61 (from CL100): wait until the autotune of all FL2 valves is finished, then write the parameters again
		xTuningDone:= TRUE;
		FOR inx:= 1 TO INT_TO_USINT(NumberOfValves) DO
			IF machine.vBurkPos[inx].sw.XTune THEN
				xTuningDone:= FALSE;
			END_IF
		END_FOR
		IF TON_TuneMinWait.Q AND xTuningDone THEN
			xStartParamsFl2:= TRUE;
			comm_step := 0;
		ELSIF TON_TuneTimeout.Q THEN
			errorstep:= 120;
			comm_step := 0;
		END_IF
	
	1010:	//Write Control Deviation - 0,1 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=0.1; //Write Control Deviation - 0,1
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11314;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1015;
		END_IF
		
	1015: IF Comm_delay.Q THEN
			comm_step := 1020;
		END_IF
			
	1020: 	//Write Control Bits - UI32 - 16#0000_0C80 (as in CL100)
	
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		
		WriteArr[1]:=0;
		WriteArr[2]:=0;
		WriteArr[3]:=0;
		WriteArr[4]:=12;
		WriteArr[5]:=128;
		
		dwInstanceNr:=11281;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1025;
		END_IF
		
	1025: IF Comm_delay.Q THEN
			comm_step := 1030;
		END_IF
			
	1030: 	//Write Valve closed orange - 5
		
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=16;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=5;
		
		dwInstanceNr:=8481;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1035;
		END_IF
		
	1035: IF Comm_delay.Q THEN
			comm_step := 1040;
		END_IF
			
	1040: 	//Write Valve middle white - 1
	
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=16;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=1;
		
		dwInstanceNr:=8481;
		dwAttributeNr:=2;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1045;
		END_IF
		
	1045: IF Comm_delay.Q THEN
			comm_step := 1050;
		END_IF
			
	1050: 	//Write Valve opened green - 2
		
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=16;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=2;
		
		dwInstanceNr:=8481;
		dwAttributeNr:=3;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1055;
		END_IF
		
	1055: IF Comm_delay.Q THEN
			comm_step := 1060;
		END_IF


	1060:	//Write Insensitivity range - 0,2 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=0.2; //Insensitivity range - 0,2
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11276;
		dwAttributeNr:=1;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1065;
		END_IF
		
	1065: IF Comm_delay.Q THEN
			comm_step := 1070;
		END_IF


	1070:	//Write amplification factor - 10 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=10; //amplification factor - 10 (CL100)
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11276;
		dwAttributeNr:=2;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1075;
		END_IF
		
	1075: IF Comm_delay.Q THEN
			comm_step := 1080;
		END_IF


	1080:	//Write amplification factor - 10 - FL32
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		RealToBytes.rRealValue:=10; //amplification factor - 10 (CL100)
		WriteArr[2]:=RealToBytes.abyte[3];
		WriteArr[3]:=RealToBytes.abyte[2];
		WriteArr[4]:=RealToBytes.abyte[1];
		WriteArr[5]:=RealToBytes.abyte[0];
		
		dwInstanceNr:=11276;
		dwAttributeNr:=3;
		wDataSize:=6;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1085;
		END_IF
		
	1085: IF Comm_delay.Q THEN
			comm_step := 1090;
		END_IF

	1090: 
		WriteEthip.i_xExecute	:=FALSE;
		
		IF idx >= NumberOfValves THEN
			comm_step := 0;
			idx:=1;
		ELSE
			idx:=idx+1;
			IF idx <= 16 THEN
				IPAddress.D:=81; //82, 83, 84
			ELSIF idx <= 32 THEN
				IPAddress.D:=82; //82, 83, 84
			END_IF
			comm_step := 1010;
		END_IF
	
	1100: //autotune - 3	
		WriteArr[0]:=port; 	// Port Number of the CPX-AP IO-Link Master Module, 1..4 First IO-Link Master, 5..8 Second IO-Link Master, ....
		WriteArr[1]:=0;
		WriteArr[2]:=3;
		WriteArr[3]:=0;
		WriteArr[4]:=0;
		WriteArr[5]:=0;
				
		dwInstanceNr:=11273;
		dwAttributeNr:=6;
		wDataSize:=3;
		
		WriteEthip.i_xExecute:=TRUE;
		IF (NOT WriteEthip.q_xbusy AND (WriteEthip.q_xDone (*THEN//*) OR WriteEthip.q_xError)) THEN
			WriteEthip.i_xExecute:=FALSE;
			comm_step := 1105;
		END_IF
		
	1105: IF Comm_delay.Q THEN
			comm_step := 1110;
		END_IF
		

	1110: 
		WriteEthip.i_xExecute	:=FALSE;
		
		IF idx >= NumberOfValves THEN
			comm_step := 1120;	// FIL-61
			idx:=1;
		ELSE
			idx:=idx+1;
			IF idx <= 16 THEN
				IPAddress.D:=81; //82, 83, 84
			ELSIF idx <= 32 THEN
				IPAddress.D:=82;
			END_IF
			comm_step := 1100;
		END_IF

	1120: // FIL-61 (from CL100): wait until the autotune of all FL1 valves is finished, then write the parameters again
		xTuningDone:= NOT ETH_FL1ToFL2_BurkertTuning;	// OR of sw.XTune of all FL1 Burkerts, from FL1 (NVL)
		IF TON_TuneMinWait.Q AND xTuningDone THEN
			xStartParamsFl1:= TRUE;
			comm_step := 0;
		ELSIF TON_TuneTimeout.Q THEN
			errorstep:= 1120;
			comm_step := 0;
		END_IF
	
END_CASE

(* ########################################################################### *)
//Parameter data write

WriteEthip(
			i_adTargetIp:= IPaddress, 
			i_xMsgType:= 0, // 0 : UCMM 
			i_byService:= 16#4C, // Write ISDU (Write or Read) 0x4B - READ/ 0x4C - WRITE
			i_dwClass:= 16#68, // IO-Link Class (A or B)
			i_dwInstance:= dwInstanceNr, //Index
			i_dwAttribute:= dwAttributeNr, //Subindex
			i_abyRequestData:= WriteArr,
			i_wDataSize:= wDataSize);


(* ########################################################################### *)
//Write error handling
IF WriteEthip.q_xError THEN
	errorstep:=comm_step;
	errorDevice:=idx;
	
END_IF

IF comm_step > 0 THEN
	xMB_BurkertConfigurating:=TRUE;
ELSE
	xMB_BurkertConfigurating:=FALSE;
END_IF
