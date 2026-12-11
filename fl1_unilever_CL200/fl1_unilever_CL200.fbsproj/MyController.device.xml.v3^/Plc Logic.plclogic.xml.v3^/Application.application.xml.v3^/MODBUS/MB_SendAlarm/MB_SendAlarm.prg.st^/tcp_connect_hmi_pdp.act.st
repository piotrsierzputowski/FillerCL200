__METADATA__
{
  "v3Meta": {
    "objectGuid": "d316d416-4b13-466c-b872-37717fd004e6",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF HMI_OK_PDP AND HMI_push THEN
	
	FOR idx:=R1 TO ATV_R3R4 DO
		IF G_Alarm_Array[idx].toSend THEN
			HMI_dataStr_PDP := G_Alarm_Array[idx].details;
			HMI_dataLen_PDP := len(HMI_dataStr_PDP);
			HMI_data_PDP := String_TO_ArrayOfByte(HMI_dataStr_PDP, TRUE);
			HMI_PDP.Send(ADR(HMI_data_PDP), HMI_dataLen_PDP);
			G_Alarm_Array[idx].toSend:=FALSE;
		END_IF
		//HMI_dataStr:='';
		//HMI_data := String_TO_ArrayOfByte(HMI_dataStr, TRUE);
	END_FOR	

END_IF


//TCP communication delay 
fb_TON_TCP_CommDelay_PDP(IN := TRUE, PT := T#10S);

// HMI send 
CASE HMI_process_PDP OF
	0:
		HMI_OK_PDP := FALSE; 
		IF fb_TON_TCP_CommDelay_PDP.Q THEN
			HMI_process_PDP:= 10;
		END_IF
		
	10:
		HMI_TON_WaitForConnect_PDP(IN:= FALSE, PT:= , Q=> , ET=> );
		IF (NOT HMI_TON_WaitForConnect_PDP.Q) THEN
			HMI_process_PDP:= 20;
		END_IF
	20:
		HMI_PDP.Connect(HMI_IP_PDP, HMI_port);
		HMI_process_PDP:= 30; 
			
	30:
		HMI_PDP.Connect(HMI_IP, HMI_port);
		HMI_TON_WaitForConnect_PDP(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
		IF HMI_PDP.State = TCPUDP.ET_STATE.Connected THEN
			HMI_OK_PDP:= TRUE;
			HMI_process_PDP:= 40;			
		ELSIF HMI_TON_WaitForConnect_PDP.Q THEN
			HMI_OK_PDP:= FALSE;
			HMI_process_PDP:= 1000;	
		END_IF
	40:
		HMI_rcvTxt := '';
		HMI_process_PDP := 100;
	100:
		IF (HMI_PDP.BytesAvailableToRead > 0) THEN
			HMI_rcvCnt := 0;
			HMI_process_PDP := 110;
		ELSIF HMI_PDP.State = TCPUDP.ET_STATE.Idle THEN
			HMI_process_PDP := 1000;
		ELSIF  HMI_PDP.State = TCPUDP.ET_STATE.Shutdown THEN
			HMI_process_PDP := 1000;	
		END_IF
	110:
		HMI_rcvCnt := HMI_PDP.BytesAvailableToRead; 
		HMI_PDP.Receive(ADR (HMI_udpRxBuff_PDP),HMI_PDP.BytesAvailableToRead, HMI_rcvCnt);		
		FOR HMI_i:=1 TO 255 BY 1 DO HMI_udpRxBuff[HMI_i]:= 0; END_FOR	
					
		HMI_ready := TRUE;	
		HMI_process_PDP:= 120;	
	120:
		HMI_PDP.ResetByteCounters();
		HMI_process_PDP:= 130;
	130:
		HMI_PDP.Close ();
		HMI_process_PDP:= 140;
	140:
		HMI_process_PDP:= 10;	
	400:
		HMI_process_PDP:= 10;
	1000:
		HMI_PDP.Close();
		HMI_process_PDP:= 1010;
	1010:
		HMI_PDP.ResetResult();
		HMI_process_PDP:= 0;
		
END_CASE
HMI_Ready := FALSE;
