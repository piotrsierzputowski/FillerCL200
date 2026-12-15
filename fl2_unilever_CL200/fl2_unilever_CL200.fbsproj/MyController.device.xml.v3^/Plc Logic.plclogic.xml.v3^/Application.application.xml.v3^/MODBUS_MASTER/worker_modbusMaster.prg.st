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
(*
	Purpose     : Copies the 32 nozzle outputs to Modbus status words and handles the CPU communication error clear.
	Task        : Task_Modbus (cyclic)
*)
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
xMBStr_Clr_CPUCommErr:=wMBStr_Production.13;
IF xMBStr_Clr_CPUCommErr THEN
	xMBStr_Clr_CPUCommErr:=FALSE;
	xMB_NoCommWithCPU:=FALSE;
	wMBStr_Production.13 := FALSE;
END_IF

wMBDos_NozzleOut01_16.0 := machine.io.out.Nozzle[1];
wMBDos_NozzleOut01_16.1 := machine.io.out.Nozzle[2];
wMBDos_NozzleOut01_16.2 := machine.io.out.Nozzle[3];
wMBDos_NozzleOut01_16.3 := machine.io.out.Nozzle[4];
wMBDos_NozzleOut01_16.4 := machine.io.out.Nozzle[5];
wMBDos_NozzleOut01_16.5 := machine.io.out.Nozzle[6];
wMBDos_NozzleOut01_16.6 := machine.io.out.Nozzle[7];
wMBDos_NozzleOut01_16.7 := machine.io.out.Nozzle[8];
wMBDos_NozzleOut01_16.8 := machine.io.out.Nozzle[9];
wMBDos_NozzleOut01_16.9 := machine.io.out.Nozzle[10];
wMBDos_NozzleOut01_16.10 := machine.io.out.Nozzle[11];
wMBDos_NozzleOut01_16.11 := machine.io.out.Nozzle[12];
wMBDos_NozzleOut01_16.12 := machine.io.out.Nozzle[13];
wMBDos_NozzleOut01_16.13 := machine.io.out.Nozzle[14];
wMBDos_NozzleOut01_16.14 := machine.io.out.Nozzle[15];
wMBDos_NozzleOut01_16.15 := machine.io.out.Nozzle[16];
wMBDos_NozzleOut17_32.0 := machine.io.out.Nozzle[17];
wMBDos_NozzleOut17_32.1 := machine.io.out.Nozzle[18];
wMBDos_NozzleOut17_32.2 := machine.io.out.Nozzle[19];
wMBDos_NozzleOut17_32.3 := machine.io.out.Nozzle[20];
wMBDos_NozzleOut17_32.4 := machine.io.out.Nozzle[21];
wMBDos_NozzleOut17_32.5 := machine.io.out.Nozzle[22];
wMBDos_NozzleOut17_32.6 := machine.io.out.Nozzle[23];
wMBDos_NozzleOut17_32.7 := machine.io.out.Nozzle[24];
wMBDos_NozzleOut17_32.8 := machine.io.out.Nozzle[25];
wMBDos_NozzleOut17_32.9 := machine.io.out.Nozzle[26];
wMBDos_NozzleOut17_32.10 := machine.io.out.Nozzle[27];
wMBDos_NozzleOut17_32.11 := machine.io.out.Nozzle[28];
wMBDos_NozzleOut17_32.12 := machine.io.out.Nozzle[29];
wMBDos_NozzleOut17_32.13 := machine.io.out.Nozzle[30];
wMBDos_NozzleOut17_32.14 := machine.io.out.Nozzle[31];
wMBDos_NozzleOut17_32.15 := machine.io.out.Nozzle[32];
xMB_NoCommWithCPU:=FALSE;



