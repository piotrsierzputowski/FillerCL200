__METADATA__
{
  "v3Meta": {
    "objectGuid": "6a7213ee-4ac1-4177-89a3-bbbfc3b5dace",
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
FUNCTION_BLOCK FB_TCP_PRINTF
VAR_INPUT
	enable				: BOOL;
	param				: TCP_PRINTF_PARAM;
END_VAR
VAR_IN_OUT
	nozzleDosing		: ARRAY[1..MAX_NR_NOZZLES] OF PLC_NOZZLE_DOSING;	
END_VAR
VAR_OUTPUT
	state				: TCP_PRINTF_STATE;
END_VAR

VAR
	host_tcp			: TCPUDP.FB_TCPClient;		
	distep_Printf					: DINT:= 0;
	
	TON_WaitForConnect				: TON;
	TON_WaitForConnectCam			: TON;
	timeoutConnect					: TIME;	
	
	udi_TestRcv						: UDINT;
	udpRxBuff						: ARRAY[1..255] OF BYTE;
	
	
	host_data 				: ARRAY[1..255] OF BYTE;
	host_dataStr			: STRING(255);
	host_dataLen			: UDINT:= 255;
	
	xStartStat				: BOOL;
	idx						: INT;
	wsRec					: STRING;
	
END_VAR

__IMPLEMENTATION__
(* ############################################################################################################################## *)
handleConnecting ();

nozzleStatistic ();
(* ############################################################################################################################## *)
