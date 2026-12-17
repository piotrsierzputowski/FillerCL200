__METADATA__
{
  "v3Meta": {
    "objectGuid": "018b41d8-c578-4f9d-858a-25e9f340c8f7",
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
PROGRAM worker_twinUdpTest
(*
	Purpose     : Digital twin link test no. 2 - UDP through the CODESYS SysSocket library
	              (runtime level, bypasses Schneider TcpUdpCommunication which fails in the simulator).
	              PLC binds local port uiLocalPort, every call sends "PLC;<counter>;<TIME ms>"
	              to udiHostIP:uiHostPort, receives the twin's reply (non-blocking) into sLastRx.
	              PC side: tools/twin_test/twin_udp_server.py
	Called from : POU_Medium (Task_Modbus, 100 ms)
	Test only   : xEnable FALSE = socket closed.
*)
VAR
	xEnable				: BOOL:= TRUE;
	udiHostIP			: UDINT:= 16#7F000001;	// 127.0.0.1 (host byte order)
	uiHostPort			: UINT:= 5020;
	uiLocalPort			: UINT:= 5021;

	diStep				: DINT:= 0;
	tonStep				: TON;

	hSock				: RTS_IEC_HANDLE:= RTS_INVALID_HANDLE;
	addrLocal			: SOCKADDRESS;
	addrHost			: SOCKADDRESS;
	addrFrom			: SOCKADDRESS;
	diNonBlock			: DINT:= 1;

	// diagnostics (watch online)
	xSocketOk			: BOOL;
	resCreate			: RTS_IEC_RESULT;	// 0 = OK
	resBind				: RTS_IEC_RESULT;
	resIoctl			: RTS_IEC_RESULT;
	resSend				: RTS_IEC_RESULT;
	resRecv				: RTS_IEC_RESULT;	// non-blocking without data -> error code is normal
	udiTxCnt			: UDINT;		// SendTo calls
	udiTxOkCnt			: UDINT;		// SendTo returned > 0 bytes
	udiRxCnt			: UDINT;		// datagrams received
	diTxLen				: DINT;
	diRxLen				: DINT;

	sTx					: STRING(80);
	rxBuf				: ARRAY[0..255] OF BYTE;
	pRxStr				: POINTER TO STRING(255);
	sLastRx				: STRING(255);	// last datagram from the twin
	i					: INT;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
CASE diStep OF

(* ###################################### *)
0:
xSocketOk:= FALSE;
IF xEnable THEN
	diStep:= 10;
END_IF

(* ###################################### *)
// create UDP socket (AF_INET = 2, SOCK_DGRAM = 2, IPPROTO_UDP = 17)
10:
hSock:= SysSockCreate(2, 2, 17, ADR(resCreate));
IF hSock = RTS_INVALID_HANDLE THEN
	diStep:= 900;
ELSE
	diStep:= 20;
END_IF

(* ###################################### *)
// bind local port, non-blocking mode (FIONBIO = 2)
20:
addrLocal.sin_family:= 2;
addrLocal.sin_port:= SysSockHtons(uiLocalPort);
addrLocal.sin_addr.ulAddr:= 0;		// INADDR_ANY
resBind:= SysSockBind(hSock, ADR(addrLocal), SIZEOF(addrLocal));
diNonBlock:= 1;
SysSockIoctl(hSock, 2, ADR(diNonBlock), ADR(resIoctl));

addrHost.sin_family:= 2;
addrHost.sin_port:= SysSockHtons(uiHostPort);
addrHost.sin_addr.ulAddr:= SysSockHtonl(udiHostIP);

IF resBind = 0 THEN
	xSocketOk:= TRUE;
	diStep:= 100;
ELSE
	diStep:= 900;
END_IF

(* ###################################### *)
// send each call, read everything that arrived
100:
IF NOT xEnable THEN
	diStep:= 900;
ELSE
	// PLC -> twin
	udiTxCnt:= udiTxCnt + 1;
	sTx:= CONCAT('PLC;', UDINT_TO_STRING(udiTxCnt));
	sTx:= CONCAT(sTx, ';');
	sTx:= CONCAT(sTx, UDINT_TO_STRING(TIME_TO_UDINT(TIME())));
	diTxLen:= SysSockSendTo(hSock, ADR(sTx), LEN(sTx), 0, ADR(addrHost), SIZEOF(addrHost), ADR(resSend));
	IF diTxLen > 0 THEN
		udiTxOkCnt:= udiTxOkCnt + 1;
	END_IF

	// twin -> PLC (max 10 datagrams per call)
	FOR i:= 1 TO 10 DO
		FOR diRxLen:= 0 TO 255 DO
			rxBuf[diRxLen]:= 0;
		END_FOR
		diRxLen:= SysSockRecvFrom(hSock, ADR(rxBuf), 255, 0, ADR(addrFrom), SIZEOF(addrFrom), ADR(resRecv));
		IF diRxLen <= 0 THEN
			EXIT;
		END_IF
		pRxStr:= ADR(rxBuf);
		sLastRx:= pRxStr^;
		udiRxCnt:= udiRxCnt + 1;
	END_FOR
END_IF

(* ###################################### *)
// close, wait 2 s, retry
900:
xSocketOk:= FALSE;
IF hSock <> RTS_INVALID_HANDLE THEN
	SysSockClose(hSock);
	hSock:= RTS_INVALID_HANDLE;
END_IF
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
