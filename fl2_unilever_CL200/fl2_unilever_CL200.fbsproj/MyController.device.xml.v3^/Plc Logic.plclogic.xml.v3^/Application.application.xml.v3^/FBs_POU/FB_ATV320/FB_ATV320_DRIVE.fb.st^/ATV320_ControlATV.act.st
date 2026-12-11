__METADATA__
{
  "v3Meta": {
    "objectGuid": "2053e83e-89d6-4b82-9d8d-84f08a3d32bd",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (NOT i_stParam.config) THEN
	RETURN;	
END_IF

fbTP_ResetPulse(
	IN := xAuxReset,
	PT := RESET_TIME,
	);

IF fbTP_ResetPulse.ET >= RESET_TIME THEN
	xAuxReset := FALSE;
END_IF

//############## Set speed ############## 
IF (i_stParam.ratio_Hz = 0) THEN
	wSpeedRef_rpm :=  REAL_TO_WORD (i_stParam.speed * 10);
ELSE
	wSpeedRef_rpm:= REAL_TO_WORD (i_stParam.speed * 10 * i_stParam.ratio_Hz)*10;
END_IF

IF NOT xB_Dir THEN
	wSpeedRef_rpm := - wSpeedRef_rpm;
END_IF
//############## Read nominal motor speed ##############
(*
fbReadSDO_NSP(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	ENABLE:= q_stState.can_OK, 
	TIMEOUT:= , 
	CONFIRM=> , 
	ERROR=> , 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	CHANNEL:= , 
	INDEX:= 16#2042, 
	SUBINDEX:= 16#5,
	DATA:= ADR(arrayReadNomMotSpeed), 
	DATALENGTH:= uiDataSize, 
	ERRORINFO=> );

stConvNomMotSpeed.abValue := arrayReadNomMotSpeed;
*)
//############## Conversion from Hz to rpm ##############
(*
IF q_stState.can_OK THEN
	wSpeedRef_rpm := stConvNomMotSpeed.rValue * wSpeedRef_Hz / 50;
ELSE
	wSpeedRef_rpm := 0;
END_IF
*)
//############## Choose direction ############## 
IF (NOT xMethCmdFwd) AND (NOT xMethCmdRev) THEN
	xB_Dir:= i_stSter.dir;
ELSIF xMethCmdFwd AND (NOT xMethCmdRev) THEN
	xB_Dir:= i_stSter.dir;
ELSIF (NOT xMethCmdFwd) AND xMethCmdRev THEN
	xB_Dir:= (NOT i_stSter.dir);
ELSE	
	xB_Dir:= TRUE;
END_IF


IF xMethCmdFwd THEN
	IF i_stSter.enable THEN	
		xCmdRunFwd := TRUE; 	
		xCmdRunRev := FALSE;
	ELSE
		xMethCmdFwd:= FALSE;
	END_IF
END_IF

IF xMethCmdRev THEN
	IF i_stSter.enable THEN
		xCmdRunFwd := FALSE; 
		xCmdRunRev := TRUE;
	ELSE
		xMethCmdRev:= FALSE;
	END_IF
END_IF

IF xMethCmdFwd AND (xCmdRunFwd OR xMethCmdRev)  AND q_stState.run_fwd THEN
	xMethCmdFwd:= FALSE;	
END_IF

IF xMethCmdRev AND (xCmdRunFwd OR xCmdRunRev) AND q_stState.run_rwd THEN
	xMethCmdRev:= FALSE;	
END_IF

fbTON_EStopDelay(IN := q_stState.emergencyStop, PT := T#100MS);

//############## FB call ############## 

fbControlATV(
	Axis := i_ifAxis,
	i_xEn := TRUE,
	i_xKeepOpEn := FALSE,
	i_xFwd := xCmdRunFwd AND fbTON_EStopDelay.Q,
	i_xRev := xCmdRunRev AND fbTON_EStopDelay.Q, 
	i_xQckStop:= TRUE,//i_stSter.enable AND (i_stParam.moveEnable OR i_stSter.manual) , 
	i_xFreeWhl:= TRUE, 
	i_wSpdRef:= wSpeedRef_rpm,
	i_xFltRst := xAuxReset,
	q_xEn =>,
	q_xAlrm => xControlAtvAlarm,
	q_wStatusword => wDriveStatusWord
	);

//############## State monitoring ############## 

q_stState.runing := wDriveStatusWord.2;
q_stState.run_fwd := wDriveStatusWord.2 AND NOT wDriveStatusWord.15;
q_stState.run_rwd := wDriveStatusWord.2 AND wDriveStatusWord.15; 
q_stState.errAxis := wDriveStatusWord.7 OR wDriveStatusWord.3; 
q_stState.pwrStatus := wDriveStatusWord.4;  
q_stState.emergencyStop := wDriveStatusWord.5; 

