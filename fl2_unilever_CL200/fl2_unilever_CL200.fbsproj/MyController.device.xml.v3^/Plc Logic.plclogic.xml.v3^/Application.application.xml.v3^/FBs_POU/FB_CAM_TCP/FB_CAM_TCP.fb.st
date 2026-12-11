__METADATA__
{
  "v3Meta": {
    "objectGuid": "334f0af7-8bbb-4799-8d74-a79a26db0940",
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
FUNCTION_BLOCK FB_CAM_TCP
VAR_INPUT
	enable				: BOOL;
	param				: CAM_TCP_PARAM;
END_VAR	
VAR_OUTPUT
	state				: CAM_TCP_STATE;
END_VAR
VAR
	ui_previousCameraProgram		: INT := 0;
	distep_Cam						: DINT:= 0;
	camTCP							: TCPUDP.FB_TCPClient;
	
	xEnableProgChange				: BOOL:= FALSE;
	TON_First_on					: TON;
	distep_DelayStart				: DINT:= 0;
	xFirstOn						: BOOL:= FALSE;
	timDelayStart					: TIME;
	
	TON_WaitForConnect				: TON;
	TON_WaitForConnectCam			: TON;
	timeoutConnect					: TIME;	
	
	udi_TestRcv						: UDINT;
	udpRxBuff						: ARRAY[1..255] OF BYTE;
	
	xSendProgramToCamera			: BOOL;
	distep_cameraProductChangeState	: DINT:= 0;
	TON_CameraProductChange			: TON;
	sendProgramToCameraData			: STRING(255);
	sendProgramToCameraDataLen		: UDINT := 0;
	sendProgramToCameraDataArray	: ARRAY[1..255] OF BYTE;
	
	xCameraTriggerActive			: BOOL;
	cameraTriggerPeriod				: TIME;
	cameraCNT						: INT := 0;
	triggerTON						: TON;
	triggerTOFF						: TOF;
	triggerON						: BOOL;
	delayedTrigger					: BOOL;
	triggerOFF						: BOOL;
	
END_VAR

__IMPLEMENTATION__
(* ############################################################################################################################## *)

checkProgram ();
handleTrigger ();
delayStart ();

IF (NOT (param.camType = CAM_TYPE._COGNEX)) THEN
	handleConnecting ();
END_IF 
(* ############################################################################################################################## *)
