__METADATA__
{
  "v3Meta": {
    "objectGuid": "90008685-450a-46a4-ba3c-80f6c0ef1d6a",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF HMI_OK AND HMI_push THEN
	
	FOR idx:=Y_Drive TO CPX_3 DO
		IF G_Alarm_Array[idx].toSend AND G_Alarm_Array[idx].sendDelay.Q THEN
			HMI_dataStr := G_Alarm_Array[idx].details;
			HMI_dataLen := len(HMI_dataStr);
			HMI_data := String_TO_ArrayOfByte(HMI_dataStr, TRUE);
			HMI.Send(ADR(HMI_data), HMI_dataLen);
			G_Alarm_Array[idx].toSend:=FALSE;
		END_IF
	END_FOR	

	FOR idx:=PSE_Centr_L TO PSE_Centr_Verif DO
		IF G_Alarm_Array[idx].toSend AND G_Alarm_Array[idx].sendDelay.Q THEN
			HMI_dataStr := G_Alarm_Array[idx].details;
			HMI_dataLen := len(HMI_dataStr);
			HMI_data := String_TO_ArrayOfByte(HMI_dataStr, TRUE);
			HMI.Send(ADR(HMI_data), HMI_dataLen);
			G_Alarm_Array[idx].toSend:=FALSE;
		END_IF
	END_FOR	

END_IF


//TCP communication delay 
fb_TON_TCP_CommDelay(IN := TRUE, PT := T#10S);

// HMI send 
CASE HMI_process OF
	0:
		HMI_OK := FALSE; 
		IF fb_TON_TCP_CommDelay.Q THEN
			HMI_process:= 10;
		END_IF
		
	10:
		HMI_TON_WaitForConnect(IN:= FALSE, PT:= , Q=> , ET=> );
		IF (NOT HMI_TON_WaitForConnect.Q) THEN
			HMI_process:= 20;
		END_IF
	20:
		HMI.Connect(HMI_IP, HMI_port);
		HMI_process:= 30; 
			
	30:
		HMI.Connect(HMI_IP, HMI_port);
		HMI_TON_WaitForConnect(IN:= TRUE, PT:= T#10S, Q=> , ET=> );
		IF HMI.State = TCPUDP.ET_STATE.Connected THEN
			HMI_OK:= TRUE;
			HMI_process:= 40;			
		ELSIF HMI_TON_WaitForConnect.Q THEN
			HMI_OK:= FALSE;
			HMI_process:= 1000;	
		END_IF
	40:
		HMI_rcvTxt := '';
		HMI_process := 100;
	100:
		IF (HMI.BytesAvailableToRead > 0) THEN
			HMI_rcvCnt := 0;
			HMI_process := 110;
		ELSIF HMI.State = TCPUDP.ET_STATE.Idle THEN
			HMI_process := 1000;
		ELSIF  HMI.State = TCPUDP.ET_STATE.Shutdown THEN
			HMI_process := 1000;	
		END_IF
	110:
		HMI_rcvCnt := HMI.BytesAvailableToRead; 
		HMI.Receive(ADR (HMI_udpRxBuff),HMI.BytesAvailableToRead, HMI_rcvCnt);		
		FOR HMI_i:=1 TO 255 BY 1 DO HMI_udpRxBuff[HMI_i]:= 0; END_FOR	
					
		HMI_ready := TRUE;	
		HMI_process:= 120;	
	120:
		HMI.ResetByteCounters();
		HMI_process:= 130;
	130:
		HMI.Close ();
		HMI_process:= 140;
	140:
		HMI_process:= 10;	
	400:
		HMI_process:= 10;
	1000:
		HMI.Close();
		HMI_process:= 1010;
	1010:
		HMI.ResetResult();
		HMI_process:= 0;
		
END_CASE
HMI_Ready := FALSE;
