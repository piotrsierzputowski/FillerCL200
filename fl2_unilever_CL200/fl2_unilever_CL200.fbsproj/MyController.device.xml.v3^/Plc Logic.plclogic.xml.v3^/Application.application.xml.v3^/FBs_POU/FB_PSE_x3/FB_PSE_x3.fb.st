__METADATA__
{
  "v3Meta": {
    "objectGuid": "35200d4f-96d1-47b2-890e-8d3abe0eabdb",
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
FUNCTION_BLOCK FB_PSE_x3
VAR_INPUT
	enable						: BOOL;
	Jog_Cw						: BOOL;
	Jog_Ccw						: BOOL;
	JogL_Cw						: BOOL;
	JogL_Ccw					: BOOL;
	JogM_Cw						: BOOL;
	JogM_Ccw					: BOOL;
	JogR_Cw						: BOOL;
	JogR_Ccw					: BOOL;
	
	Move_Execute				: BOOL;
	Man_Move_Run				: BOOL;
	Man_Move_Stop				: BOOL;
	param						: PSE_x3_PARAM;
END_VAR
VAR_IN_OUT	
	PSE_Adj_CentrL				: PSE_MOTOR;
	PSE_Adj_CentrM				: PSE_MOTOR;
	PSE_Adj_CentrR				: PSE_MOTOR;
END_VAR
VAR_OUTPUT
	state						: PSE_x3_STATE;
END_VAR
VAR
	distep_PSE325_x3			: DINT:= 0;	
	xStartMoveTarget			: BOOL;
	xStartMoveHome				: BOOL;
	xStartMoveChangeOver		: BOOL;


	TON_WaitForStartMove		: TON;
	xStartCentrL				: BOOL;
	xStartCentrM				: BOOL;
	xStartCentrR				: BOOL;
	
	R_Trig_Jog					: R_TRIG;
	
	xIntJog_Cw					: BOOL;
	xIntJog_Cww					: BOOL;
	TON_JogMove					: TON;
	iCntMoveJog					: INT;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################# *)
state.err:=  state.errStartCentrL OR state.errStartCentrM OR state.errStartCentrR OR state.errDiff OR state.errPowerMissing OR
				PSE_Adj_CentrL.state.error OR PSE_Adj_CentrM.state.error OR PSE_Adj_CentrR.state.error;
				
(* ############################################################################################################# *)
state.actPosL:= REAL_TO_WORD(PSE_Adj_CentrL.state.actualPos_mm);
state.actPosM:= REAL_TO_WORD(PSE_Adj_CentrM.state.actualPos_mm);
state.actPosR:= REAL_TO_WORD(PSE_Adj_CentrR.state.actualPos_mm);

state.actualPosL_mm	:= PSE_Adj_CentrL.state.actualPos_mm;
state.actualPosM_mm	:= PSE_Adj_CentrM.state.actualPos_mm;
state.actualPosR_mm	:= PSE_Adj_CentrR.state.actualPos_mm;

state.actualPos_mm:= state.actualPosM_mm;

IF (ABS(PSE_Adj_CentrL.state.actualPos_mm - param.targetPos) < param.margin) AND 
	 (ABS(PSE_Adj_CentrM.state.actualPos_mm - param.targetPos) < param.margin) AND
		(ABS(PSE_Adj_CentrR.state.actualPos_mm - param.targetPos) < param.margin) THEN
	state.onPosition:= TRUE;
ELSE
	state.onPosition:= FALSE;
END_IF

IF (ABS(PSE_Adj_CentrL.state.actualPos_mm - param.homePos) < param.margin) AND 
	 (ABS(PSE_Adj_CentrM.state.actualPos_mm - param.homePos) < param.margin) AND
		(ABS(PSE_Adj_CentrR.state.actualPos_mm - param.homePos) < param.margin) THEN
	state.onHomePosition:= TRUE;
ELSE
	state.onHomePosition:= FALSE;
END_IF


state.posDifferenceLM:= ABS(PSE_Adj_CentrL.state.actualPos_mm - PSE_Adj_CentrM.state.actualPos_mm);
state.posDifferenceLR:= ABS(PSE_Adj_CentrL.state.actualPos_mm - PSE_Adj_CentrR.state.actualPos_mm);
state.posDifferenceMR:= ABS(PSE_Adj_CentrM.state.actualPos_mm - PSE_Adj_CentrR.state.actualPos_mm);

IF (state.posDifferenceLM > state.posDifferenceLR) THEN
	IF (state.posDifferenceLM > state.posDifferenceMR) THEN
		state.posDifference:= state.posDifferenceLM;
	ELSE
		IF (state.posDifferenceMR > state.posDifferenceLM) THEN
			state.posDifference:= state.posDifferenceMR;	
		ELSE
			state.posDifference:= state.posDifferenceLM;
		END_IF
	END_IF	
ELSE
	IF (state.posDifferenceLR > state.posDifferenceMR) THEN
		state.posDifference:= state.posDifferenceLR;
	ELSE
		IF (state.posDifferenceMR > state.posDifferenceLM) THEN
			state.posDifference:= state.posDifferenceMR;
		ELSE
			state.posDifference:= state.posDifferenceLM;
		END_IF		
	END_IF
END_IF

//state.posDifference:= ABS(PSE_Adj_CentrL.state.actualPos_mm - PSE_Adj_CentrR.state.actualPos_mm);


(* ############################################################################################################# *)
R_Trig_Jog(CLK:= (Jog_Cw OR Jog_Ccw) OR (JogL_Cw OR JogL_Ccw) OR (JogM_Cw OR JogM_Ccw) OR (JogR_Cw OR JogR_Ccw), Q=> );

IF R_Trig_Jog.Q THEN
	state.errStartCentrL:= FALSE;
	state.errStartCentrM:= FALSE;	
	state.errStartCentrR:= FALSE;
	state.errDiff:= FALSE;
END_IF

(* ############################################################################################################# *)
PSE_Adj_CentrL.drive.jogCw	:= JogL_Cw OR Jog_Cw OR xIntJog_Cw;
PSE_Adj_CentrL.drive.jogCcw	:= JogL_Ccw OR Jog_Ccw OR xIntJog_Cww;

PSE_Adj_CentrM.drive.jogCw	:= JogM_Cw OR Jog_Cw OR xIntJog_Cw;
PSE_Adj_CentrM.drive.jogCcw	:= JogM_Ccw OR Jog_Ccw OR xIntJog_Cww;

PSE_Adj_CentrR.drive.jogCw	:= JogR_Cw OR Jog_Cw OR xIntJog_Cw;
PSE_Adj_CentrR.drive.jogCcw	:= JogR_Ccw OR Jog_Ccw OR xIntJog_Cww;


(* ############################################################################################################# *)
//IF (NOT state.runing) AND (NOT xStartMoveTarget) THEN
IF (NOT state.runing) AND (NOT xStartMoveTarget) THEN
	PSE_Adj_CentrL.param.workPos 	:= param.targetLPos;
	PSE_Adj_CentrM.param.workPos 	:= param.targetLPos;
	PSE_Adj_CentrR.param.workPos	:= param.targetRPos;
ELSE
	PSE_Adj_CentrL.param.workPos	:= param.targetPos;
	PSE_Adj_CentrM.param.workPos	:= param.targetPos;
	PSE_Adj_CentrR.param.workPos	:= param.targetPos;
END_IF


(* ############################################################################################################# *)
(* ############################################################################################################# *)

(* ################################################# *)
(* ################################################# *)
CASE distep_PSE325_x3 OF

(* ################################################# *)
0:
xIntJog_Cw:= FALSE;
xIntJog_Cww:= FALSE;
IF (xStartMoveTarget OR xStartMoveHome) THEN
	IF enable AND (NOT PSE_Adj_CentrL.state.powerMissing) AND (NOT PSE_Adj_CentrM.state.powerMissing) AND (NOT PSE_Adj_CentrR.state.powerMissing) THEN
		distep_PSE325_x3:= 10;
	ELSE
		IF (iCntMoveJog < 3) THEN
			state.runing:= TRUE;
			distep_PSE325_x3:= 500;
		ELSE
			IF PSE_Adj_CentrL.state.powerMissing OR PSE_Adj_CentrM.state.powerMissing OR PSE_Adj_CentrR.state.powerMissing THEN
				state.errPowerMissing:= TRUE;
			END_IF
			xStartMoveTarget:= FALSE;	
			xStartMoveHome:= FALSE;
			distep_PSE325_x3:= 2000;
		END_IF
	END_IF	
END_IF

(* ################################################# *)
10:
state.runing:= TRUE;
IF state.onPosition AND xStartMoveTarget THEN
	distep_PSE325_x3:= 1000;
ELSIF state.onHomePosition AND xStartMoveHome THEN
	distep_PSE325_x3:= 1000;
ELSE
	distep_PSE325_x3:= 20;
END_IF

(* ################################################# *)
20:
TON_WaitForStartMove(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForStartMove.Q) THEN
	xStartCentrL:= FALSE;
	xStartCentrM:= FALSE;
	xStartCentrR:= FALSE;
	PSE_Adj_CentrL.drive.clr_Error ();
	PSE_Adj_CentrM.drive.clr_Error ();
	PSE_Adj_CentrR.drive.clr_Error();
	distep_PSE325_x3:= 30;	
END_IF

(* ################################################# *)
30:
TON_WaitForStartMove(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
IF xStartMoveTarget THEN
	PSE_Adj_CentrL.param.workPos:= param.targetPos;
	PSE_Adj_CentrR.param.workPos:= param.targetPos;
	PSE_Adj_CentrR.param.workPos:= param.targetPos;
	PSE_Adj_CentrL.drive.moveWorkPostion ();
	PSE_Adj_CentrM.drive.moveWorkPostion ();
	PSE_Adj_CentrR.drive.moveWorkPostion();
END_IF
IF xStartMoveHome THEN
	PSE_Adj_CentrL.drive.moveHomePosition ();
	PSE_Adj_CentrM.drive.moveHomePosition ();
	PSE_Adj_CentrR.drive.moveHomePosition();
END_IF
IF PSE_Adj_CentrL.state.moveActive THEN	xStartCentrL:= TRUE;	END_IF
IF PSE_Adj_CentrM.state.moveActive THEN	xStartCentrM:= TRUE;	END_IF
IF PSE_Adj_CentrR.state.moveActive THEN	xStartCentrR:= TRUE;	END_IF

IF xStartCentrL AND xStartCentrM AND xStartCentrR THEN
	distep_PSE325_x3:= 40;
ELSIF (state.posDifference > param.maxDiff) THEN
	state.errDiff:= TRUE;
	distep_PSE325_x3:= 2000;
ELSIF TON_WaitForStartMove.Q THEN
	IF (NOT xStartCentrL) THEN	state.errStartCentrL:= TRUE; END_IF
	IF (NOT xStartCentrM) THEN	state.errStartCentrM:= TRUE; END_IF
	IF (NOT xStartCentrR) THEN	state.errStartCentrR:= TRUE; END_IF
	distep_PSE325_x3:= 2000;	
END_IF

(* ################################################# *)
40:
TON_WaitForStartMove(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForStartMove.Q) THEN
	distep_PSE325_x3:= 50;	
END_IF

(* ################################################# *)
50:
TON_WaitForStartMove(IN:= TRUE, PT:= T#120S, Q=> , ET=> );

IF xStartMoveTarget THEN
	PSE_Adj_CentrL.param.workPos:= param.targetPos;
	PSE_Adj_CentrR.param.workPos:= param.targetPos;
	PSE_Adj_CentrR.param.workPos:= param.targetPos;
END_IF

IF (NOT PSE_Adj_CentrL.state.moveActive) AND (NOT PSE_Adj_CentrM.state.moveActive) AND (NOT PSE_Adj_CentrR.state.moveActive) THEN
	distep_PSE325_x3:= 60;
ELSIF (state.posDifference > param.maxDiff) THEN
	state.errDiff:= TRUE;
	distep_PSE325_x3:= 2000;
ELSIF TON_WaitForStartMove.Q THEN
	state.errStartCentrL:= TRUE;
	state.errStartCentrM:= TRUE;
	state.errStartCentrR:= TRUE;
	distep_PSE325_x3:= 2000;	
END_IF

(* ################################################# *)
60:
IF state.onPosition AND xStartMoveTarget THEN
	distep_PSE325_x3:= 1000;	
ELSIF state.onHomePosition AND xStartMoveHome THEN
	distep_PSE325_x3:= 1000;	
ELSE
	state.errStartCentrL:= TRUE;
	state.errStartCentrM:= TRUE;
	state.errStartCentrR:= TRUE;
	distep_PSE325_x3:= 2000;	
END_IF

(* ################################################# *)
(* ################################################# *)
// Power missing
500:
PSE_Adj_CentrL.drive.clr_Error ();
PSE_Adj_CentrM.drive.clr_Error ();
PSE_Adj_CentrR.drive.clr_Error();
clrError ();
distep_PSE325_x3:= 510;	

(* ################################################# *)
510:
clrError ();
IF state.onPosition AND xStartMoveTarget THEN
	distep_PSE325_x3:= 1000;	
ELSIF state.onHomePosition AND xStartMoveHome THEN
	distep_PSE325_x3:= 1000;
ELSE 
	distep_PSE325_x3:= 520;
END_IF

(* ################################################# *)
520:
clrError ();
TON_JogMove(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_JogMove.Q) THEN
	distep_PSE325_x3:= 530;	
END_IF

(* ################################################# *)
530:
clrError ();
PSE_Adj_CentrL.drive.clr_Error ();
PSE_Adj_CentrM.drive.clr_Error ();
PSE_Adj_CentrR.drive.clr_Error();
xIntJog_Cww:= TRUE;
TON_JogMove(IN:= TRUE, PT:= T#2S, Q=> , ET=> );
IF TON_JogMove.Q THEN
	xIntJog_Cww:= FALSE;
	distep_PSE325_x3:= 540;		
END_IF

(* ################################################# *)
540:
clrError ();
xIntJog_Cww:= FALSE;
iCntMoveJog:= iCntMoveJog + 1;
distep_PSE325_x3:= 550;	

(* ################################################# *)
550:
distep_PSE325_x3:= 0;

(* ################################################# *)
(* ################################################# *)
1000:
state.runing:= FALSE;
state.done:= TRUE;
xStartMoveTarget:= FALSE;
xStartMoveHome:= FALSE;
xStartMoveChangeOver:= FALSE;
xIntJog_Cw:= FALSE;
xIntJog_Cww:= FALSE;
distep_PSE325_x3:= 0;

(* ################################################# *)
(* ################################################# *)
2000:
state.runing:= FALSE;
state.done:= FALSE;
xStartMoveTarget:= FALSE;
xStartMoveTarget:= FALSE;
xStartMoveHome:= FALSE;
xStartMoveChangeOver:= FALSE;
xIntJog_Cw:= FALSE;
xIntJog_Cww:= FALSE;
distep_PSE325_x3:= 0;


END_CASE

(* ############################################################################################################# *)
(* ############################################################################################################# *)
