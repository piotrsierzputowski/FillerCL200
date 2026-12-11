__METADATA__
{
  "v3Meta": {
    "objectGuid": "aaf95f57-df76-487e-a427-077c14c39858",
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
FUNCTION_BLOCK FB_PSE_x2
VAR_INPUT
	enable						: BOOL;
	Jog_Cw						: BOOL;
	Jog_Ccw						: BOOL;
	JogL_Cw						: BOOL;
	JogL_Ccw					: BOOL;
	JogR_Cw						: BOOL;
	JogR_Ccw					: BOOL;
	
	Move_Execute				: BOOL;
	Man_Move_Run				: BOOL;
	Man_Move_Stop				: BOOL;
	param						: PSE_x2_PARAM;
END_VAR
VAR_IN_OUT	
	PSE_Adj_CentrL				: PSE_MOTOR;
	PSE_Adj_CentrR				: PSE_MOTOR;
END_VAR
VAR_OUTPUT
	state						: PSE_x2_STATE;
END_VAR
VAR
	distep_PSE325_x2			: DINT:= 0;	
	xStartMoveTarget			: BOOL;

	TON_WaitForStartMove		: TON;
	xStartCentrL				: BOOL;
	xStartCentrR				: BOOL;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################# *)
state.err:=  state.errCentrL OR state.errCentrR OR state.errDiff;
(* ############################################################################################################# *)
state.actPosL:= REAL_TO_WORD(PSE_Adj_CentrL.state.actualPos_mm);
state.actPosR:= REAL_TO_WORD(PSE_Adj_CentrR.state.actualPos_mm);

state.actualPosL_mm	:= PSE_Adj_CentrL.state.actualPos_mm;
state.actualPosR_mm	:= PSE_Adj_CentrR.state.actualPos_mm;


IF (state.posDifference < param.maxDiff) THEN
	//state.actPos:= state.actPosL/10;
	state.actualPos_mm:= state.actualPosL_mm;
ELSE
	state.actPos:= 0;
END_IF



IF (ABS(PSE_Adj_CentrL.state.actualPos_mm - param.targetPos) < param.margin) AND 
		(ABS(PSE_Adj_CentrR.state.actualPos_mm - param.targetPos) < param.margin) THEN
	state.onPosition:= TRUE;
ELSE
	state.onPosition:= FALSE;
END_IF

state.posDifference:= ABS(PSE_Adj_CentrL.state.actualPos_mm - PSE_Adj_CentrR.state.actualPos_mm);

(* ############################################################################################################# *)
IF (JogL_Cw OR Jog_Cw OR JogL_Ccw OR Jog_Ccw OR JogR_Cw OR Jog_Cw OR JogR_Ccw OR Jog_Ccw) AND (state.errCentrL OR state.errCentrR) THEN
	state.errCentrL:= FALSE;
	state.errCentrR:= FALSE;	
END_IF

(* ############################################################################################################# *)
PSE_Adj_CentrL.drive.jogCw	:= JogL_Cw OR Jog_Cw;
PSE_Adj_CentrL.drive.jogCcw	:= JogL_Ccw OR Jog_Ccw;

PSE_Adj_CentrR.drive.jogCw	:= JogR_Cw OR Jog_Cw;
PSE_Adj_CentrR.drive.jogCcw	:= JogR_Ccw OR Jog_Ccw;


(* ############################################################################################################# *)
//IF (NOT state.runing) AND (NOT xStartMoveTarget) THEN
IF (NOT state.runing) AND (NOT xStartMoveTarget) THEN
	PSE_Adj_CentrL.param.workPos 	:= param.targetLPos;
	PSE_Adj_CentrR.param.workPos	:= param.targetRPos;
ELSE
	PSE_Adj_CentrL.param.workPos	:= param.targetPos;
	PSE_Adj_CentrR.param.workPos	:= param.targetPos;
END_IF


(* ############################################################################################################# *)
(* ############################################################################################################# *)

(* ################################################# *)
(* ################################################# *)
CASE distep_PSE325_x2 OF

(* ################################################# *)
0:
IF enable AND xStartMoveTarget  THEN
	distep_PSE325_x2:= 10;	
ELSE
	xStartMoveTarget:= FALSE;	
END_IF

(* ################################################# *)
10:
state.runing:= TRUE;
IF state.onPosition THEN
	distep_PSE325_x2:= 1000;	
ELSE
	distep_PSE325_x2:= 20;
END_IF

(* ################################################# *)
20:
TON_WaitForStartMove(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForStartMove.Q) THEN
	xStartCentrL:= FALSE;
	xStartCentrR:= FALSE;
	distep_PSE325_x2:= 30;	
END_IF

(* ################################################# *)
30:
TON_WaitForStartMove(IN:= TRUE, PT:= T#5S, Q=> , ET=> );
PSE_Adj_CentrL.drive.moveWorkPostion ();
PSE_Adj_CentrR.drive.moveWorkPostion();
IF PSE_Adj_CentrL.state.moveActive THEN	xStartCentrL:= TRUE;	END_IF
IF PSE_Adj_CentrR.state.moveActive THEN	xStartCentrR:= TRUE;	END_IF

IF xStartCentrL AND xStartCentrR THEN
	distep_PSE325_x2:= 40;
ELSIF (state.posDifference > param.maxDiff) THEN
	state.errDiff:= TRUE;
	distep_PSE325_x2:= 2000;
ELSIF TON_WaitForStartMove.Q THEN
	IF (NOT xStartCentrL) THEN	state.errCentrL:= TRUE; END_IF
	IF (NOT xStartCentrR) THEN	state.errCentrR:= TRUE; END_IF
	distep_PSE325_x2:= 2000;	
END_IF

(* ################################################# *)
40:
TON_WaitForStartMove(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForStartMove.Q) THEN
	distep_PSE325_x2:= 50;	
END_IF

(* ################################################# *)
50:
TON_WaitForStartMove(IN:= TRUE, PT:= T#120S, Q=> , ET=> );

IF (NOT PSE_Adj_CentrL.state.moveActive) AND (NOT PSE_Adj_CentrR.state.moveActive) THEN
	distep_PSE325_x2:= 60;
ELSIF (state.posDifference > param.maxDiff) THEN
	state.errDiff:= TRUE;
	distep_PSE325_x2:= 2000;
ELSIF TON_WaitForStartMove.Q THEN
	state.errCentrL:= TRUE;
	state.errCentrR:= TRUE;
	distep_PSE325_x2:= 2000;	
END_IF

(* ################################################# *)
60:
IF state.onPosition THEN
	distep_PSE325_x2:= 1000;	
ELSE
	state.errCentrL:= TRUE;
	state.errCentrR:= TRUE;
	distep_PSE325_x2:= 2000;	
END_IF



(* ################################################# *)
(* ################################################# *)
1000:
state.runing:= FALSE;
state.done:= TRUE;
xStartMoveTarget:= FALSE;
distep_PSE325_x2:= 0;

(* ################################################# *)
(* ################################################# *)
2000:
state.runing:= FALSE;
state.done:= FALSE;
xStartMoveTarget:= FALSE;
distep_PSE325_x2:= 0;


END_CASE

(* ############################################################################################################# *)
(* ############################################################################################################# *)
