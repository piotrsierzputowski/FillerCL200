__METADATA__
{
  "v3Meta": {
    "objectGuid": "14b849a0-19b5-464e-b6d5-e5dabcfe364c",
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
CASE distep_Cam OF

(* ####################################################################### *)
(* ###################################### *)
0:
ui_previousCameraProgram:= -1;
state.connected:= FALSE;
distep_Cam:= 10;

(* ###################################### *)
10:
camTCP.Close ();
state.outReady:= FALSE;
IF enable AND xEnableProgChange THEN
	TON_WaitForConnect(IN:= FALSE, PT:= , Q=> , ET=> );
	IF (NOT TON_WaitForConnect.Q) THEN
		distep_Cam:= 20;
	END_IF
ELSE
	distep_Cam:= 0;
END_IF

(* ###################################### *)
20:
camTCP.ResetResult();
camTCP.Connect(param.cameraIP, param.cameraPort);
distep_Cam:= 25;

(* ###################################### *)
25:
TON_WaitForConnectCam(IN:= FALSE, PT:= timeoutConnect, Q=> , ET=> );
IF NOT TON_WaitForConnectCam.Q THEN
	distep_Cam:= 30;
END_IF

(* ###################################### *)
30:
TON_WaitForConnectCam(IN:= TRUE, PT:= timeoutConnect, Q=> , ET=> );
IF (camTCP.State = TCPUDP.ET_State.Connected) THEN
	state.connected:= TRUE;
	state.outReady:= TRUE;
	distep_Cam:= 40;
ELSIF TON_WaitForConnectCam.Q THEN
	state.connected:= FALSE;
	state.outReady:= FALSE;
	ui_previousCameraProgram:= -1;
	distep_Cam:= 1000;	
END_IF

(* ###################################### *)
40:
TON_WaitForConnectCam(IN:= FALSE, PT:= T#15S, Q=> , ET=> );
IF NOT TON_WaitForConnectCam.Q THEN
	distep_Cam:= 50;
END_IF

(* ###################################### *)
50:
TON_WaitForConnectCam(IN:= TRUE, PT:= T#15S, Q=> , ET=> );
IF TON_WaitForConnectCam.Q THEN
	ui_previousCameraProgram:= -1;
	distep_Cam:= 100;
END_IF

(* ####################################################################### *)
(* ###################################### *)
100:
IF (camTCP.BytesAvailableToRead > 0) THEN
	udi_TestRcv:= 0;
	distep_Cam:= 110;			
ELSIF camTCP.Result <> TCPUDP.ET_Result.Ok THEN
	camTCP.ResetResult();
	distep_Cam:= 1000;				
ELSIF camTCP.State = TCPUDP.ET_STATE.Idle THEN
	distep_Cam:= 1000;
ELSIF camTCP.State = TCPUDP.ET_STATE.Shutdown THEN
	distep_Cam:= 1000;
ELSIF (NOT enable) THEN
	distep_Cam:= 1000;	
END_IF

(* ###################################### *)
110:
camTCP.Receive(ADR (udpRxBuff),camTCP.BytesAvailableToRead, udi_TestRcv);
distep_Cam:= 120;	

(* ###################################### *)
120:
camTCP.ResetByteCounters();
distep_Cam:= 130;

(* ###################################### *)
130:
distep_Cam:= 100;


(* ###################################### *)
1000:
camTCP.Shutdown ();
camTCP.Close();			
distep_Cam:= 1005;

(* ###################################### *)
1005:			
TON_WaitForConnectCam(IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF NOT TON_WaitForConnectCam.Q THEN	
	distep_Cam:= 1010;
END_IF

(* ###################################### *)
1010:
TON_WaitForConnectCam(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
IF TON_WaitForConnectCam.Q THEN	
	distep_Cam:= 0;	
END_IF



END_CASE
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)
