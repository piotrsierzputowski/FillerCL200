__METADATA__
{
  "v3Meta": {
    "objectGuid": "9a53f6f2-8242-4949-a83b-f4c132807135",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD handleConnecting
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################## *)
timeoutConnect:= REAL_TO_TIME (param.timoutConnect * 1000);

(* ############################################################################################################################## *)
(* ####################################################################### *)
(* ####################################################################### *)
CASE distep_Printf OF

(* ####################################################################### *)
(* ###################################### *)
0:
state.connected:= FALSE;
distep_Printf:= 10;

(* ###################################### *)
10:
host_tcp.Close ();
IF enable THEN
	TON_WaitForConnect(IN:= FALSE, PT:= , Q=> , ET=> );
	IF (NOT TON_WaitForConnect.Q) THEN
		distep_Printf:= 20;
	END_IF
ELSE
	distep_Printf:= 0;
END_IF

(* ###################################### *)
20:
host_tcp.ResetResult();
host_tcp.Connect(param.hostIP, param.hostPort);
distep_Printf:= 25;

(* ###################################### *)
25:
TON_WaitForConnectCam(IN:= FALSE, PT:= timeoutConnect, Q=> , ET=> );
IF NOT TON_WaitForConnectCam.Q THEN
	distep_Printf:= 30;
END_IF

(* ###################################### *)
30:
TON_WaitForConnectCam(IN:= TRUE, PT:= timeoutConnect, Q=> , ET=> );
IF (host_tcp.State = TCPUDP.ET_State.Connected) THEN
	state.connected:= TRUE;
	state.outReady:= TRUE;
	distep_Printf:= 40;
ELSIF TON_WaitForConnectCam.Q THEN
	state.connected:= FALSE;
	state.outReady:= FALSE;
	distep_Printf:= 1000;	
END_IF

(* ###################################### *)
40:
TON_WaitForConnectCam(IN:= FALSE, PT:= T#15S, Q=> , ET=> );
IF NOT TON_WaitForConnectCam.Q THEN
	distep_Printf:= 50;
END_IF

(* ###################################### *)
50:
TON_WaitForConnectCam(IN:= TRUE, PT:= T#15S, Q=> , ET=> );
IF TON_WaitForConnectCam.Q THEN
	distep_Printf:= 100;
END_IF

(* ####################################################################### *)
(* ###################################### *)
100:
IF (host_tcp.BytesAvailableToRead > 0) THEN
	udi_TestRcv:= 0;
	distep_Printf:= 110;			
ELSIF host_tcp.Result <> TCPUDP.ET_Result.Ok THEN
	host_tcp.ResetResult();
	distep_Printf:= 1000;				
ELSIF host_tcp.State = TCPUDP.ET_STATE.Idle THEN
	distep_Printf:= 1000;
ELSIF host_tcp.State = TCPUDP.ET_STATE.Shutdown THEN
	distep_Printf:= 1000;
ELSIF (NOT enable) THEN
	distep_Printf:= 1000;	
END_IF

(* ###################################### *)
110:
host_tcp.Receive(ADR (udpRxBuff),host_tcp.BytesAvailableToRead, udi_TestRcv);
distep_Printf:= 120;	

(* ###################################### *)
120:
host_tcp.ResetByteCounters();
distep_Printf:= 130;

(* ###################################### *)
130:
distep_Printf:= 100;


(* ###################################### *)
1000:
host_tcp.Shutdown ();
host_tcp.Close();			
distep_Printf:= 1005;

(* ###################################### *)
1005:			
TON_WaitForConnectCam(IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF NOT TON_WaitForConnectCam.Q THEN	
	distep_Printf:= 1010;
END_IF

(* ###################################### *)
1010:
TON_WaitForConnectCam(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_WaitForConnectCam.Q THEN	
	distep_Printf:= 0;	
END_IF



END_CASE
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)
