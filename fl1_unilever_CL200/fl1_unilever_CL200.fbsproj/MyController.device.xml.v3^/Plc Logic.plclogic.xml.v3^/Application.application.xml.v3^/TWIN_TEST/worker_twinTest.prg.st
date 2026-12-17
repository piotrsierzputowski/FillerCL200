__METADATA__
{
  "v3Meta": {
    "objectGuid": "b7cb553b-62cf-440f-9c1d-7f951c68672a",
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
PROGRAM worker_twinTest
(*
	Purpose     : Digital twin link test - checks whether the PLC (also the Machine Expert simulator)
	              can open a TCP connection to a program on the PC.
	              PLC = TCP client, PC = server (tools/twin_test/twin_tcp_server.py).
	              Every call sends a line "PLC;<counter>;<TIME ms>", receives the twin's reply into sLastRx.
	Called from : POU_Medium (Task_Modbus, 100 ms)
	Test only   : xEnable FALSE = no communication.
*)
VAR
	xEnable				: BOOL:= FALSE;	// test 1 (TcpUdpCommunication) - Failed in the simulator
	sHostIP				: STRING:= '127.0.0.1';
	uiHostPort			: UINT:= 5020;

	tcp					: TCPUDP.FB_TCPClient;
	diStep				: DINT:= 0;
	tonStep				: TON;

	// state / diagnostics (watch online)
	xConnected			: BOOL;
	udiConnectCnt		: UDINT;		// successful connections
	udiConnectFailCnt	: UDINT;		// connection timeouts
	eLastResult			: TCPUDP.ET_Result;
	udiTxCnt			: UDINT;		// lines sent
	udiRxCnt			: UDINT;		// receives
	udiRxBytes			: UDINT;		// bytes received in total

	sTx					: STRING(80);
	udiTxLen			: UDINT;		// VAR_IN_OUT of Send (fill level)
	rxBuf				: ARRAY[0..255] OF BYTE;
	pRxStr				: POINTER TO STRING(255);
	udiRxLen			: UDINT;
	sLastRx				: STRING(255);	// last packet from the twin
	i					: INT;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
CASE diStep OF

(* ###################################### *)
0:
xConnected:= FALSE;
tcp.Close();
tonStep(IN:= FALSE);
IF xEnable THEN
	diStep:= 10;
END_IF

(* ###################################### *)
10:
tcp.ResetResult();
tcp.Connect(sHostIP, uiHostPort);
tonStep(IN:= FALSE);
diStep:= 20;

(* ###################################### *)
20:
tonStep(IN:= TRUE, PT:= T#3S);
IF tcp.State = TCPUDP.ET_State.Connected THEN
	xConnected:= TRUE;
	udiConnectCnt:= udiConnectCnt + 1;
	diStep:= 100;
ELSIF tonStep.Q THEN
	udiConnectFailCnt:= udiConnectFailCnt + 1;
	eLastResult:= tcp.Result;
	diStep:= 900;
END_IF

(* ###################################### *)
// connected: send each call, receive whatever arrived
100:
IF NOT xEnable THEN
	diStep:= 900;
ELSIF tcp.Result <> TCPUDP.ET_Result.Ok THEN
	eLastResult:= tcp.Result;
	tcp.ResetResult();
	diStep:= 900;
ELSIF (tcp.State = TCPUDP.ET_State.Idle) OR (tcp.State = TCPUDP.ET_State.Shutdown) THEN
	diStep:= 900;
ELSE
	// PLC -> twin
	udiTxCnt:= udiTxCnt + 1;
	sTx:= CONCAT('PLC;', UDINT_TO_STRING(udiTxCnt));
	sTx:= CONCAT(sTx, ';');
	sTx:= CONCAT(sTx, UDINT_TO_STRING(TIME_TO_UDINT(TIME())));
	sTx:= CONCAT(sTx, '$N');
	udiTxLen:= INT_TO_UDINT(LEN(sTx));
	tcp.Send(ADR(sTx), udiTxLen);

	// twin -> PLC
	IF tcp.BytesAvailableToRead > 0 THEN
		FOR i:= 0 TO 255 DO
			rxBuf[i]:= 0;
		END_FOR
		tcp.Receive(ADR(rxBuf), MIN(tcp.BytesAvailableToRead, 255), udiRxLen);
		tcp.ResetByteCounters();
		pRxStr:= ADR(rxBuf);
		sLastRx:= pRxStr^;
		udiRxCnt:= udiRxCnt + 1;
		udiRxBytes:= udiRxBytes + udiRxLen;
	END_IF
END_IF

(* ###################################### *)
// disconnect, wait 2 s, retry
900:
xConnected:= FALSE;
tcp.Shutdown();
tcp.Close();
tonStep(IN:= FALSE);
diStep:= 910;

910:
tonStep(IN:= TRUE, PT:= T#2S);
IF tonStep.Q THEN
	tonStep(IN:= FALSE);
	diStep:= 0;
END_IF

END_CASE
(* ############################################################################################################## *)
