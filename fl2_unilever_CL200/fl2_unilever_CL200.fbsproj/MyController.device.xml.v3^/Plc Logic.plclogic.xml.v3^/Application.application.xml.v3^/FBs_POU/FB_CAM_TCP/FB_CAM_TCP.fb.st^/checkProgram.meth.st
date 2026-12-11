__METADATA__
{
  "v3Meta": {
    "objectGuid": "43cd79f5-141e-4b6e-8d38-2cd91ebac849",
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
METHOD checkProgram
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)
IF (param.actualProgram <> ui_previousCameraProgram) THEN
	xSendProgramToCamera := TRUE;	
END_IF

(* ####################################################################### *)
(* ####################################################################### *)
CASE distep_cameraProductChangeState OF

(* ####################################################################### *)
(* ###################################### *)
0:
TON_WaitForConnect(IN:= FALSE , PT:= , Q=> , ET=> );
TON_CameraProductChange(IN:= FALSE , PT:= , Q=> , ET=> );

IF (param.camType = CAM_TYPE._COGNEX) OR (param.camType = CAM_TYPE._KEYENCE) THEN
	IF xSendProgramToCamera AND xEnableProgChange AND (NOT TON_WaitForConnect.Q) AND (NOT TON_CameraProductChange.Q) THEN
		xCameraTriggerActive := FALSE;
		xSendProgramToCamera := FALSE;
		distep_cameraProductChangeState := 40;	
	END_IF
ELSIF (param.camType <> CAM_TYPE._COGNEX) AND (param.camType <> CAM_TYPE._KEYENCE)  THEN
	IF xSendProgramToCamera AND state.connected AND xEnableProgChange AND (NOT TON_WaitForConnect.Q) AND (NOT TON_CameraProductChange.Q) THEN
		xCameraTriggerActive := FALSE;
		xSendProgramToCamera := FALSE;
		distep_cameraProductChangeState := 60;
	END_IF
ELSIF (NOT enable) THEN
	xSendProgramToCamera:= FALSE;
	distep_cameraProductChangeState := 0;
END_IF

(*
IF xSendProgramToCamera AND state.connected AND xEnableProgChange AND (NOT TON_WaitForConnect.Q) AND (NOT TON_CameraProductChange.Q) THEN
	xCameraTriggerActive := FALSE;
	xSendProgramToCamera := FALSE;
	IF (param.camType = CAM_TYPE._COGNEX) THEN
		distep_cameraProductChangeState := 40;	
	ELSE
		distep_cameraProductChangeState := 60;
	END_IF
	(*IF (param.camType = CAM_TYPE._OMRON) THEN
		distep_cameraProductChangeState := 100;	
	ELSIF (param.camType = CAM_TYPE._SICK) THEN
		distep_cameraProductChangeState := 200;		
	ELSE
		distep_cameraProductChangeState := 100;	
	END_IF*)
ELSIF (NOT enable) THEN
	xSendProgramToCamera:= FALSE;
	distep_cameraProductChangeState := 0;
END_IF
*)

(* ###################################### *)
40:
camTCP.ResetResult();
camTCP.Connect(param.cameraIP, param.cameraPort);
distep_cameraProductChangeState := 50;

(* ###################################### *)
50:
TON_WaitForConnect(IN:= TRUE, PT:= timeoutConnect, Q=> , ET=> );
IF camTCP.State = TCPUDP.ET_STATE.Connected THEN
	state.connected:= TRUE;
	state.outReady:= TRUE;
	distep_cameraProductChangeState:= 60;
ELSIF TON_WaitForConnect.Q THEN
	state.connected:= FALSE;
	state.outReady:= FALSE;
	ui_previousCameraProgram:= -1;
	distep_cameraProductChangeState:= 1000;	
END_IF


(* ###################################### *)
60:
IF (param.camType = CAM_TYPE._OMRON) THEN
	distep_cameraProductChangeState := 100;	
ELSIF (param.camType = CAM_TYPE._SICK) THEN
	distep_cameraProductChangeState := 200;
ELSIF (param.camType = CAM_TYPE._OMRON_FQ) THEN
	distep_cameraProductChangeState := 300;
ELSIF (param.camType = CAM_TYPE._COGNEX) THEN
	distep_cameraProductChangeState := 400;	
ELSIF (param.camType = CAM_TYPE._KEYENCE) THEN
	distep_cameraProductChangeState := 500;	
ELSE
	distep_cameraProductChangeState := 100;	
END_IF

(* ####################################################################### *)
(* ###################################### *)
100:
TON_CameraProductChange(IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'S ';
	sendProgramToCameraData := concat(sendProgramToCameraData, INT_TO_STRING(param.actualProgram));
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData));
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);

	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
					
	distep_cameraProductChangeState := 110;
END_IF

(* ###################################### *)
110:
TON_CameraProductChange(IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );		
	xCameraTriggerActive := TRUE;
	ui_previousCameraProgram:= param.actualProgram;	
	distep_cameraProductChangeState := 0;		
END_IF			

(* ####################################################################### *)
(* ###################################### *)
200:
TON_CameraProductChange(IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'sINT1 ';
	sendProgramToCameraData := concat(sendProgramToCameraData, INT_TO_STRING(param.actualProgram));
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData));
	sendProgramToCameraDataArray[sendProgramToCameraDataLen + 1]:= 13;
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);
	sendProgramToCameraDataLen:= sendProgramToCameraDataLen + 1;
	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
					
	distep_cameraProductChangeState := 210;
END_IF

(* ###################################### *)
210:
TON_CameraProductChange(IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );		
	xCameraTriggerActive := TRUE;
	ui_previousCameraProgram:= param.actualProgram;	
	distep_cameraProductChangeState := 0;		
END_IF			


(* ####################################################################### *)
(* ###################################### *)
300:
TON_CameraProductChange(IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'S ';
	sendProgramToCameraData := concat(sendProgramToCameraData, INT_TO_STRING(param.actualProgram));
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData) + 1);
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);
	sendProgramToCameraDataArray[len(sendProgramToCameraData)+1]:= 13;

	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
					
	distep_cameraProductChangeState := 310;
END_IF

(* ###################################### *)
310:
TON_CameraProductChange(IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );		
	xCameraTriggerActive := TRUE;
	ui_previousCameraProgram:= param.actualProgram;
	xSendProgramToCamera:= FALSE;	
	distep_cameraProductChangeState := 0;		
END_IF			



(* ####################################################################### *)
(* ###################################### *)
400:
TON_CameraProductChange(IN:= FALSE , PT:= T#200MS, Q=> , ET=> );
IF NOT TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'admin$0D$0A';
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData));
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);
	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
	distep_cameraProductChangeState := 405;
END_IF

(* ###################################### *)
405:
TON_CameraProductChange(IN:= TRUE , PT:= T#500MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	distep_cameraProductChangeState := 407;
END_IF	

(* ###################################### *)
407:
TON_CameraProductChange(IN:= FALSE , PT:= T#500MS, Q=> , ET=> );
IF (NOT TON_CameraProductChange.Q) THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := '$0D$0A';
	sendProgramToCameraDataLen := INT_TO_UDINT(len(sendProgramToCameraData));
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);
	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
	distep_cameraProductChangeState := 410;
END_IF

(* ###################################### *)
410:
TON_CameraProductChange(IN:= TRUE , PT:= T#500MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	distep_cameraProductChangeState := 420;
END_IF	

(* ###################################### *)
420:
TON_CameraProductChange(IN:= FALSE , PT:= T#500MS, Q=> , ET=> );
IF NOT TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'SO0$0D$0A';
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData));
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);
	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
	distep_cameraProductChangeState := 430;
END_IF

(* ###################################### *)
430:
TON_CameraProductChange(IN:= TRUE , PT:= T#500MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	distep_cameraProductChangeState := 440;
END_IF	

(* ###################################### *)
440:
TON_CameraProductChange(IN:= FALSE , PT:= T#500MS, Q=> , ET=> );
IF NOT TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'SJ';
	sendProgramToCameraData := concat(sendProgramToCameraData, INT_TO_STRING(param.actualProgram));
	sendProgramToCameraData := concat(sendProgramToCameraData, '$0D$0A');
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData));
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);

	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
					
	distep_cameraProductChangeState := 450;
END_IF

(* ###################################### *)
450:
TON_CameraProductChange(IN:= TRUE , PT:= T#500MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	distep_cameraProductChangeState := 460;
END_IF	

(* ###################################### *)
460:
TON_CameraProductChange(IN:= FALSE , PT:= T#500MS, Q=> , ET=> );
IF NOT TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'SO1$0D$0A';
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData));
	sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);

	camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
	ui_previousCameraProgram:= param.actualProgram;
	xSendProgramToCamera:= FALSE;				
	distep_cameraProductChangeState := 1000;
END_IF


(* ####################################################################### *)
(* ###################################### *)
500:
TON_CameraProductChange(IN:= TRUE , PT:= T#200MS, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );
	sendProgramToCameraData := 'PW,';
	sendProgramToCameraData := concat(sendProgramToCameraData, INT_TO_STRING(param.actualProgram));
	sendProgramToCameraDataLen := INT_TO_UDINT (len(sendProgramToCameraData));
	distep_cameraProductChangeState := 505;
END_IF

(* ###################################### *)
505:
sendProgramToCameraDataArray := String_TO_ArrayOfByte(sendProgramToCameraData, TRUE);
sendProgramToCameraDataArray[sendProgramToCameraDataLen + 1]:= 16#0D;
sendProgramToCameraDataLen:= sendProgramToCameraDataLen + 1;
camTCP.Send(ADR(sendProgramToCameraDataArray), sendProgramToCameraDataLen);	
distep_cameraProductChangeState := 510;


(* ###################################### *)
510:
TON_CameraProductChange(IN:= TRUE , PT:= T#1S, Q=> , ET=> );
IF TON_CameraProductChange.Q THEN
	TON_CameraProductChange(IN:= FALSE , PT:= T#0MS, Q=> , ET=> );		
	xCameraTriggerActive := TRUE;
	ui_previousCameraProgram:= param.actualProgram;
	camTCP.Close ();
	distep_cameraProductChangeState := 0;		
END_IF			



(* ####################################################################### *)
(* ###################################### *)
1000:
camTCP.Shutdown ();
camTCP.Close();			
distep_cameraProductChangeState:= 1010;
	
(* ###################################### *)
1010:
TON_WaitForConnect(IN:= FALSE, PT:= T#1S, Q=> , ET=> );
IF (NOT TON_WaitForConnect.Q) THEN	
	distep_cameraProductChangeState:= 0;
END_IF


END_CASE
(* ############################################################################################################################## *)
(* ############################################################################################################################## *)
