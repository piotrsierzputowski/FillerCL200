__METADATA__
{
  "v3Meta": {
    "objectGuid": "8e2c9923-6f21-464b-88d8-98757f9902bd",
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
FUNCTION_BLOCK FB_POS_VALVE
VAR_INPUT
	active			: BOOL;
	param			: POS_VALVE_PARAM;
	actPosition1		: WORD;
	actPosition2		: WORD;
	statusWord			: WORD;
	PQI_Input			: WORD;
	port				: INT;
	actDose				: REAL;
END_VAR
VAR_IN_OUT
	
END_VAR
VAR_OUTPUT
	state			: POS_VALVE_STATE;
	outputPosition1	: WORD;
	outputPosition2	: WORD;
	
END_VAR
VAR
	xSetPosition			: BOOL;
	xCloseValve				: BOOL;
	xOpenValve				: BOOL;
	xStartDosing			: BOOL;
	
	Delay					: TON;
	sw				: POS_VALVE_statusWord;
	xActive			: BOOL;
	
	TON_maxTime		: TON;
	timeMax			: TIME;
	checking_On		: BOOL;
	
	setPosTemp			: aReal_as_byte;
	actPosTemp			: aByte_as_real;
	
	di_step_POS_VALVE	: INT;
	
	out1			: WORD;
	out2			: WORD;
	
	xClosingValve	: BOOL;
END_VAR
__IMPLEMENTATION__
state.distep:= di_step_POS_VALVE;
state.xCloseValve:= xCloseValve;
state.xClosingValve:= xClosingValve;

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
handle_statusWord();

(* ###################################################################################################################### *)

IF port=1 OR port=3 THEN
	state.deviceAvailable:=PQI_Input.5;
ELSE
	state.deviceAvailable:=PQI_Input.13;
END_IF

(* ###################################################################################################################### *)
IF (actPosTemp.rRealValue > setPosTemp.rRealValue - 3 AND actPosTemp.rRealValue < setPosTemp.rRealValue + 3) OR
	((xCloseValve OR xClosingValve) AND (actPosTemp.rRealValue < 3)) THEN
	state.posOk := TRUE;
ELSE
	state.posOk := FALSE;
END_IF

timeMax:=REAL_TO_TIME(param.maxTime * 1000);

TON_maxTime(IN:= NOT state.posOk AND checking_On, PT:= timeMax, Q=> , ET=> );
IF param.maxTime<>0 AND TON_maxTime.Q THEN
	checking_On:=FALSE;
	state.posErr:= TRUE;	
END_IF
IF state.posOK THEN
	checking_On := FALSE;
	state.posErr:=FALSE;
END_IF

(* ###################################################################################################################### *)
(*IF active THEN
	setPosTemp.rRealValue:=param.setPosition;
	outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
	outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
ELSE
	outputPosition1:=0;
	outputPosition2:=0;
END_IF*)
(* ###################################################################################################################### *)

actPosTemp.abyte[1]:=WORD_TO_BYTE(actPosition2);
actPosTemp.abyte[0]:=WORD_TO_BYTE(SHR(actPosition2,8));
actPosTemp.abyte[3]:=WORD_TO_BYTE(actPosition1);
actPosTemp.abyte[2]:=WORD_TO_BYTE(SHR(actPosition1,8));

state.actPosition:=(actPosTemp.rRealValue);

IF state.actPosition > 100 THEN
	state.actPosition:=100;
END_IF
IF state.actPosition < 0 THEN
	state.actPosition:=0;
END_IF

(* ###################################################################################################################### *)
IF active THEN
	IF setPosTemp.rRealValue > 100.0 THEN
		setPosTemp.rRealValue:=100.0;
	END_IF
			
	IF setPosTemp.rRealValue < 13.0 AND (NOT xClosingValve) THEN
		setPosTemp.rRealValue := 13.0;
	END_IF
ELSE
IF setPosTemp.rRealValue > 100.0 THEN
	setPosTemp.rRealValue:=100.0;
END_IF
		
	IF setPosTemp.rRealValue < 13.0 AND (NOT xClosingValve) THEN
		setPosTemp.rRealValue := 13.0;
	END_IF
END_IF
		
outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);

(* ###################################################################################################################### *)

CASE di_step_POS_VALVE OF
(* ###################################################################################################################### *)

	0: IF xSetPosition THEN
			di_step_POS_VALVE:=120;
			xSetPosition:=FALSE;
		END_IF
		IF xOpenValve THEN
			di_step_POS_VALVE:=200;
			xOpenValve:=FALSE;
		END_IF
		IF xCloseValve THEN
			di_step_POS_VALVE:=300;
			xCloseValve:=FALSE;
		END_IF
		IF xStartDosing THEN
			di_step_POS_VALVE:=400;
			xStartDosing:=FALSE;
		END_IF
(* ###################################################################################################################### *)

	100:
		setPosTemp.rRealValue:=param.workPosition+10;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
		//outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
		Delay(IN:=FALSE);
		di_step_POS_VALVE:=110;
		
(* ###################################################################################################################### *)

	110:
		Delay(IN:=TRUE,PT:=T#100MS);
		IF Delay.Q AND state.posok THEN
			di_step_POS_VALVE:=120;	
		ELSIF state.posErr OR state.commErr OR state.error THEN
			di_step_POS_VALVE:=0;
		END_IF
		
(* ###################################################################################################################### *)

	120:
		setPosTemp.rRealValue:=param.workPosition;
		//setPosTemp.rRealValue:=param.workPosition;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
		IF state.posOk THEN
			di_step_POS_VALVE:=0;
		ELSIF state.posErr THEN
			di_step_POS_VALVE:=0;
		ELSIF xOpenValve THEN
			di_step_POS_VALVE:=0;
		ELSIF xCloseValve  THEN
			di_step_POS_VALVE:=0;
		END_IF
		
(* ###################################################################################################################### *)

	200:
		setPosTemp.rRealValue:=100.0;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
		//outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
		
		IF state.posOk THEN
			di_step_POS_VALVE:=0;
		ELSIF state.posErr OR state.commErr OR state.error THEN
			di_step_POS_VALVE:=0;
		END_IF
		
		//setPosTemp.rRealValue:=100.0;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
	300:
		setPosTemp.rRealValue:=0.0;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
		//outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
		
		IF state.posOk THEN
			di_step_POS_VALVE:=0;
		ELSIF state.posErr OR state.commErr OR state.error THEN
			di_step_POS_VALVE:=0;
		END_IF
		
(* ###################################################################################################################### *)
	
	400:
		setPosTemp.rRealValue:=param.Dosing_phase1_pos;//param.setPosition;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
		//outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
		IF actDose >= param.Dosing_phase1*param.setDose THEN
			di_step_POS_VALVE:=410;
		ELSIF NOT xStartDosing THEN
			di_step_POS_VALVE:=0;
		ELSIF state.posErr OR state.commErr OR state.error THEN
			di_step_POS_VALVE:=0;
		END_IF
		
(* ###################################################################################################################### *)

	410:
		setPosTemp.rRealValue:=param.Dosing_phase2_pos;//param.setPosition;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
		//outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
		IF actDose >= param.Dosing_phase2*param.setDose THEN
			di_step_POS_VALVE:=420;
		ELSIF NOT xStartDosing THEN
			di_step_POS_VALVE:=0;
		ELSIF state.posErr OR state.commErr OR state.error THEN
			di_step_POS_VALVE:=0;
		END_IF
		
		//setPosTemp.rRealValue:=0.0;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
	420:
		setPosTemp.rRealValue:=param.Dosing_phase3_pos;//param.setPosition;
		//outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
	
		IF NOT xStartDosing THEN
			di_step_POS_VALVE:=0;
		ELSIF state.posErr OR state.commErr OR state.error THEN
			di_step_POS_VALVE:=0;
		END_IF
	
(* ###################################################################################################################### *)
	
	5000:
		setPosTemp.rRealValue:=0.0;
		//outputPosition1:=SHL(BYTE_TO_WORD(setPosTemp.abyte[2]),8) OR BYTE_TO_WORD(setPosTemp.abyte[3]);
		//outputPosition2:=SHL(BYTE_TO_WORD(setPosTemp.abyte[0]),8) OR BYTE_TO_WORD(setPosTemp.abyte[1]);
		
		di_step_POS_VALVE:=0;
	
END_CASE
