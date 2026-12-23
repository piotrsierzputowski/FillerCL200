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
	Purpose     : Writes configuration and tuning parameters to Burkert nozzle positioner valves of this filler over EtherNet/IP.
	Called from : POU_Tank_Main
*)
VAR
	NumberOfValves	: INT := 32;
	IPArr			: ARRAY [1..4] OF BYTE;
	IPAddress		: TCP_ADDR;
	
	xStartParams		: BOOL;
	xStartTuning		: BOOL;	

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
	TON_TuneMinWait		: TON;	// tuning flags (sw.XTune) need time to come up
	TON_TuneTimeout		: TON;	// tuning not finished -> give up, parameters not written (errorstep 120)
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
	
xMBRun_BurkertAll_Config:=wMBStr_PositionerAll.14;

// FIL-30a: started only when this filler is not producing, otherwise the command is only cleared
IF xMBRun_BurkertAll_Config THEN
	xMBRun_BurkertAll_Config:=FALSE;
	wMBStr_PositionerAll.14 := FALSE;
	IF NOT machine.state.active THEN
		xStartParams:=TRUE;
	END_IF
END_IF

(* ###################################################################################################################### *)
	
xMBRun_BurkertAll_Tune:=wMBStr_PositionerAll.13;

IF xMBRun_BurkertAll_Tune THEN
	xMBRun_BurkertAll_Tune:=FALSE;
	wMBStr_PositionerAll.13 := FALSE;
	IF NOT machine.state.active THEN
		xStartTuning:=TRUE;
	END_IF
END_IF

Comm_delay(IN:= NOT WriteEthip.i_xExecute, PT:=T#200MS);
TON_TuneMinWait(IN:= (comm_step = 120), PT:= T#5S);
TON_TuneTimeout(IN:= (comm_step = 120), PT:= T#10M);

//Parameter write queue

// own CPX modules: FL_CPX_1 = Burkert 1-16, FL_CPX_2 = Burkert 17-32
IF idx <= 16 THEN
	port:=idx;
	IPArr:=FL_CPX_1_RemoteAdapter.IpAddress;
ELSE
	port:=idx-16;
	IPArr:=FL_CPX_2_RemoteAdapter.IpAddress;
END_IF
IPAddress.A:=IPArr[1];
IPAddress.B:=IPArr[2];
IPAddress.C:=IPArr[3];
IPAddress.D:=IPArr[4];

NumberOfValves:=32;

CASE comm_step OF
	
	0:  IF xStartParams THEN
			comm_step := 10;
			idx:=1;
			xStartParams:=FALSE;
		ELSIF xStartTuning THEN
			comm_step := 100;
			idx:=1;
			xStartTuning:=FALSE;		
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
			comm_step := 100;
		END_IF

	120: // FIL-61 (from CL100): wait until the autotune of all valves is finished, then write the parameters again
		xTuningDone:= TRUE;
		FOR inx:= 1 TO INT_TO_USINT(NumberOfValves) DO
			IF machine.vBurkPos[inx].sw.XTune THEN
				xTuningDone:= FALSE;
			END_IF
		END_FOR
		IF TON_TuneMinWait.Q AND xTuningDone THEN
			xStartParams:= TRUE;
			comm_step := 0;
		ELSIF TON_TuneTimeout.Q THEN
			errorstep:= 120;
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
