__METADATA__
{
  "v3Meta": {
    "objectGuid": "1d7325ee-8696-498d-85b4-3add8ec1c703",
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
FUNCTION_BLOCK FB_ATV320_DRIVE
VAR_INPUT
	i_stParam				: ATV_PARAM;
	i_stSter				: ATV_STERING;
	i_uiNodeID				: UINT;
	i_uiNetworkID			: UINT;
	i_sDriveName       		: STRING(INT#150);
	i_iActualSpeed			: INT;
	i_uiCurrentRawValue		: UINT;
	//i_xAlarmNumber			: POINTER TO BOOL;
	i_iDynamicTextNumber	: INT;
END_VAR
VAR_IN_OUT
	i_ifAxis				: GIATV.Axis_Ref;
END_VAR
VAR_STAT
	stat_iDrivesCounter		: INT := 0;
END_VAR
VAR_OUTPUT
	q_stState				: ATV_STATE;
	q_sErrorString     		: STRING(INT#150); 
	q_wErrorID              : WORD;
	q_xAlarm				: BOOL;
END_VAR
VAR
	xB_StartFwd				: BOOL;
	xB_StartRwd				: BOOL;	
	_debug					: BOOL := FALSE;		
	/////////////////////////////////////
	TON_CheckTorque				: TON;
	xCheckMotTorque				: BOOL;
	
	timStartCheckTorque			: TIME;
	timCheckTorque				: TIME;
	timStartMotor				: TIME;
	timCheckMotor				: TIME;
	TON_CheckMotorStart			: TON;
	xCheckNormal				: BOOL;
	
	xInitAccDcc					: BOOL;
	xEncoderRun					: BOOL := FALSE;
	TON_EncoderSampling			: TON;
	rEncoderPrev				: REAL;
	samplingTime				: TIME := T#50MS;
	samplingValue				: REAL;	
	/////////////////////////////////////
	diStep_WriteIth					: DINT:= 0;
	diStep_ReadWriteSDO					: DINT := 0;
	xWriteITH						: BOOL;
	xAutotune 						: BOOL;
	xAutotuneDone					: BOOL;
	xAutotuneError 					: BOOL;
	fbWriteSDO						: CIA405.SDO_WRITE;
	fbReadSDO						: CIA405.SDO_READ;
	fbWriteSDO_ITH					: CIA405.SDO_WRITE;
	fbReadSDO_NSP					: CIA405.SDO_READ;
	fbReadSDO_LFT					: CIA405.SDO_READ; 
	fbReadSDO_I2TM					: CIA405.SDO_READ;  
	fbReadSDO_OTR					: CIA405.SDO_READ;  
	fbReadSDO_THR					: CIA405.SDO_READ;
	arrayWrite						: ARRAY [0..1] OF BYTE;
	arrayReadNomMotSpeed			: ARRAY [0..1] OF BYTE;
	arrayReadLastFault				: ARRAY [0..1] OF BYTE;
	arrayReadI2tm					: ARRAY [0..1] OF BYTE;
	arrayReadOTR					: ARRAY [0..1] OF BYTE;
	arrayReadTHR					: ARRAY [0..1] OF BYTE;
	arrayReadACC					: ARRAY [0..1] OF BYTE;
	
	uiDataSize						: UINT := 2;
	stConvNomMotSpeed 				: ATV_uWordBytes;
	stConvLastFault 				: ATV_uWordBytes; 
	stConvI2TM						: ATV_uWordBytes; 
	stConvOTR						: ATV_uWordBytes; 
	stConvTHR						: ATV_uWordBytes;
	stConvACC						: ATV_uWordBytes;
	
	fbTON_WaitForWr					: TON;
	xDelayedStop					: BOOL;
	fbTON_DelayedStop				: TON;
	fbTON_EStopFilter				: TON;
	fbTON_EStopDelay				: TON;
	fbTP_RWSDO_Interval				: TON;
	/////////////////////////////////////
	fbControlATV 					: GIATV.Control_ATV;
	fbSetDriveRamp 					: GIATV.SetDriveRamp_ATV;
	fbR_TRIG_RunFwd 				: R_TRIG; 
	fbR_TRIG_RunBckw 				: R_TRIG;
	fbR_TRIG_SetRamp 				: R_TRIG;
	rAccOld 						: REAL; 
	rDecOld 						: REAL;
	diAcc 							: DINT; 
	diDec 							: DINT;
	wSpeedRef_rpm 					: WORD;
    wSpeedRef_Hz 					: WORD;
	wDriveStatusWord 				: WORD;
	fbTP_ResetPulse					: TP;  
	xAuxReset 						: BOOL;
	xCanNodeReset 					: BOOL;
	xResetCanNode 					: BOOL; 
	xCmdRunFwd 						: BOOL; 
	xCmdRunRev 						: BOOL;  
	xMethCmdFwd 					: BOOL; 
	xMethCmdRev 					: BOOL;  
	fbGET_STATE_ATV320 				: CIA405.GET_STATE;
	fbNMT_ATV320 					: CIA405.NMT; 
	sAuxString 						: STRING(INT#150);
	rActSpeedRatio					: REAL; 
	rAuxSpeedVar 					: REAL;
	xControlAtvAlarm				: BOOL;
	fbTP_I2TM_Interval				: TP;
	fbTP_THR_Interval				: TP;
	iAuxSpeedHz 					: INT; 
	iDriveNumber					: INT;
	xB_Dir							: BOOL;
	xAuxCanErrorPresent				: BOOL;
	diStep							: DINT := 0;
	diStepAccDcc					: DINT:= 0;
	fbTON_PwrFilter					: TON;
	arrayReadTest					: ARRAY [0..1] OF BYTE;
	stConvTest						: ATV_uWordBytes;
END_VAR
VAR CONSTANT
	RESET_TIME						: TIME := T#100MS;
END_VAR
__IMPLEMENTATION__
IF (NOT i_stParam.config) THEN
	RETURN;	
END_IF


//ATV320_ITH();
ATV320_ControlATV();
ATV320_SetDriveRamp();
ATV320_CAN_Diagnostic();
ATV320_CurrentRead();
ATV320_TorqueRead();
ATV320_MotorTorqueErrorCheck ();
ATV320_ErrorDescription();
ATV320_SpeedMeasurement();
//ATV320_I2TM();
//ATV320_THR();

ATV320_ReadWriteSDO();


// #############################################################################################################
q_stState.runing:= q_stState.run_fwd OR q_stState.run_rwd;	

fbTON_DelayedStop(in:=xDelayedStop,pt := REAL_TO_TIME(i_stParam.rDelayedStopTime*1000));
IF fbTON_DelayedStop.Q THEN
	xDelayedStop:=FALSE;
	stop();
END_IF
