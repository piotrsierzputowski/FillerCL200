__METADATA__
{
  "v3Meta": {
    "objectGuid": "494eddc3-5271-4a3f-8b96-112075b16a1c",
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
PROGRAM MB_SendAlarm
(*
	Purpose     : Builds the active alarm array and sends alarm texts over TCP to the HMI and PDP panels.
	Called from : POU_Slow
*)
VAR_INPUT
	enable			: BOOL;
END_VAR
VAR_IN_OUT
END_VAR
VAR_OUTPUT
END_VAR
VAR
	distep_tcp_connect	: DINT:= 0;
	
	TON_WaitForConnect	: TON;
	HMI					: TCPUDP.FB_TCPClient;	
	HMI_PDP					: TCPUDP.FB_TCPClient;	
		
	HMI_rcvTxt			: STRING;
	HMI_rcvCnt			: UDINT;
	HMI_rcvCnt_PDP		: UDINT;
	HMI_udpRxBuff		: ARRAY[1..255] OF BYTE;
	HMI_udpRxBuff_PDP		: ARRAY[1..255] OF BYTE;
	HMI_i 				: INT;
	
	xStartSend			: BOOL;
	distep_tcp_send		: DINT:= 0;
	HMI_data 			: ARRAY[1..255] OF BYTE;
	HMI_data_PDP 			: ARRAY[1..255] OF BYTE;
	HMI_dataStr			: STRING(255);
	HMI_dataStr_PDP			: STRING(255);
	HMI_dataLen			: UDINT:= 255;
	HMI_dataLen_PDP			: UDINT:= 255;
	
	udi_textID			: UDINT;
	str_text			: STRING(255);
	w_code				: WORD;
	
	tcp_en				: BOOL;
	TON_enable			: TON;
	
	xAlarmState 		: BOOL;
	inx					: INT;
	
	/////////////////
	udiIndex					: UDINT := 0;
	
	HMI_OK		: BOOL := FALSE;
	HMI_OK_PDP		: BOOL := FALSE;
	HMI_process		: DINT;	
	HMI_process_PDP		: DINT;	
	HMI_rcvCode		: STRING;
	HMI_arrBufSend	: ARRAY[1..255] OF BYTE;
	HMI_arrBufRcv	: ARRAY[1..255] OF BYTE;
	HMI_testRcv		: UDINT;
	HMI_test		: UDINT;
	HMI_testSend	: STRING;
	HMI_QR_testSend		: UDINT;
	HMI_TON_WaitForConnect	: TON;
	HMI_TON_WaitForConnect_PDP	: TON;
	HMI_rcvTxt_Len		: INT;
	HMI_send			: BOOL;	
	HMI_conActive		: INT;
	HMI_rejectedCounter	: UDINT;
	HMI_acceptCounter	: UDINT;
	HMI_conOK			: BOOL;
	HMI_IP			: 	STRING(80) := '172.16.141.251';
	HMI_IP_PDP			: 	STRING(80) := '172.16.141.215';
	HMI_subNetMask	:	STRING(80) := '255.255.255.255';
	HMI_countOK		:	INT:=	16;
	HMI_port		:	UINT:=	2002;	
	HMI_ready		: BOOL;	
	HMI_udpCnt		: UINT;	
	HMI_TON_WaitToSend	: TON;	
	HMI_push	: BOOL := TRUE;	
	HMI_wait	: BOOL := FALSE;		
	HMI_TON_Resend	: TON;	
	HMI_bool	: TON;	
	idx			: INT;
	
	mb_bitDelay					: BOOL;			
	mb_bitDelayTimer			: TON;		
	mb_bitDiag					: BOOL;
	mb_bitDiagClear				: BOOL;	
	mb_bitDiagNumber			: UDINT;		
	mb_bitClearIter				: UDINT;
	mb_bitClearTmp1				: WORD;
	mb_bitClearTmp2				: UDINT;
	mb_globalTemp				: BOOL;
	
	fb_TON_TCP_CommDelay		: TON;
	
	fb_TON_TCP_CommDelay_PDP	: TON;

END_VAR
__IMPLEMENTATION__
HMI_IP:= machine.lineConfig.hmi_ip;
HMI_IP_PDP:= machine.lineConfig.hmi_pdp_ip;

write_alarms_array();
// text only after the HMI has read the alarm register
FOR idx:=0 TO G_AlarmDetailsMax DO
	G_Alarm_Array[idx].sendDelay(IN:= G_Alarm_Array[idx].toSend, PT:= T#500MS);
END_FOR
tcp_connect ();
tcp_connect_hmi_pdp();
