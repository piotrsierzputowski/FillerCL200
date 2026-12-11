__METADATA__
{
  "v3Meta": {
    "objectGuid": "3264e27c-8088-4a9b-91b4-4f8efcafbb78",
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
FUNCTION_BLOCK FB_PSE_MOTOR
VAR_INPUT
	enable				: BOOL;
	alarm				: BOOL;
	jogCw				: BOOL;
	jogCcw				: BOOL;
	param				: PSE_MOTOR_PARAM;
	
	i_sDriveName       		: STRING(INT#255);
	i_iDynamicTextNumber	: INT;
END_VAR
VAR_OUTPUT
	state				: PSE_MOTOR_STATE;
END_VAR
VAR_IN_OUT
	homeSetUpDone		: BOOL;
	statusWord			: WORD;
	
	controlWord			: WORD;
	actualPosL			: WORD;
	actualPosH			: WORD;
	targetPosL			: WORD;
	targetPosH			: WORD;
	input 				: PSE_InternalInputDrivePse_Type;
	output				: PSE_InternalOutputDrivePse_Type;
	
	(*
	paramIdent			: WORD;
	index				: WORD;
	valueL				: WORD;
	valueH				: WORD;				
	*)
	
END_VAR
VAR
	//distep_PseMotor				: PseInternalStepDrivePse_enum;	
	distep_PseMotor				: DINT:= 0;
		
	cmd							: PseCmd_Type;	
	cmdActive					: BOOL;
	cmdJogActive				: BOOL;	

	setPositionWork				: DINT;	(*Target position for MoveAbsolute*)
	setPositionHome				: DINT;
	setTargetPosition			: DINT;
	
	diActualPos					: DINT;
	
	setVelocity					: DINT; (*Target velocity for MoveAbsolute*)
	RequestIdent 				: PseRequestIdent_enum; (*AK - Request identifier (read from PKE - bits 12,13,14,15)*)
	

	sw_target_position_reached				: BOOL;
	sw_drag_error							: BOOL;
	sw_reverse_jog_key_active				: BOOL;
	sw_forward_jog_key_active				: BOOL;
	sw_motor_power_present					: BOOL;
	sw_positioning_run_aborted				: BOOL;
	sw_drive_is_running						: BOOL;
	sw_temperature_exceeded					: BOOL;
	sw_movement_opposite_loop_direction		: BOOL;
	sw_error								: BOOL;
	sw_positioning_error					: BOOL;
	sw_manual_displacement					: BOOL;
	sw_incorrect_target_value				: BOOL;
	sw_motor_power_was_missing				: BOOL;
	sw_positive_range_limit					: BOOL;
	sw_negative_range_limit					: BOOL;
	
	
	Refr_ControlWord						: BIT_AS_WORD;
	cw_manual_run_to_larger_values			: BOOL;
	cw_manual_run_to_smaller_values			: BOOL;
	cw_transfer_target_value				: BOOL;
	cw_enable_manual_movement_in_jog_mode	: BOOL;
	cw_release								: BOOL;
	cw_enable_jog_mode_with_keys			: BOOL;
	cw_driving_without_a_loop				: BOOL;
	cw_execute_switch_on_loop				: BOOL;
	cw_jog_to_larger_values					: BOOL;
	cw_jog_to_smaller_values				: BOOL;
	
	distep_JogMode							: DINT:= 0;
	
	wDeltaTargetPos							: DINT;

	TON_WaitForMoveAbs						: TON;
	TON_CheckPosition						: TON;
	xPositionOK								: BOOL;
	
	TON_HomeFailed							: TON;
	
	
	numerator				: REAL;
	denominator				: REAL;
	numberOfStepsPerRev		: REAL;
	shiftPerRotation		: REAL;
	numberOfRevToDo			: REAL;
	directionSign			: REAL;	
	xMotorPowerMissing		: BOOL;
	
	iErrPwrMiss				: INT;
	sAuxString 				: STRING(INT#255);
	
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
diActualPos			:= input.ActualPosition;
state.actualPos		:= DINT_TO_REAL (diActualPos);
state.wActualPos	:= REAL_TO_WORD (state.actualPos);
state.wActualPos_mm	:= REAL_TO_WORD (state.actualPos_mm * 10);


state.inPosition						:= statusWord.0;
state.moveActive						:= statusWord.6;
state.powerOn							:= statusWord.4;

state.statusData						:= statusWord;
state.AfterHoming 						:= homeSetUpDone;

(* ###################################################################################################################### *)
IF jogCcw AND (NOT cmd.Stop) AND (state.actualPos_mm < param.posMoveLimit - 0.5) THEN
	cmd.JogPositive:= jogCcw AND (NOT cmd.Stop);
ELSE	
	cmd.JogPositive:= FALSE;
END_IF

IF jogCw AND (NOT cmd.Stop) AND (state.actualPos_mm > param.negMoveLimit + 0.5) THEN
	cmd.JogNegative:= jogCw AND (NOT cmd.Stop);
ELSE	
	cmd.JogNegative:= FALSE;
END_IF

cmdActive								:= cmd.Home OR cmd.MoveAbsolute OR cmd.ServiceHome OR cmd.SetDirection OR cmd.SetStopReaction;
cmdJogActive							:= cmd.JogNegative OR cmd.JogPositive;

(* ###################################################################################################################### *)
state.errorType.DragError				:= statusWord.1;
state.errorType.TemperatureExceeded		:= statusWord.7;
state.errorType.GeneralError			:= statusWord.9;
state.errorType.PositioningError		:= statusWord.10;
state.errorType.ManualDisplacement		:= statusWord.11;
state.errorType.IncorrectTargetValue	:= statusWord.12;
//state.errorType.MotorPowerMissing		:= statusWord.13;
xMotorPowerMissing						:= statusWord.13;
state.powerMissing						:= statusWord.13;

IF cmdActive OR cmdJogActive THEN
	IF NOT state.powerOn THEN 
		state.errorType.MotorPowerMissing := TRUE; 
		iErrPwrMiss:= iErrPwrMiss + 1;
	END_IF
END_IF
state.errorType.PositiveRangeLimit		:= statusWord.14;
state.errorType.NegativeRangeLimit		:= statusWord.15;

state.error:= state.errorType.DragError OR state.errorType.TemperatureExceeded OR state.errorType.GeneralError OR state.errorType.PositioningError OR
				state.errorType.ManualDisplacement OR state.errorType.IncorrectTargetValue OR state.errorType.MotorPowerMissing OR
					state.errorType.PositiveRangeLimit OR state.errorType.NegativeRangeLimit OR state.errorType.HomeFailed OR state.errorType.InvalidRatio;									

IF state.powerOn THEN state.errorType.MotorPowerMissing := FALSE; END_IF
IF state.errorType.GeneralError THEN cmd.MoveAbsolute := FALSE; END_IF

IF state.error THEN
	errorDescription();
END_IF

state.cmd:= cmd;
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
handle_controlWord ();
handle_statusWord ();

//handle_jog ();
handle_pseMotor ();
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
output.ParamNumber:= INT_TO_UINT(output.Param);
RequestIdent:= output.RequestIdent;

output.ParamIdent:= INT_TO_UINT(SHL(RequestIdent,12));
output.ParamIdent:= output.ParamIdent OR output.ParamNumber;

homeSetUpDone		:= state.AfterHoming;
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
