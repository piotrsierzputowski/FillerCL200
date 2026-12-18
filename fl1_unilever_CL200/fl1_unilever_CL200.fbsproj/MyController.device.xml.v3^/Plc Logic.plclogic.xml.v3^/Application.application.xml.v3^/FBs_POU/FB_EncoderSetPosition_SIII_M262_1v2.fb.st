__METADATA__
{
  "v3Meta": {
    "objectGuid": "83e15269-67bc-4c80-a60a-cf7b3dedc70b",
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
FUNCTION_BLOCK FB_EncoderSetPosition_SIII_M262_1v2
VAR_INPUT
	ifAxis				: DAL.IF_DeviceAccess;
	i_xExecute			: BOOL;		// Rising edge initiates Function Block
	i_rPosition			: REAL;		// Desired position to set to the encoder in user units
	ifSercosMaster		: DAL.IF_DeviceAccess;
END_VAR
VAR_OUTPUT
	q_xDone				: BOOL;		// True if function block has executed and position has been set successfully
	q_xBusy				: BOOL;		// True while function block is busy
	q_tiTimeToReset		: INT; 		// Time remaining until Drive is re-established on CANmotion
	q_xError			: BOOL;		// True if function block detects alarm
	q_sResultText		: STRING;	// Text description of alarm state
	q_xSercosCommOK		: BOOL;
	q_lrActPosition		: LREAL;
END_VAR
VAR
	ifSercosDevAccess	: DAL.IF_SercosDeviceAccess;
	ifSlaveAxis			: S3M.ST_Slave;

	ifAxisRefAccess		: DAL.IF_AxisAccess;
	TW_MC_SetPos_Twin	: TW_MC_SetPosition;	// digital twin only
	Axis				: DAL.MOIN.IF_Axis;

	ifCommAccess		: DAL.IF_SercosDiagnosticsAccess;
	nCommMode			: s3m.ET_SlaveCommunicationState;

	ifScalingAccess		: DAL.IF_ScalingAccess;
	diIncResolution		: DINT;
	udiGearIn			: UDINT;
	udiGearOut			: UDINT;
	lrPosResolution		: LREAL;

	ifSercosPhasing		: DAL.IF_SercosPhaseChangerAccess;
	
	diPosition			: DWORD;	// Encoder position in internal drive units
	wIDN				: WORD;
	wIDN_SI				: WORD;
	wIDN_SE				: WORD;
	Databuffer			: DINT;
	TON1				: TON;
	uiStep				: UINT;
	uiErrStep			: UINT;
	tiWaitResetTime		: TIME := T#6S;
                        
	IFB_ReadIDN			: S3M.FB_ReadIDN;		// requires additional library "SercosMaster [S3M]
	IFB_WriteIDN		: S3M.FB_WriteIDN;		// requires additional library "SercosMaster [S3M]
	nBuildResult		: SERC.ET_Result;		// requires additional library "SercosCommunication [SERC]
	dwDataBuffer		: DWORD;
	dwBuildIDN			: DWORD;
	
	MC_ResetFB			: TW_MC_Reset;
	xResetFB			: BOOL;
	TON_Reset_FB		: TON;
	TON_DelaySetZero	: TON;
END_VAR
__IMPLEMENTATION__
IF twin_xSimAxes THEN	// digital twin: no drive / Sercos, the encoder position of the axis model is set at once
	IF __QUERYINTERFACE(ifAxis, ifAxisRefAccess) THEN
		Axis:= ifAxisRefAccess.Axis;
	END_IF
	IF i_xExecute AND (NOT q_xDone) THEN
		TW_MC_SetPos_Twin(Axis:= Axis, Execute:= FALSE);
		TW_MC_SetPos_Twin(Axis:= Axis, Execute:= TRUE, Position:= i_rPosition, Relative:= FALSE);
		q_xDone:= TRUE;
	ELSIF NOT i_xExecute THEN
		q_xDone:= FALSE;
	END_IF
	q_xBusy:= FALSE;
	q_xError:= FALSE;
	q_xSercosCommOK:= TRUE;
	q_lrActPosition:= TW_AxPos(Axis);
	RETURN;
END_IF
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(************************** FB_SetPositionMultiturn_SIII ********************************)

(* This function is used to set the encoder position on a motor with multiturn encoder 	*)
(* It applies to the Lexium32 drive family on the SercosIII motion bus					*)
(*																						*)
(* 								!!!! IMPORTANT !!!!										*)
(*	The drive cannot be in an enabled state prior to executing the function block.		*)
(*	Verify that the drive is in the disabled RDY state prior to executing.				*)
(*	The function block initiates a warm start on the drive for the new encoder positon.	*)
(*	setting to take effect.  This will cause the drive to lose power momentarily.		*)
(*																						*)
(* Basic sequence:																		*)
(*	- Write desired encoder position setting											*)
(* 	- Wait 1 second																		*)
(*	- Write to special parameter to obtain special access level							*)
(*	- Write to special parameter to execute warmstart									*)
(*  - Restart drive																		*)
(*	- Apply time delay for restart														*)
(*  - Reset Sercos Phase																*)
(*  - done 																				*)
(****************************************************************************************)
MC_ResetFB (Axis:= AXIS, Execute:= xResetFB,	Done=> ,	Busy=> ,	Error=> ,	ErrorID=> );
TON_Reset_FB (IN:= xResetFB, PT:= T#100MS, Q=> , ET=> );
IF TON_Reset_FB.Q OR  MC_ResetFB.Done OR MC_ResetFB.Error THEN
	xResetFB:= FALSE;	
END_IF


// Function Block Calls 
IFB_WriteIDN(
	i_etSVCAccessMode		:= 1, 
	i_uiTopologicalAddress	:= 1, 
	i_stSlave				:= ifSlaveAxis, 
	i_dwParameterIdn		:= dwBuildIDN, 
	i_pbDataPointer			:= ADR(dwDataBuffer), 
	i_uiDataLength			:= SIZEOF(dwDataBuffer), 
	i_timTimeOut			:= , 
	q_xDone				=> , 
	q_xError			=> , 
	q_diErrorId			=> , 
	q_xActive			=> );

(******************************** State Machine ****************************************)
CASE uiStep OF
	
0: // Query Slave interface ... available interfaces "if_xxxAccess" in Device Abstration Layer (DAL) library

	__QUERYINTERFACE(ifAxis, ifSercosDevAccess); 		// Obtain the "ifslave" input structure for FB_WriteIDN.
	ifSlaveAxis		:= ifSercosDevAccess.SercosDevice.GetSercosSlaveHandle();
	
	__QUERYINTERFACE(ifAxis, ifAxisRefAccess); 			// Obtain the Axis_Ref structure
	Axis			:= ifAxisRefAccess.Axis;
	
	__QUERYINTERFACE(ifAxis, ifScalingAccess);			// Obtain the axis scaling parameters
	diIncResolution		:= LINT_TO_DINT(ifScalingAccess.Scaling.IncrementResolution);
	lrPosResolution		:= ifScalingAccess.Scaling.PositionResolution;
	udiGearIn			:= ifScalingAccess.Scaling.GearIn;
	udiGearOut			:= ifScalingAccess.Scaling.GearOut;

	__QUERYINTERFACE(ifAxis, ifCommAccess);				// Obtain the Sercos communication state
	nCommMode		:= ifCommAccess.SercosDiagnostics.ConnectionState;
	IF nCommMode = 0 THEN
		uiStep 			:= 10;	
	END_IF
	
10:	// look for new execute input
	q_xDone 		:= FALSE;
	q_xBusy 		:= FALSE;
	q_xError 		:= FALSE;	
	IFB_WriteIDN.i_xExecute 	:= FALSE;	// Reset FB Execute inputs
	IF q_xSercosCommOK AND NOT i_xExecute THEN
		q_sResultText	:= 'Ready...';
	ELSIF i_xExecute AND q_xSercosCommOK THEN
		q_xBusy 		:= TRUE;
		q_sResultText	:= 'Active...';
		uiStep := 20;	
	ELSIF NOT q_xSercosCommOK THEN			// Reset outputs
		q_sResultText	:= 'Waiting for Sercos comm';
	END_IF

	
20:	// Is drive enabled?
	IF (TW_AxState(Axis) <> MOIN.ET_AxisState.Disabled) AND (TW_AxState(Axis) <> MOIN.ET_AxisState.ErrorStop) THEN
		uiErrStep 	:= uiStep;
		q_xBusy 	:= FALSE;
		uiStep := 500;
	ELSIF (TW_AxState(Axis) = MOIN.ET_AxisState.ErrorStop) THEN
		q_xBusy 	:= FALSE;
		uiStep := 22;
	ELSE
		uiStep := 30;	 
	END_IF
	
22:
	xResetFB:= TRUE;
	uiStep := 23;
	
23:	
	TON_DelaySetZero(IN:= FALSE, PT:= , Q=> , ET=> );
	IF (NOT xResetFB) AND (NOT TON_DelaySetZero.Q) THEN
		uiStep := 24;	
	END_IF
	
24:
	TON_DelaySetZero(IN:= TRUE, PT:= T#1S, Q=> , ET=> );
	IF 	TON_DelaySetZero.Q THEN
		uiStep := 26;	
	END_IF

26:
	IF (NOT xResetFB) THEN  
		IF (TW_AxState(Axis) = MOIN.ET_AxisState.Disabled) THEN
			uiStep := 30;	
		ELSE
			uiErrStep 	:= uiStep;
			q_xBusy 	:= FALSE;
			uiStep := 500;
		END_IF
	END_IF 

	
30: // Create IDN word for ENC1_Adjustment, Sercos [3005.0.22] decimal
	dwBuildIDN	:= SERC.FC_BuildIDN(
		i_xP			:= TRUE, // FALSE = Standard IDN, TRUE = Proprietary
		i_udiPS			:= 0, 
		i_udiIDN		:= 3005, 
		i_udiSI			:= 0, 
		i_udiSE			:= 22, 
		q_etResult		=> nBuildResult, 
		q_sResultMsg	=> );
	IF nBuildResult = 0 THEN	
		uiStep	:= 40;
	END_IF

	
40: // Write ENC1_Adjustment parameter
	diPosition 						:= REAL_TO_DINT((i_rPosition * diIncResolution * udiGearOut) / (lrPosResolution * udiGearIn));	
	dwDataBuffer					:= diPosition;
	IFB_WriteIDN.i_xExecute			:= TRUE; 
	q_sResultText	:= 'Writing enc pos...';		
	uiStep	:= 50;
	

50: // Dwell for 3s
	TON1(IN:=TRUE, PT:= T#3S);
	IF TON1.Q THEN
		TON1(IN:=FALSE);
		uiStep := 60;
	END_IF
		
60:	// Confirm Write complete or Error
	TON1(IN:=FALSE, PT:= T#3S);
	IF IFB_WriteIDN.q_xDone THEN
		IFB_WriteIDN.i_xExecute		:= FALSE;
		uiStep := 70;	
	ELSIF IFB_WriteIDN.q_xError THEN
		uiErrStep 	:= uiStep;
		q_xBusy 	:= FALSE;
		IFB_WriteIDN.i_xExecute	:= FALSE;
		uiStep := 500;	
	END_IF

		
70:	// Create IDN word for boot Access, Sercos [3001.0.11] decimal
	dwBuildIDN	:= SERC.FC_BuildIDN(
		i_xP			:= TRUE, // FALSE = Standard IDN, TRUE = Proprietary
		i_udiPS			:= 0, 
		i_udiIDN		:= 3001, 
		i_udiSI			:= 0, 
		i_udiSE			:= 11, 
		q_etResult		=> nBuildResult, 
		q_sResultMsg	=> );
	IF nBuildResult = 0 THEN	
		uiStep	:= 80;
	END_IF

80: // Write boot access parameter
	dwDataBuffer					:= 16#54455354;
	IFB_WriteIDN.i_xExecute			:= TRUE; 
	uiStep	:= 90;	

90:// Confirm write commplete or error
	IF IFB_WriteIDN.q_xDone THEN
		IFB_WriteIDN.i_xExecute		:= FALSE;
		uiStep := 100;	
	ELSIF IFB_WriteIDN.q_xError THEN
		uiErrStep 	:= uiStep;
		q_xBusy 	:= FALSE;
		IFB_WriteIDN.i_xExecute	:= FALSE;
		uiStep := 500;	
	END_IF


100: // Create IDN word for drive restart, Sercos [3001.0.29] decimal
	dwBuildIDN	:= SERC.FC_BuildIDN(
		i_xP			:= TRUE, // FALSE = Standard IDN, TRUE = Proprietary
		i_udiPS			:= 0, 
		i_udiIDN		:= 3001, 
		i_udiSI			:= 0, 
		i_udiSE			:= 29, 
		q_etResult		=> nBuildResult, 
		q_sResultMsg	=> );
	IF nBuildResult = 0 THEN	
		uiStep	:= 110;
	END_IF	

	
110:	// Execute drive reboot
	dwDataBuffer					:= 16#A55A;
	IFB_WriteIDN.i_xExecute			:= TRUE; 
	uiStep	:= 120;

	
120:	// Confirm Write complete or Error
	IF IFB_WriteIDN.q_xDone THEN
		IFB_WriteIDN.i_xExecute		:= FALSE;
		uiStep := 130;	
	ELSIF IFB_WriteIDN.q_xError THEN
		uiErrStep 	:= uiStep;
		q_xBusy 	:= FALSE;
		IFB_WriteIDN.i_xExecute	:= FALSE;
		uiStep := 500;	
	END_IF
	
	
130: 	// Start timer for reboot time
	q_sResultText	:= 'Rebooting drive...';		
	TON1(IN := TRUE, PT := tiWaitResetTime);
	q_tiTimeToReset		:= TIME_TO_INT(tiWaitResetTime - TON1.ET)/1000;
	IF TON1.Q THEN
		TON1(IN:=FALSE);
		uiStep := 140;
	END_IF


140:	// Sercos phase down
	q_tiTimeToReset		:= 0;
	__QUERYINTERFACE(ifSercosMaster, ifSercosPhasing);		// Obtain the Sercos master phasing control
	q_sResultText	:= 'Waiting for Sercos master...';
	ifSercosPhasing.SercosPhaseChanger.DesiredPhase	:= -1;
	IF ifSercosPhasing.SercosPhaseChanger.ActualState = -1 THEN
		uiStep		:= 150;
	END_IF


150: 	// Sercos phase up
	ifSercosPhasing.SercosPhaseChanger.DesiredPhase	:= 4;
	IF ifSercosPhasing.SercosPhaseChanger.ActualState = 4 THEN
		uiStep		:= 160;
	ELSIF ifSercosPhasing.SercosPhaseChanger.ActualState = 11 THEN
		uiErrStep 	:= uiStep;
		q_xBusy 	:= FALSE;
		uiStep		:= 500;
	END_IF
		
	
160:	// Flag the done bit
	IF q_xSercosCommOK  THEN
		q_sResultText	:= 'Done';
		q_xDone 	:= TRUE;
		q_xBusy 	:= FALSE;
		uiStep := 170;
	END_IF

		
170:
	IF NOT i_xExecute THEN
		uiStep	:= 10;
	END_IF



	
500: (* Error state *)
	q_xError 			:= TRUE;
	IF uiErrStep = 20 THEN
		q_sResultText 		:= 'Axis must be disabled';			
	ELSIF uiErrStep = 60 THEN
		q_sResultText 	:= 'Encoder write error';
	ELSIF uiErrStep = 90 THEN
		q_sResultText 	:= 'Boot access error';		
	ELSIF uiErrStep = 120 THEN
		q_sResultText 	:= 'Drive restart error';
	ELSIF uiErrStep = 150 THEN
		q_sResultText 	:= 'Sercos reset error';	
	END_IF		
		
	IF NOT i_xExecute THEN
		uiStep := 0;
	END_IF
			
END_CASE

q_lrActPosition		:= TW_AxPos(Axis);
nCommMode			:= ifCommAccess.SercosDiagnostics.ConnectionState;
q_xSercosCommOK		:= (nCommMode = 0) OR (nCommMode = 1);

(********************************* End of Logic ******************************)
