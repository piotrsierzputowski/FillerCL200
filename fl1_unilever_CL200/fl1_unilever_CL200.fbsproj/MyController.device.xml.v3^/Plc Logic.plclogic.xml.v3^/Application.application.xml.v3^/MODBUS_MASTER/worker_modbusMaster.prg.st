__METADATA__
{
  "v3Meta": {
    "objectGuid": "6ecdba9c-fadb-4505-8d00-999f65470027",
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
PROGRAM worker_modbusMaster
VAR
	statusesCPU1 : 		ARRAY [0..49] OF WORD;
	controlsCPU1 : 		ARRAY [0..49] OF WORD;
	parametersCPU1 : 	ARRAY [0..99] OF WORD;
	
	statusesCPU2 : 		ARRAY [0..49] OF WORD;
	controlsCPU2 : 		ARRAY [0..49] OF WORD;
	parametersCPU2 : 	ARRAY [0..99] OF WORD;
	
	statusesCPU3 : 		ARRAY [0..49] OF WORD;
	controlsCPU3 : 		ARRAY [0..49] OF WORD;
	parametersCPU3 : 	ARRAY [0..99] OF WORD;
	TMP_PAR1	:	WORD;
	x: INT;
	ix: INT;

	
	RTRIG_Awaria	:R_TRIG;
	
	WDW_NS1 	:WORD_AS_DWORD;
	WDW_NS2 	:WORD_AS_DWORD;
	WDW_NS3 	:WORD_AS_DWORD;
	WDW_NS4 	:WORD_AS_DWORD;
	WDW_NS5 	:WORD_AS_DWORD;
	WDW_NS6 	:WORD_AS_DWORD;
	WDW_NS7 	:WORD_AS_DWORD;
	WDW_NS8 	:WORD_AS_DWORD;
	WDW_NS9 	:WORD_AS_DWORD;
	WDW_NS10 	:WORD_AS_DWORD;
	WDW_NS11 	:WORD_AS_DWORD;
	WDW_NS12 	:WORD_AS_DWORD;
	WDW_NS13 	:WORD_AS_DWORD;
	WDW_NS14 	:WORD_AS_DWORD;
	WDW_NS15 	:WORD_AS_DWORD;
	WDW_NS16 	:WORD_AS_DWORD;
	xModbusMasterClrErr	:BOOL;
	xModubsErrorDelay: BOOL;
	TON_MBErr: TON;
END_VAR
__IMPLEMENTATION__
xMBStr_Clr_CPUCommErr:=R40051.13;
IF xMBStr_Clr_CPUCommErr THEN
	xMBStr_Clr_CPUCommErr:=FALSE;
	xMB_NoCommWithCPU:=FALSE;
	//fillerMachine.modbusMaster.clearError();
	R40051:= R40051 AND ( 2#1101_1111_1111_1111);
END_IF

R46009.0 := xOut_Nozzle[1];
R46009.1 := xOut_Nozzle[2];
R46009.2 := xOut_Nozzle[3];
R46009.3 := xOut_Nozzle[4];
R46009.4 := xOut_Nozzle[5];
R46009.5 := xOut_Nozzle[6];
R46009.6 := xOut_Nozzle[7];
R46009.7 := xOut_Nozzle[8];
R46009.8 := xOut_Nozzle[9];
R46009.9 := xOut_Nozzle[10];
R46009.10 := xOut_Nozzle[11];
R46009.11 := xOut_Nozzle[12];
R46009.12 := xOut_Nozzle[13];
R46009.13 := xOut_Nozzle[14];
R46009.14 := xOut_Nozzle[15];
R46009.15 := xOut_Nozzle[16];
R46010.0 := xOut_Nozzle[17];
R46010.1 := xOut_Nozzle[18];
R46010.2 := xOut_Nozzle[19];
R46010.3 := xOut_Nozzle[20];
R46010.4 := xOut_Nozzle[21];
R46010.5 := xOut_Nozzle[22];
R46010.6 := xOut_Nozzle[23];
R46010.7 := xOut_Nozzle[24];
R46010.8 := xOut_Nozzle[25];
R46010.9 := xOut_Nozzle[26];
R46010.10 := xOut_Nozzle[27];
R46010.11 := xOut_Nozzle[28];
R46010.12 := xOut_Nozzle[29];
R46010.13 := xOut_Nozzle[30];
R46010.14 := xOut_Nozzle[31];
R46010.15 := xOut_Nozzle[32];
xMB_NoCommWithCPU:=FALSE;



