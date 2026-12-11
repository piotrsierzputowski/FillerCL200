__METADATA__
{
  "v3Meta": {
    "objectGuid": "f392a022-4ec8-4570-811a-725908d940cf",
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
METHOD handle_pseMotor
VAR_INPUT
END_VAR
VAR
	(*
	numerator				: REAL;
	denominator				: REAL;
	numberOfStepsPerRev		: REAL;
	shiftPerRotation		: REAL;
	numberOfRevToDo			: REAL;
	directionSign			: REAL;
	*)
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
IF cmd.Stop THEN
	distep_PseMotor:= 3000;	
END_IF

IF (NOT enable) AND state.moveActive THEN
	cmd.Stop:= TRUE;	
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(*decode positions with given ratio*)
// parameter 28
numerator		:= 400.0;
// parameter 30
denominator		:= 400.0;
// from motor manual - count number of steps per 1 rotation
numberOfStepsPerRev := 400.0 * (denominator/numerator);
// use user scaling parameters
shiftPerRotation := UINT_TO_REAL(Param.ratioMillimeters)/UINT_TO_REAL(Param.ratioRotations);
IF Param.direction THEN directionSign := -1.0; ELSE directionSign := 1.0; END_IF

IF Param.ratioMillimeters <> 0 AND param.ratioRotations <> 0 THEN
	state.actualPos_mm := ((state.actualPos / numberOfStepsPerRev) * shiftPerRotation) * directionSign;
	
	setPositionWork			:= REAL_TO_DINT((param.workPos * directionSign / shiftPerRotation) * numberOfStepsPerRev);
	setPositionHome			:= REAL_TO_DINT((param.homePos * directionSign / shiftPerRotation) * numberOfStepsPerRev);	
ELSE
	state.errorType.InvalidRatio:= TRUE;
	distep_PseMotor:= 5000;
END_IF


IF ABS(state.actualPos_mm - param.workPos) < 0.25 			THEN	state.inWorkPosition:= TRUE; 			ELSE state.inWorkPosition:= FALSE;			END_IF
IF ABS(state.actualPos_mm - param.homePos) < 0.25 			THEN	state.inHomePosition:= TRUE;	 		ELSE state.inHomePosition:= FALSE;			END_IF

IF state.error THEN
	distep_PseMotor:= 5000;	
END_IF

IF (NOT state.error) THEN
	cmd.AckError := FALSE;
END_IF

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################### *)
CASE distep_PseMotor OF

(* ##################################################### *)
0:
TON_HomeFailed.IN := FALSE;
IF enable AND (NOT alarm) THEN
	clr_Cmd ();
	output.ControlWord:= 0;
	distep_PseMotor:= 100;	
END_IF
	
(* #################################################################### *)
(* ##################################################### *)
100:
output.RequestIdent:= NO_REQUEST;
IF cmd.Home 			THEN	distep_PseMotor:= 200;	END_IF
IF cmd.ServiceHome 		THEN	distep_PseMotor:= 300;	END_IF
IF cmd.JogPositive 		THEN	distep_PseMotor:= 500;	END_IF
IF cmd.JogNegative 		THEN	distep_PseMotor:= 600;	END_IF
IF cmd.MoveAbsolute 	THEN	distep_PseMotor:= 1000;	END_IF
IF cmd.SetDirection 	THEN	distep_PseMotor:= 1500; state.DirectionSetupDone := FALSE;	END_IF
IF cmd.SetStopReaction 	THEN	distep_PseMotor:= 1700;	END_IF
IF cmd.SaveParam	 	THEN	distep_PseMotor:= 1800;	END_IF


(* #################################################################### *)
(* ##################################################### *)
200:
//cmd.Home			:= FALSE;
output.RequestIdent := MODIFY_PARAM_DWORD;
output.Param 		:= ACTUAL_VALUE_10;
output.ParamValue 	:= 0; // set ActPosition as 0
state.AfterHoming:= FALSE;
distep_PseMotor:= 210; 	

(* ##################################################### *)
210:
IF state.error THEN
	distep_PseMotor:= 5000;	
ELSIF input.ResponseIdent = TRANSFER_PARAM_DWORD THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 220;
ELSIF input.ResponseIdent = NO_RESPONSE THEN	
	(* Wait for response + timeout to reset steps*) 
	TON_HomeFailed.PT := T#1S;
	TON_HomeFailed.IN := TRUE;
	IF TON_HomeFailed.Q THEN
		state.errorType.HomeFailed := TRUE;
		distep_PseMotor:= 5000;
	ELSE
		// Save new home
		IF state.actualPos_mm = 0 THEN
			distep_PseMotor:= 1800;
		END_IF
	END_IF	
ELSIF input.ResponseIdent = CANNOT_PROCESS_REQ THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 5000;
END_IF

(* ##################################################### *)
220:
output.RequestIdent := MODIFY_PARAM_WORD;
output.Param 		:= DELIVERY_STATE_113;
output.ParamValue 	:= 1; // save params to eeprom
distep_PseMotor:= 230; 	

(* ##################################################### *)
230:
IF state.error THEN
	distep_PseMotor:= 5000;	
ELSIF input.ResponseIdent = TRANSFER_PARAM_WORD AND input.ParamValue <> 0 THEN
	distep_PseMotor:= 240;
ELSIF input.ResponseIdent = NO_RESPONSE THEN	
	(* Wait for response *)
ELSIF input.ResponseIdent = CANNOT_PROCESS_REQ THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 5000;
END_IF

(* ##################################################### *)
240:
IF input.ParamValue = 1 THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 0;
END_IF



(* #################################################################### *)
(* ##################################################### *)
// cmd.ServiceHome
300:
output.RequestIdent := MODIFY_PARAM_DWORD;
output.Param 		:= ACTUAL_VALUE_10;
output.ParamValue 	:= 0; // set ActPosition as 0
distep_PseMotor:= 310;

(* ##################################################### *)
310:
IF state.error THEN
	distep_PseMotor:= 5000;	
ELSIF input.ResponseIdent = TRANSFER_PARAM_DWORD THEN
	output.RequestIdent:= NO_REQUEST;
	cmd.ServiceHome:= FALSE;
	distep_PseMotor:= 0;
ELSIF (ABS (state.actualPos_mm - 0) < 0.2) AND cmd.ServiceHome  THEN
	output.RequestIdent:= NO_REQUEST;
	cmd.ServiceHome:= FALSE;
	distep_PseMotor:= 0;
ELSIF (NOT cmd.ServiceHome) THEN
	output.RequestIdent:= NO_REQUEST;
	cmd.ServiceHome:= FALSE;
	distep_PseMotor:= 0;
ELSIF (input.ResponseIdent = NO_RESPONSE) AND cmd.ServiceHome THEN	
	(* Wait for response *)
ELSIF input.ResponseIdent = CANNOT_PROCESS_REQ THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 5000;
END_IF

(* #################################################################### *)
(* ##################################################### *)
// cmd.JogPositive
500:
IF NOT Param.direction THEN output.ControlWord := 2#0001_0001_1000; ELSE output.ControlWord := 2#0010_0001_1000; END_IF

IF state.error THEN
	distep_PseMotor:= 5000;	
(*ELSIF state.actualPos_mm >= param.posMoveLimit THEN
	cmd.JogPositive:= FALSE;
	output.ControlWord := 0;
	distep_PseMotor:= 0;*)
ELSIF (NOT cmd.JogPositive) THEN
	output.ControlWord := 0;
	distep_PseMotor:= 0;
ELSIF cmd.JogNegative THEN
	output.ControlWord := 0;
	distep_PseMotor:= 0;
END_IF

(* #################################################################### *)
(* ##################################################### *)
// cmd.JogNegative
600:
IF NOT Param.direction THEN output.ControlWord := 2#0010_0001_1000; ELSE output.ControlWord := 2#0001_0001_1000; END_IF

IF state.error THEN
	distep_PseMotor:= 5000;	
ELSIF (NOT cmd.JogNegative) THEN
	output.ControlWord := 0;
	distep_PseMotor:= 0;
ELSIF cmd.JogPositive THEN
	output.ControlWord := 0;
	distep_PseMotor:= 0;
END_IF

(* #################################################################### *)
(* ##################################################### *)
// cmd.MoveAbsolute
1000:
IF state.error THEN
	distep_PseMotor:= 5000;	
END_IF
IF (setTargetPosition <> diActualPos) THEN
	output.TargetPosition:= setTargetPosition;
	output.ControlWord:= 2#0000_0101_0100;
	state.inPosition:= FALSE;
	IF (NOT state.inPosition) THEN
		distep_PseMotor:= 1010;	
	END_IF
ELSE
	distep_PseMotor:= 1010;
END_IF

(* ##################################################### *)
1010:
//wDeltaTargetPos:= ABS(param.targetPos - state.actualPos);
TON_WaitForMoveAbs(IN:= FALSE, PT:= , Q=> , ET=> );
TON_CheckPosition(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForMoveAbs.Q) AND (NOT TON_CheckPosition.Q) THEN
	distep_PseMotor:= 1020;	
END_IF

(* ##################################################### *)
1020:
TON_WaitForMoveAbs(IN:= TRUE, PT:= T#240S, Q=> , ET=> );

IF (ABS(setTargetPosition - diActualPos) < 10) THEN
	xPositionOK:= TRUE;		
ELSE
	xPositionOK:= FALSE;	
END_IF
TON_CheckPosition(IN:= xPositionOK, PT:= T#2S, Q=> , ET=> );

IF state.error THEN
	distep_PseMotor:= 5000;	
ELSIF state.inPosition AND (ABS(setTargetPosition - diActualPos) < 10) THEN
	output.ControlWord:= 0;	
	cmd.MoveAbsolute:= FALSE;
	distep_PseMotor:= 0;
ELSIF TON_CheckPosition.Q THEN
	output.ControlWord:= 0;	
	cmd.MoveAbsolute:= FALSE;
	distep_PseMotor:= 0;
ELSIF TON_WaitForMoveAbs.Q  AND ((NOT state.inPosition) OR (NOT xPositionOK)) THEN
	output.ControlWord:= 0;	
	cmd.MoveAbsolute:= FALSE;
	distep_PseMotor:= 0;
END_IF


(* #################################################################### *)
(* ##################################################### *)
// cmd.SetDirection
1500:
//output.RequestIdent := MODIFY_PARAM_WORD;
//output.Param 		:= DIRECTION_26;
//output.ParamValue 	:= BOOL_TO_UDINT (Param.direction);
//cmd.SetDirection 	:= FALSE;
//distep_PseMotor		:= 1510; 	

(* ##################################################### *)
1510:


// DO NOT WORK


//IF state.error THEN
//	distep_PseMotor:= 5000;	
//ELSIF input.ResponseIdent = TRANSFER_PARAM_WORD THEN
//	output.RequestIdent:= NO_REQUEST;
//	distep_PseMotor:= 0;
//	state.DirectionSetupDone := TRUE;
//ELSIF input.ResponseIdent = NO_RESPONSE AND cmd.SetDirection THEN	
//	(* Wait for response *)
//ELSIF (NOT cmd.SetDirection) THEN
//	output.RequestIdent:= NO_REQUEST;
//	distep_PseMotor:= 0;
//ELSIF input.ResponseIdent = CANNOT_PROCESS_REQ THEN
//	output.RequestIdent:= NO_REQUEST;
//	distep_PseMotor:= 5000;
//END_IF

//output.RequestIdent:= NO_REQUEST;
//distep_PseMotor:= 0;
//state.DirectionSetupDone := TRUE;


(* #################################################################### *)
(* ##################################################### *)
// cmd.SetStopReaction
1700:
output.RequestIdent := MODIFY_PARAM_WORD;
output.Param := CONNECTION_FAILURE_118;
output.ParamValue := INT_TO_UDINT(PSE_ABORT_MOVEMENT);  		// Abort any movement
distep_PseMotor:= 1710;

(* ##################################################### *)
1710:
IF state.error THEN
	distep_PseMotor:= 5000;	
ELSIF input.ResponseIdent = TRANSFER_PARAM_WORD THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 0;
ELSIF input.ResponseIdent = NO_RESPONSE THEN	
	(* Wait for response *)
ELSIF input.ResponseIdent = CANNOT_PROCESS_REQ THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 5000;
END_IF

(* #################################################################### *)
(* ##################################################### *)
// cmd.SaveParam
1800:
output.RequestIdent := MODIFY_PARAM_WORD;
output.Param := DELIVERY_STATE_113;
output.ParamValue := 1;  		// Abort any movement
state.AfterHoming:= TRUE;
distep_PseMotor:= 1810;

(* ##################################################### *)
1810:
IF state.error THEN
	distep_PseMotor:= 5000;	
ELSIF input.ResponseIdent = TRANSFER_PARAM_WORD THEN
	output.RequestIdent:= NO_REQUEST;
	cmd.SaveParam:= FALSE;
	distep_PseMotor:= 0;
ELSIF (input.ResponseIdent = NO_RESPONSE) AND cmd.SaveParam THEN	
	(* Wait for response *)
ELSIF (NOT cmd.SaveParam) THEN
	output.RequestIdent:= NO_REQUEST;
	cmd.SaveParam:= FALSE;
	distep_PseMotor:= 0;
ELSIF input.ResponseIdent = CANNOT_PROCESS_REQ THEN
	output.RequestIdent:= NO_REQUEST;
	distep_PseMotor:= 5000;
END_IF


(* #################################################################### *)
(* ##################################################### *)
3000:
cmd.Stop:= FALSE;
output.ControlWord:= 0;
IF state.error THEN
	distep_PseMotor:= 5000;	
ELSE
	distep_PseMotor:= 0;
END_IF


(* #################################################################### *)
(* ##################################################### *)
5000:
output.ControlWord:= 0;
output.RequestIdent:= NO_REQUEST;
output.TargetPosition:= 0;
IF cmd.AckError THEN
	cmd.AckError := FALSE;
	state.errorType.HomeFailed	:= FALSE;
	state.errorType.InvalidRatio:= FALSE;
	output.TargetPosition:= input.ActualPosition;
	// send cmd to run to current pos, it is just to reset errors on the motor status word
	output.ControlWord:= 2#0000_0101_0100;
	
	state.errorType.DragError				:= FALSE;
	state.errorType.TemperatureExceeded		:= FALSE;
	state.errorType.GeneralError			:= FALSE;
	state.errorType.PositioningError		:= FALSE;
	state.errorType.ManualDisplacement		:= FALSE;
	state.errorType.IncorrectTargetValue	:= FALSE;
	state.errorType.MotorPowerMissing		:= FALSE;
	state.errorType.PositiveRangeLimit		:= FALSE;
	state.errorType.NegativeRangeLimit 		:= FALSE;
	state.errorType.HomeFailed				:= FALSE;
	
	distep_PseMotor:= 0;
ELSIF (NOT state.error) THEN
	cmd.AckError := FALSE;
	distep_PseMotor:= 0;
END_IF

END_CASE

TON_HomeFailed();
