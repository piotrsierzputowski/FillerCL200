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
(* Group of three PSE drives of the centring device (L/M/R): common move to param.targetPos or param.homePos.
   During a group move the difference of the actual positions must stay below param.maxDiff
   (checked before start and while moving). Single drives may be moved on their own outside a group move. *)
VAR_INPUT
	enable						: BOOL;
	Jog_Up						: BOOL;		// all three drives
	Jog_Down					: BOOL;
	JogL_Up						: BOOL;
	JogL_Down					: BOOL;
	JogM_Up						: BOOL;
	JogM_Down					: BOOL;
	JogR_Up						: BOOL;
	JogR_Down					: BOOL;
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
	rTargetPos					: REAL;
	TON_WaitForStartMove		: TON;
	xStartCentrL				: BOOL;
	xStartCentrM				: BOOL;
	xStartCentrR				: BOOL;
	R_Trig_Jog					: R_TRIG;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################# *)
state.err:= state.errCentrL OR state.errCentrM OR state.errCentrR OR state.errDiff OR state.errPowerMissing OR
				PSE_Adj_CentrL.state.error OR PSE_Adj_CentrM.state.error OR PSE_Adj_CentrR.state.error;
state.distep:= distep_PSE325_x3;

(* ############################################################################################################# *)
state.actualPosL_mm	:= PSE_Adj_CentrL.state.actualPos_mm;
state.actualPosM_mm	:= PSE_Adj_CentrM.state.actualPos_mm;
state.actualPosR_mm	:= PSE_Adj_CentrR.state.actualPos_mm;
state.actPosL:= REAL_TO_WORD(state.actualPosL_mm);
state.actPosM:= REAL_TO_WORD(state.actualPosM_mm);
state.actPosR:= REAL_TO_WORD(state.actualPosR_mm);
state.actualPos_mm:= state.actualPosM_mm;

state.onPosition:= (ABS(state.actualPosL_mm - param.targetPos) < param.margin) AND
					(ABS(state.actualPosM_mm - param.targetPos) < param.margin) AND
					(ABS(state.actualPosR_mm - param.targetPos) < param.margin);

state.onHomePosition:= (ABS(state.actualPosL_mm - param.homePos) < param.margin) AND
						(ABS(state.actualPosM_mm - param.homePos) < param.margin) AND
						(ABS(state.actualPosR_mm - param.homePos) < param.margin);

state.posDifferenceLM:= ABS(state.actualPosL_mm - state.actualPosM_mm);
state.posDifferenceLR:= ABS(state.actualPosL_mm - state.actualPosR_mm);
state.posDifferenceMR:= ABS(state.actualPosM_mm - state.actualPosR_mm);
state.posDifference:= MAX(MAX(state.posDifferenceLM, state.posDifferenceLR), state.posDifferenceMR);

(* ############################################################################################################# *)
// jog: Up = drive jogCcw, Down = drive jogCw
R_Trig_Jog(CLK:= Jog_Up OR Jog_Down OR JogL_Up OR JogL_Down OR JogM_Up OR JogM_Down OR JogR_Up OR JogR_Down);
IF R_Trig_Jog.Q THEN
	state.errCentrL:= FALSE;
	state.errCentrM:= FALSE;
	state.errCentrR:= FALSE;
	state.errDiff:= FALSE;
END_IF

PSE_Adj_CentrL.drive.jogCcw	:= JogL_Up OR Jog_Up;
PSE_Adj_CentrL.drive.jogCw	:= JogL_Down OR Jog_Down;
PSE_Adj_CentrM.drive.jogCcw	:= JogM_Up OR Jog_Up;
PSE_Adj_CentrM.drive.jogCw	:= JogM_Down OR Jog_Down;
PSE_Adj_CentrR.drive.jogCcw	:= JogR_Up OR Jog_Up;
PSE_Adj_CentrR.drive.jogCw	:= JogR_Down OR Jog_Down;

(* ############################################################################################################# *)
// work position: own target of each drive outside a group move, common target during a group move
IF (NOT state.runing) AND (NOT xStartMoveTarget) THEN
	PSE_Adj_CentrL.param.workPos 	:= param.targetLPos;
	PSE_Adj_CentrM.param.workPos 	:= param.targetMPos;
	PSE_Adj_CentrR.param.workPos	:= param.targetRPos;
ELSE
	PSE_Adj_CentrL.param.workPos	:= param.targetPos;
	PSE_Adj_CentrM.param.workPos	:= param.targetPos;
	PSE_Adj_CentrR.param.workPos	:= param.targetPos;
END_IF

IF xStartMoveTarget THEN
	rTargetPos:= param.targetPos;
ELSE
	rTargetPos:= param.homePos;
END_IF

(* ############################################################################################################# *)
CASE distep_PSE325_x3 OF

(* ################################################# *)
// wait for a group move command
0:
IF xStartMoveTarget OR xStartMoveHome THEN
	IF PSE_Adj_CentrL.state.powerMissing OR PSE_Adj_CentrM.state.powerMissing OR PSE_Adj_CentrR.state.powerMissing THEN
		state.errPowerMissing:= TRUE;
		distep_PSE325_x3:= 2000;
	ELSIF NOT enable THEN
		distep_PSE325_x3:= 2000;
	ELSE
		distep_PSE325_x3:= 10;
	END_IF
END_IF

(* ################################################# *)
// already in position? drives aligned?
10:
state.runing:= TRUE;
IF (state.onPosition AND xStartMoveTarget) OR (state.onHomePosition AND xStartMoveHome) THEN
	distep_PSE325_x3:= 1000;
ELSIF state.posDifference > param.maxDiff THEN
	state.errDiff:= TRUE;
	distep_PSE325_x3:= 2000;
ELSE
	distep_PSE325_x3:= 20;
END_IF

(* ################################################# *)
// clear errors only of drives that have one (clr_Error restarts the drive configuration)
20:
IF PSE_Adj_CentrL.state.error THEN	PSE_Adj_CentrL.drive.clr_Error();	END_IF
IF PSE_Adj_CentrM.state.error THEN	PSE_Adj_CentrM.drive.clr_Error();	END_IF
IF PSE_Adj_CentrR.state.error THEN	PSE_Adj_CentrR.drive.clr_Error();	END_IF
xStartCentrL:= FALSE;
xStartCentrM:= FALSE;
xStartCentrR:= FALSE;
TON_WaitForStartMove(IN:= FALSE);
distep_PSE325_x3:= 30;

(* ################################################# *)
// start: command repeated only for drives that have not started yet (a drive may still be resetting / configuring)
30:
TON_WaitForStartMove(IN:= TRUE, PT:= T#5S);
IF PSE_Adj_CentrL.state.moveActive THEN
	xStartCentrL:= TRUE;
ELSIF NOT xStartCentrL THEN
	IF xStartMoveTarget THEN PSE_Adj_CentrL.drive.moveWorkPostion(); ELSE PSE_Adj_CentrL.drive.moveHomePosition(); END_IF
END_IF
IF PSE_Adj_CentrM.state.moveActive THEN
	xStartCentrM:= TRUE;
ELSIF NOT xStartCentrM THEN
	IF xStartMoveTarget THEN PSE_Adj_CentrM.drive.moveWorkPostion(); ELSE PSE_Adj_CentrM.drive.moveHomePosition(); END_IF
END_IF
IF PSE_Adj_CentrR.state.moveActive THEN
	xStartCentrR:= TRUE;
ELSIF NOT xStartCentrR THEN
	IF xStartMoveTarget THEN PSE_Adj_CentrR.drive.moveWorkPostion(); ELSE PSE_Adj_CentrR.drive.moveHomePosition(); END_IF
END_IF

IF xStartCentrL AND xStartCentrM AND xStartCentrR THEN
	TON_WaitForStartMove(IN:= FALSE);
	distep_PSE325_x3:= 50;
ELSIF state.posDifference > param.maxDiff THEN
	state.errDiff:= TRUE;
	distep_PSE325_x3:= 2000;
ELSIF TON_WaitForStartMove.Q THEN
	state.errCentrL:= NOT xStartCentrL;
	state.errCentrM:= NOT xStartCentrM;
	state.errCentrR:= NOT xStartCentrR;
	distep_PSE325_x3:= 2000;
END_IF

(* ################################################# *)
// moving: wait until all three have stopped
50:
TON_WaitForStartMove(IN:= TRUE, PT:= T#120S);
IF (NOT PSE_Adj_CentrL.state.moveActive) AND (NOT PSE_Adj_CentrM.state.moveActive) AND (NOT PSE_Adj_CentrR.state.moveActive) THEN
	distep_PSE325_x3:= 60;
ELSIF state.posDifference > param.maxDiff THEN
	state.errDiff:= TRUE;
	distep_PSE325_x3:= 2000;
ELSIF TON_WaitForStartMove.Q THEN
	state.errCentrL:= PSE_Adj_CentrL.state.moveActive;
	state.errCentrM:= PSE_Adj_CentrM.state.moveActive;
	state.errCentrR:= PSE_Adj_CentrR.state.moveActive;
	distep_PSE325_x3:= 2000;
END_IF

(* ################################################# *)
// check position
60:
IF (state.onPosition AND xStartMoveTarget) OR (state.onHomePosition AND xStartMoveHome) THEN
	distep_PSE325_x3:= 1000;
ELSE
	state.errCentrL:= ABS(state.actualPosL_mm - rTargetPos) >= param.margin;
	state.errCentrM:= ABS(state.actualPosM_mm - rTargetPos) >= param.margin;
	state.errCentrR:= ABS(state.actualPosR_mm - rTargetPos) >= param.margin;
	distep_PSE325_x3:= 2000;
END_IF

(* ################################################# *)
1000:
state.runing:= FALSE;
state.done:= TRUE;
xStartMoveTarget:= FALSE;
xStartMoveHome:= FALSE;
distep_PSE325_x3:= 0;

(* ################################################# *)
// error: stop the drives (stopMove does nothing on a drive that is not moving)
2000:
PSE_Adj_CentrL.drive.stopMove();
PSE_Adj_CentrM.drive.stopMove();
PSE_Adj_CentrR.drive.stopMove();
state.runing:= FALSE;
state.done:= FALSE;
xStartMoveTarget:= FALSE;
xStartMoveHome:= FALSE;
distep_PSE325_x3:= 0;

END_CASE
