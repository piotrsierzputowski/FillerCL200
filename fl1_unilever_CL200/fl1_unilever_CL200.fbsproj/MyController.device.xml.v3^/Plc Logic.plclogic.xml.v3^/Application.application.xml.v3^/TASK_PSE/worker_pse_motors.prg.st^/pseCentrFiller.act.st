__METADATA__
{
  "v3Meta": {
    "objectGuid": "ab2424bb-c8e9-4776-a915-341cb096ea70",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
R_TRIG_MoveExt(CLK:= ETH_FL2ToFL1_CentrPSE_MoveWork, Q=> );
IF R_TRIG_MoveExt.Q THEN
	machine.pseCentrFiller.drive.init ();
	machine.pseCentrFiller.drive.clrError ();
END_IF

IF ETH_FL2ToFL1_CentrPSE_MoveWork AND (NOT machine.pseCentrFiller.state.onPosition)  THEN
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveWorkPostion ();
END_IF




R_TRIG_MoveHomeExt(CLK:= ETH_FL2ToFL1_CentrPSE_MoveHome, Q=> );
IF R_TRIG_MoveHomeExt.Q THEN
	machine.pseCentrFiller.drive.init ();
	machine.pseCentrFiller.drive.clrError ();
END_IF


IF ETH_FL2ToFL1_CentrPSE_MoveHome AND (NOT machine.pseCentrFiller.state.onHomePosition)  THEN
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveHomePosition ();
END_IF

IF ETH_FL2ToFL1_CentrPSE_Stop THEN
	machine.pseCentrFiller.drive.stopMove ();
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentr		:= wMBRun_CentrMove.0;
xMBStop_MoveTargetPos_FillerCentr		:= wMBStop_CentrMove.0;

xMBRun_MoveTargetPos_FillerCentrL		:= wMBRun_CentrMove.1;
xMBStop_MoveTargetPos_FillerCentrL		:= wMBStop_CentrMove.1;

xMBRun_MoveTargetPos_FillerCentrM		:= wMBRun_CentrMove.2;
xMBStop_MoveTargetPos_FillerCentrM		:= wMBStop_CentrMove.2;

xMBRun_MoveTargetPos_FillerCentrR		:= wMBRun_CentrMove.3;
xMBStop_MoveTargetPos_FillerCentrR		:= wMBStop_CentrMove.3;

xMBRun_MoveCleaningPos_FillerCentr		:= wMBRun_CentrMove.8;
xMBStop_MoveCleaningPos_FillerCentr		:= wMBStop_CentrMove.8;

(* ################################################################################################################################ *)
xMBRun_Go_Step_FillerCentr_Up			:= wMBRun_CentrStep.0;
xMBRun_Go_Step_FillerCentr_Down			:= wMBRun_CentrStep.1;
xMBRun_Go_Step_FillerCentrL_Up			:= wMBRun_CentrStep.2;
xMBRun_Go_Step_FillerCentrL_Down		:= wMBRun_CentrStep.3;
xMBRun_Go_Step_FillerCentrM_Up			:= wMBRun_CentrStep.4;
xMBRun_Go_Step_FillerCentrM_Down		:= wMBRun_CentrStep.5;
xMBRun_Go_Step_FillerCentrR_Up			:= wMBRun_CentrStep.6;
xMBRun_Go_Step_FillerCentrR_Down		:= wMBRun_CentrStep.7;


xMBStop_Go_Step_FillerCentr_Up			:= wMBStop_CentrStep.0;
xMBStop_Go_Step_FillerCentr_Down		:= wMBStop_CentrStep.1;
xMBStop_Go_Step_FillerCentrL_Up			:= wMBStop_CentrStep.2;
xMBStop_Go_Step_FillerCentrL_Down		:= wMBStop_CentrStep.3;
xMBStop_Go_Step_FillerCentrM_Up			:= wMBStop_CentrStep.4;
xMBStop_Go_Step_FillerCentrM_Down		:= wMBStop_CentrStep.5;
xMBStop_Go_Step_FillerCentrR_Up			:= wMBStop_CentrStep.6;
xMBStop_Go_Step_FillerCentrR_Down		:= wMBStop_CentrStep.7;

(* ################################################################################################################################ *)
IF xMBRun_Go_Step_FillerCentr_Up		THEN	xFillerCentr_Up:= TRUE;		xMBRun_Go_Step_FillerCentr_Up:= FALSE;		wMBRun_CentrStep.0 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentr_Up		THEN	xFillerCentr_Up:= FALSE;	xMBStop_Go_Step_FillerCentr_Up:= FALSE;		wMBStop_CentrStep.0 := FALSE;	END_IF
IF xMBRun_Go_Step_FillerCentr_Down		THEN	xFillerCentr_Down:= TRUE;	xMBRun_Go_Step_FillerCentr_Down:= FALSE;	wMBRun_CentrStep.1 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentr_Down		THEN	xFillerCentr_Down:= FALSE;	xMBStop_Go_Step_FillerCentr_Down:= FALSE;	wMBStop_CentrStep.1 := FALSE;	END_IF


IF xMBRun_Go_Step_FillerCentrL_Up		THEN	xFillerCentrL_Up:= TRUE;	xMBRun_Go_Step_FillerCentrL_Up:= FALSE;		wMBRun_CentrStep.2 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentrL_Up		THEN	xFillerCentrL_Up:= FALSE;	xMBStop_Go_Step_FillerCentrL_Up:= FALSE;	wMBStop_CentrStep.2 := FALSE;	END_IF
IF xMBRun_Go_Step_FillerCentrL_Down		THEN	xFillerCentrL_Down:= TRUE;	xMBRun_Go_Step_FillerCentrL_Down:= FALSE;	wMBRun_CentrStep.3 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentrL_Down	THEN	xFillerCentrL_Down:= FALSE;	xMBStop_Go_Step_FillerCentrL_Down:= FALSE;	wMBStop_CentrStep.3 := FALSE;	END_IF

IF xMBRun_Go_Step_FillerCentrM_Up		THEN	xFillerCentrM_Up:= TRUE;	xMBRun_Go_Step_FillerCentrM_Up:= FALSE;		wMBRun_CentrStep.4 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentrM_Up		THEN	xFillerCentrM_Up:= FALSE;	xMBStop_Go_Step_FillerCentrM_Up:= FALSE;	wMBStop_CentrStep.4 := FALSE;	END_IF
IF xMBRun_Go_Step_FillerCentrM_Down		THEN	xFillerCentrM_Down:= TRUE;	xMBRun_Go_Step_FillerCentrM_Down:= FALSE;	wMBRun_CentrStep.5 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentrM_Down	THEN	xFillerCentrM_Down:= FALSE;	xMBStop_Go_Step_FillerCentrM_Down:= FALSE;	wMBStop_CentrStep.5 := FALSE;	END_IF

IF xMBRun_Go_Step_FillerCentrR_Up		THEN	xFillerCentrR_Up:= TRUE;	xMBRun_Go_Step_FillerCentrR_Up:= FALSE;		wMBRun_CentrStep.6 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentrR_Up		THEN	xFillerCentrR_Up:= FALSE;	xMBStop_Go_Step_FillerCentrR_Up:= FALSE;	wMBStop_CentrStep.6 := FALSE;	END_IF
IF xMBRun_Go_Step_FillerCentrR_Down		THEN	xFillerCentrR_Down:= TRUE;	xMBRun_Go_Step_FillerCentrR_Down:= FALSE;	wMBRun_CentrStep.7 := FALSE;	END_IF
IF xMBStop_Go_Step_FillerCentrR_Down	THEN	xFillerCentrR_Down:= FALSE;	xMBStop_Go_Step_FillerCentrR_Down:= FALSE;	wMBStop_CentrStep.7 := FALSE;	END_IF


(* ################################################################################################################################ *)
(* FIL-54: zero setting of the centring drives - only in manual mode, machine not active.
   wMBRun_CentrZero.0 / wMBStop_CentrZero.0: mode on / off. In the mode the lower limit is lowered by rCentrZeroMargin
   (in the PLC and in the drive, Par. 38), so the drives can be jogged (wMBRun_CentrStep) below the current zero.
   wMBRun_CentrZero.1: zero of all three drives at their actual positions; the mode ends when all three are done.
   wMBRun_CentrZero.2 / .3 / .4: zero of drive L / M / R; the mode stays on.
   After the mode the limits 0..posMoveLimit are written to the drives again. *)
IF wMBRun_CentrZero.0 THEN
	IF machine.state.manualMode AND (NOT machine.state.active) THEN
		xCentrZeroMode:= TRUE;
	END_IF
	wMBRun_CentrZero.0:= FALSE;
END_IF
IF wMBStop_CentrZero.0 OR (NOT machine.state.manualMode) OR machine.state.active THEN
	xCentrZeroMode:= FALSE;
	wMBStop_CentrZero.0:= FALSE;
END_IF
IF NOT xCentrZeroMode THEN
	iCentrZeroAllStep:= 0;
END_IF

// zero may be set only in the mode, with no drive moving and no group move
xCentrZeroCanSet:= xCentrZeroMode AND (iCentrZeroAllStep = 0) AND (NOT machine.pseCentrFiller.state.runing)
					AND (NOT machine.pseFillerCentr_L.state.moveActive)
					AND (NOT machine.pseFillerCentr_M.state.moveActive)
					AND (NOT machine.pseFillerCentr_R.state.moveActive);

IF wMBRun_CentrZero.1 THEN
	IF xCentrZeroCanSet AND machine.pseFillerCentr_L.drive.xReady AND machine.pseFillerCentr_M.drive.xReady AND machine.pseFillerCentr_R.drive.xReady THEN
		machine.pseFillerCentr_L.drive.homeSetup();
		machine.pseFillerCentr_M.drive.homeSetup();
		machine.pseFillerCentr_R.drive.homeSetup();
		iCentrZeroAllStep:= 10;
	END_IF
	wMBRun_CentrZero.1:= FALSE;
END_IF
IF wMBRun_CentrZero.2 THEN
	IF xCentrZeroCanSet AND machine.pseFillerCentr_L.drive.xReady THEN
		machine.pseFillerCentr_L.drive.homeSetup();
	END_IF
	wMBRun_CentrZero.2:= FALSE;
END_IF
IF wMBRun_CentrZero.3 THEN
	IF xCentrZeroCanSet AND machine.pseFillerCentr_M.drive.xReady THEN
		machine.pseFillerCentr_M.drive.homeSetup();
	END_IF
	wMBRun_CentrZero.3:= FALSE;
END_IF
IF wMBRun_CentrZero.4 THEN
	IF xCentrZeroCanSet AND machine.pseFillerCentr_R.drive.xReady THEN
		machine.pseFillerCentr_R.drive.homeSetup();
	END_IF
	wMBRun_CentrZero.4:= FALSE;
END_IF

// zero of all three drives: the drives leave IDLE in homeSetup, so IDLE again = zero sequence finished
TON_CentrZeroAll(IN:= (iCentrZeroAllStep = 10), PT:= T#30S);
IF iCentrZeroAllStep = 10 THEN
	IF (machine.pseFillerCentr_L.drive.eStep = E_PSE325_State.FAULT) OR (machine.pseFillerCentr_M.drive.eStep = E_PSE325_State.FAULT)
			OR (machine.pseFillerCentr_R.drive.eStep = E_PSE325_State.FAULT) OR TON_CentrZeroAll.Q THEN
		iCentrZeroAllStep:= 0;			// failed - the mode stays on
	ELSIF (machine.pseFillerCentr_L.drive.eStep = E_PSE325_State.IDLE) AND (machine.pseFillerCentr_M.drive.eStep = E_PSE325_State.IDLE)
			AND (machine.pseFillerCentr_R.drive.eStep = E_PSE325_State.IDLE)
			AND machine.pseFillerCentr_L.state.AfterHoming AND machine.pseFillerCentr_M.state.AfterHoming AND machine.pseFillerCentr_R.state.AfterHoming THEN
		iCentrZeroAllStep:= 0;
		xCentrZeroMode:= FALSE;			// zero set on all three drives - the mode ends
	END_IF
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrL		:= wMBRun_CentrMove.1;
xMBStop_MoveTargetPos_FillerCentrL		:= wMBStop_CentrMove.1;

IF  xMBRun_MoveTargetPos_FillerCentrL AND (NOT xMBRun_Go_Step_FillerCentrL_Up) AND (NOT xMBRun_Go_Step_FillerCentrL_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrL:= FALSE;
	machine.pseFillerCentr_L.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrLPosition) /10;
	machine.pseFillerCentr_L.drive.moveWorkPostion ();
	wMBRun_CentrMove.1 := FALSE;
ELSIF xMBRun_MoveTargetPos_FillerCentrL AND (xMBRun_Go_Step_FillerCentrL_Up OR xMBRun_Go_Step_FillerCentrL_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrL:= FALSE;
	wMBRun_CentrMove.1 := FALSE;
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrL THEN
	xMBStop_MoveTargetPos_FillerCentrL:= FALSE;
	machine.pseFillerCentr_L.drive.stopMove ();
	wMBStop_CentrMove.1 := FALSE;
END_IF

(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrM		:= wMBRun_CentrMove.2;
xMBStop_MoveTargetPos_FillerCentrM		:= wMBStop_CentrMove.2;

IF  xMBRun_MoveTargetPos_FillerCentrM AND (NOT xMBRun_Go_Step_FillerCentrM_Up) AND (NOT xMBRun_Go_Step_FillerCentrM_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrM:= FALSE;
	machine.pseFillerCentr_M.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrMPosition) /10;
	machine.pseFillerCentr_M.drive.moveWorkPostion ();
	wMBRun_CentrMove.2 := FALSE;
ELSIF xMBRun_MoveTargetPos_FillerCentrM AND (xMBRun_Go_Step_FillerCentrM_Up OR xMBRun_Go_Step_FillerCentrM_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrM:= FALSE;
	wMBRun_CentrMove.2 := FALSE;
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrM THEN
	xMBStop_MoveTargetPos_FillerCentrM:= FALSE;
	machine.pseFillerCentr_M.drive.stopMove ();
	wMBStop_CentrMove.2 := FALSE;
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrR		:= wMBRun_CentrMove.3;
xMBStop_MoveTargetPos_FillerCentrR		:= wMBStop_CentrMove.3;

IF  xMBRun_MoveTargetPos_FillerCentrR AND (NOT xMBRun_Go_Step_FillerCentrR_Up) AND (NOT xMBRun_Go_Step_FillerCentrR_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrR:= FALSE;
	machine.pseFillerCentr_R.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrRPosition) /10;
	machine.pseFillerCentr_R.drive.moveWorkPostion ();
	wMBRun_CentrMove.3 := FALSE;
ELSIF xMBRun_MoveTargetPos_FillerCentrR AND (xMBRun_Go_Step_FillerCentrR_Up OR xMBRun_Go_Step_FillerCentrR_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrR:= FALSE;
	wMBRun_CentrMove.3 := FALSE;
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrR THEN
	xMBStop_MoveTargetPos_FillerCentrR:= FALSE;
	machine.pseFillerCentr_R.drive.stopMove ();
	wMBStop_CentrMove.3 := FALSE;
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentr		:= wMBRun_CentrMove.0;
xMBStop_MoveTargetPos_FillerCentr		:= wMBStop_CentrMove.0;

IF  xMBRun_MoveTargetPos_FillerCentr AND (NOT xMBRun_Go_Step_FillerCentr_Up) AND (NOT xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveTargetPos_FillerCentr:= FALSE;
	machine.pseCentrFiller.drive.moveWorkPostion ();
	wMBRun_CentrMove.0 := FALSE;
ELSIF xMBRun_MoveTargetPos_FillerCentr AND (xMBRun_Go_Step_FillerCentr_Up OR xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveTargetPos_FillerCentr:= FALSE;
	wMBRun_CentrMove.0 := FALSE;
END_IF

IF  xMBStop_MoveTargetPos_FillerCentr THEN
	xMBStop_MoveTargetPos_FillerCentr:= FALSE;
	machine.pseCentrFiller.drive.stopMove ();
	wMBStop_CentrMove.0 := FALSE;
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveCleaningPos_FillerCentr		:= wMBRun_CentrMove.8;
xMBStop_MoveCleaningPos_FillerCentr		:= wMBStop_CentrMove.8;

IF  xMBRun_MoveCleaningPos_FillerCentr AND (NOT xMBRun_Go_Step_FillerCentr_Up) AND (NOT xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveCleaningPos_FillerCentr:= FALSE;
	wMBRun_CentrMove.8 := FALSE;
ELSIF xMBRun_MoveCleaningPos_FillerCentr AND (xMBRun_Go_Step_FillerCentr_Up OR xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveCleaningPos_FillerCentr:= FALSE;
	wMBRun_CentrMove.8 := FALSE;
END_IF

IF  xMBStop_MoveCleaningPos_FillerCentr THEN
	xMBStop_MoveCleaningPos_FillerCentr:= FALSE;
	machine.pseCentrFiller.drive.stopMove ();
	wMBStop_CentrMove.8 := FALSE;
END_IF



(* ################################################################################################################################ *)
machine.pseCentrFiller.param.margin			:= CENTR_GROUP_TOL;
machine.pseCentrFiller.param.maxDiff		:= CENTR_GROUP_MAX_DIFF;
machine.pseCentrFiller.param.targetPos		:= WORD_TO_REAL (wMB_FillerCentrPosition) /10;;
machine.pseCentrFiller.param.targetLPos		:= WORD_TO_REAL (wMB_FillerCentrLPosition) /10;;
machine.pseCentrFiller.param.targetMPos		:= WORD_TO_REAL (wMB_FillerCentrMPosition) /10;;
machine.pseCentrFiller.param.targetRPos		:= WORD_TO_REAL (wMB_FillerCentrRPosition) /10;;
machine.pseCentrFiller.param.homePos		:= CENTR_HOME_POS;

machine.pseCentrFiller.drive(
	enable:= TRUE,//machine.safetyStatus.fillerRDY, 
	Jog_Up:= xFillerCentr_Up OR xJogCwFillerCenter, 
	Jog_Down:= xFillerCentr_Down OR xJogCcwFillerCenter, 
	JogL_Up:= xFillerCentrL_Up OR xJogCwFillerCenterL, 
	JogL_Down:= xFillerCentrL_Down OR xJogCcwFillerCenterL, 
	JogM_Up:= xFillerCentrM_Up OR xJogCwFillerCenterM, 
	JogM_Down:= xFillerCentrM_Down OR xJogCcwFillerCenterM, 
	JogR_Up:= xFillerCentrR_Up OR xJogCwFillerCenterR, 
	JogR_Down:= xFillerCentrR_Down OR xJogCcwFillerCenterR,
	param:= machine.pseCentrFiller.param, 
	PSE_Adj_CentrL:= machine.pseFillerCentr_L, 
	PSE_Adj_CentrM:= machine.pseFillerCentr_M, 
	PSE_Adj_CentrR:= machine.pseFillerCentr_R, 

	state=> machine.pseCentrFiller.state);


// [0.1 mm], signed: in the zero setting mode (FIL-54) the positions may be below 0
wMB_ActPosFillerCentr_PSE	:= INT_TO_WORD (REAL_TO_INT (machine.pseCentrFiller.state.actualPos_mm * 10.0));
wMB_ActPosFillerCentrL_PSE	:= INT_TO_WORD (REAL_TO_INT (machine.pseCentrFiller.state.actualPosL_mm * 10.0));
wMB_ActPosFillerCentrM_PSE	:= INT_TO_WORD (REAL_TO_INT (machine.pseCentrFiller.state.actualPosM_mm * 10.0));
wMB_ActPosFillerCentrR_PSE	:= INT_TO_WORD (REAL_TO_INT (machine.pseCentrFiller.state.actualPosR_mm * 10.0));

// FIL-54: zero setting status
wMB_StateCentrZero.0	:= xCentrZeroMode;
wMB_StateCentrZero.1	:= machine.pseFillerCentr_L.state.AfterHoming;
wMB_StateCentrZero.2	:= machine.pseFillerCentr_M.state.AfterHoming;
wMB_StateCentrZero.3	:= machine.pseFillerCentr_R.state.AfterHoming;
wMB_StateCentrZero.4	:= (iCentrZeroAllStep <> 0)
						OR ((machine.pseFillerCentr_L.drive.eStep >= E_PSE325_State.ZERO_WRITE) AND (machine.pseFillerCentr_L.drive.eStep <= E_PSE325_State.ZERO_SAVE_POLL))
						OR ((machine.pseFillerCentr_M.drive.eStep >= E_PSE325_State.ZERO_WRITE) AND (machine.pseFillerCentr_M.drive.eStep <= E_PSE325_State.ZERO_SAVE_POLL))
						OR ((machine.pseFillerCentr_R.drive.eStep >= E_PSE325_State.ZERO_WRITE) AND (machine.pseFillerCentr_R.drive.eStep <= E_PSE325_State.ZERO_SAVE_POLL));

IF machine.pseCentrFiller.state.err THEN
	IF machine.pseCentrFiller.state.errDiff THEN
		xMBErr_pseFillerCentr_PosDifference:= TRUE;
	END_IF	
	IF machine.pseCentrFiller.state.errPowerMissing THEN
		xMBErr_pseFillerCentr_MissingPwr:= TRUE;
	END_IF
	
	IF machine.pseFillerCentr_L.state.error THEN
		IF machine.pseFillerCentr_L.state.errorType.MotorPowerMissing THEN
			xMBErr_pseFillerCentr_MissingPwr:= TRUE;
		ELSE	
			IF (NOT xMBErr_pseFillerCentr_MissingPwr) THEN
				xMBErr_pseFillerCentr_L:= TRUE;
			END_IF
		END_IF
		machine.pseFillerCentr_L.drive.clr_Error ();
	END_IF	

	IF machine.pseFillerCentr_M.state.error THEN
		IF machine.pseFillerCentr_M.state.errorType.MotorPowerMissing THEN
			xMBErr_pseFillerCentr_MissingPwr:= TRUE;
		ELSE	
			IF (NOT xMBErr_pseFillerCentr_MissingPwr) THEN
				xMBErr_pseFillerCentr_M:= TRUE;
			END_IF
		END_IF
		machine.pseFillerCentr_M.drive.clr_Error ();
	END_IF	
	IF machine.pseFillerCentr_R.state.error THEN
		IF machine.pseFillerCentr_R.state.errorType.MotorPowerMissing THEN
			xMBErr_pseFillerCentr_MissingPwr:= TRUE;
		ELSE	
			IF (NOT xMBErr_pseFillerCentr_MissingPwr) THEN
				xMBErr_pseFillerCentr_R:= TRUE;
			END_IF
		END_IF
		machine.pseFillerCentr_R.drive.clr_Error ();
	END_IF	
	
	IF machine.pseCentrFiller.state.errCentrL AND (NOT xMBErr_pseFillerCentr_MissingPwr) AND (NOT xMBErr_pseFillerCentr_L) THEN
		xMBErr_pseFillerCentr_L:= TRUE;	
	END_IF
	IF machine.pseCentrFiller.state.errCentrM AND (NOT xMBErr_pseFillerCentr_MissingPwr) AND (NOT xMBErr_pseFillerCentr_M) THEN
		xMBErr_pseFillerCentr_M:= TRUE;	
	END_IF
	IF machine.pseCentrFiller.state.errCentrR AND (NOT xMBErr_pseFillerCentr_MissingPwr) AND (NOT xMBErr_pseFillerCentr_R) THEN
		xMBErr_pseFillerCentr_R:= TRUE;	
	END_IF
	
	
	machine.pseCentrFiller.drive.clrError ();
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
