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

IF ETH_FL2ToFL1_CentrPSE_MoveWork AND (NOT machine.pseCentrFiller.state.onPosition) (*AND (NOT machine.pseCentrFiller.state.runing)*) THEN
	//machine.pseCentrFiller.drive.init ();
	//machine.pseCentrFiller.drive.clrError ();
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveWorkPostion ();
END_IF




R_TRIG_MoveHomeExt(CLK:= ETH_FL2ToFL1_CentrPSE_MoveHome, Q=> );
IF R_TRIG_MoveHomeExt.Q THEN
	machine.pseCentrFiller.drive.init ();
	machine.pseCentrFiller.drive.clrError ();
END_IF


IF ETH_FL2ToFL1_CentrPSE_MoveHome AND (NOT machine.pseCentrFiller.state.onHomePosition) (*AND (NOT machine.pseCentrFiller.state.runing)*) THEN
	//machine.pseCentrFiller.drive.init ();
	//machine.pseCentrFiller.drive.clrError ();
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveHomePosition ();
END_IF

IF ETH_FL2ToFL1_CentrPSE_Stop THEN
	machine.pseCentrFiller.drive.stopMove ();
END_IF

(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentr		:= R40492.0;
xMBStop_MoveTargetPos_FillerCentr		:= R40493.0;

xMBRun_MoveTargetPos_FillerCentrL		:= R40492.1;
xMBStop_MoveTargetPos_FillerCentrL		:= R40493.1;

xMBRun_MoveTargetPos_FillerCentrM		:= R40492.2;
xMBStop_MoveTargetPos_FillerCentrM		:= R40493.2;

xMBRun_MoveTargetPos_FillerCentrR		:= R40492.3;
xMBStop_MoveTargetPos_FillerCentrR		:= R40493.3;

xMBRun_MoveCleaningPos_FillerCentr		:= R40492.8;
xMBStop_MoveCleaningPos_FillerCentr		:= R40493.8;

(* ################################################################################################################################ *)
xMBRun_Go_Step_FillerCentr_Up			:= R40490.0;
xMBRun_Go_Step_FillerCentr_Down			:= R40490.1;
xMBRun_Go_Step_FillerCentrL_Up			:= R40490.2;
xMBRun_Go_Step_FillerCentrL_Down		:= R40490.3;
xMBRun_Go_Step_FillerCentrM_Up			:= R40490.4;
xMBRun_Go_Step_FillerCentrM_Down		:= R40490.5;
xMBRun_Go_Step_FillerCentrR_Up			:= R40490.6;
xMBRun_Go_Step_FillerCentrR_Down		:= R40490.7;


xMBStop_Go_Step_FillerCentr_Up			:= R40491.0;
xMBStop_Go_Step_FillerCentr_Down		:= R40491.1;
xMBStop_Go_Step_FillerCentrL_Up			:= R40491.2;
xMBStop_Go_Step_FillerCentrL_Down		:= R40491.3;
xMBStop_Go_Step_FillerCentrM_Up			:= R40491.4;
xMBStop_Go_Step_FillerCentrM_Down		:= R40491.5;
xMBStop_Go_Step_FillerCentrR_Up			:= R40491.6;
xMBStop_Go_Step_FillerCentrR_Down		:= R40491.7;

(* ################################################################################################################################ *)
IF xMBRun_Go_Step_FillerCentr_Up		THEN	xFillerCentr_Up:= TRUE;		xMBRun_Go_Step_FillerCentr_Up:= FALSE;		R40490:= R40490 AND ( 2#1111_1111_1111_1110);	END_IF
IF xMBStop_Go_Step_FillerCentr_Up		THEN	xFillerCentr_Up:= FALSE;	xMBStop_Go_Step_FillerCentr_Up:= FALSE;		R40491:= R40491 AND ( 2#1111_1111_1111_1110);	END_IF
IF xMBRun_Go_Step_FillerCentr_Down		THEN	xFillerCentr_Down:= TRUE;	xMBRun_Go_Step_FillerCentr_Down:= FALSE;	R40490:= R40490 AND ( 2#1111_1111_1111_1101);	END_IF
IF xMBStop_Go_Step_FillerCentr_Down		THEN	xFillerCentr_Down:= FALSE;	xMBStop_Go_Step_FillerCentr_Down:= FALSE;	R40491:= R40491 AND ( 2#1111_1111_1111_1101);	END_IF


IF xMBRun_Go_Step_FillerCentrL_Up		THEN	xFillerCentrL_Up:= TRUE;	xMBRun_Go_Step_FillerCentrL_Up:= FALSE;		R40490:= R40490 AND ( 2#1111_1111_1111_1011);	END_IF
IF xMBStop_Go_Step_FillerCentrL_Up		THEN	xFillerCentrL_Up:= FALSE;	xMBStop_Go_Step_FillerCentrL_Up:= FALSE;	R40491:= R40491 AND ( 2#1111_1111_1111_1011);	END_IF
IF xMBRun_Go_Step_FillerCentrL_Down		THEN	xFillerCentrL_Down:= TRUE;	xMBRun_Go_Step_FillerCentrL_Down:= FALSE;	R40490:= R40490 AND ( 2#1111_1111_1111_0111);	END_IF
IF xMBStop_Go_Step_FillerCentrL_Down	THEN	xFillerCentrL_Down:= FALSE;	xMBStop_Go_Step_FillerCentrL_Down:= FALSE;	R40491:= R40491 AND ( 2#1111_1111_1111_0111);	END_IF

IF xMBRun_Go_Step_FillerCentrM_Up		THEN	xFillerCentrM_Up:= TRUE;	xMBRun_Go_Step_FillerCentrM_Up:= FALSE;		R40490:= R40490 AND ( 2#1111_1111_1110_1111);	END_IF
IF xMBStop_Go_Step_FillerCentrM_Up		THEN	xFillerCentrM_Up:= FALSE;	xMBStop_Go_Step_FillerCentrM_Up:= FALSE;	R40491:= R40491 AND ( 2#1111_1111_1110_1111);	END_IF
IF xMBRun_Go_Step_FillerCentrM_Down		THEN	xFillerCentrM_Down:= TRUE;	xMBRun_Go_Step_FillerCentrM_Down:= FALSE;	R40490:= R40490 AND ( 2#1111_1111_1101_1111);	END_IF
IF xMBStop_Go_Step_FillerCentrM_Down	THEN	xFillerCentrM_Down:= FALSE;	xMBStop_Go_Step_FillerCentrM_Down:= FALSE;	R40491:= R40491 AND ( 2#1111_1111_1101_1111);	END_IF

IF xMBRun_Go_Step_FillerCentrR_Up		THEN	xFillerCentrR_Up:= TRUE;	xMBRun_Go_Step_FillerCentrR_Up:= FALSE;		R40490:= R40490 AND ( 2#1111_1111_1011_1111);	END_IF
IF xMBStop_Go_Step_FillerCentrR_Up		THEN	xFillerCentrR_Up:= FALSE;	xMBStop_Go_Step_FillerCentrR_Up:= FALSE;	R40491:= R40491 AND ( 2#1111_1111_1011_1111);	END_IF
IF xMBRun_Go_Step_FillerCentrR_Down		THEN	xFillerCentrR_Down:= TRUE;	xMBRun_Go_Step_FillerCentrR_Down:= FALSE;	R40490:= R40490 AND ( 2#1111_1111_0111_1111);	END_IF
IF xMBStop_Go_Step_FillerCentrR_Down	THEN	xFillerCentrR_Down:= FALSE;	xMBStop_Go_Step_FillerCentrR_Down:= FALSE;	R40491:= R40491 AND ( 2#1111_1111_0111_1111);	END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrL		:= R40492.1;
xMBStop_MoveTargetPos_FillerCentrL		:= R40493.1;

IF  xMBRun_MoveTargetPos_FillerCentrL AND (NOT xMBRun_Go_Step_FillerCentrL_Up) AND (NOT xMBRun_Go_Step_FillerCentrL_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrL:= FALSE;
	machine.pseFillerCentr_L.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrLPosition) /10;
	machine.pseFillerCentr_L.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_1101);
ELSIF xMBRun_MoveTargetPos_FillerCentrL AND (xMBRun_Go_Step_FillerCentrL_Up OR xMBRun_Go_Step_FillerCentrL_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrL:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_1101);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrL THEN
	xMBStop_MoveTargetPos_FillerCentrL:= FALSE;
	machine.pseFillerCentr_L.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_1101);
END_IF

(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrM		:= R40492.2;
xMBStop_MoveTargetPos_FillerCentrM		:= R40493.2;

IF  xMBRun_MoveTargetPos_FillerCentrM AND (NOT xMBRun_Go_Step_FillerCentrM_Up) AND (NOT xMBRun_Go_Step_FillerCentrM_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrM:= FALSE;
	machine.pseFillerCentr_M.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrMPosition) /10;
	machine.pseFillerCentr_M.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_1011);
ELSIF xMBRun_MoveTargetPos_FillerCentrM AND (xMBRun_Go_Step_FillerCentrM_Up OR xMBRun_Go_Step_FillerCentrM_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrM:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_1011);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrM THEN
	xMBStop_MoveTargetPos_FillerCentrM:= FALSE;
	machine.pseFillerCentr_M.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_1011);
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrR		:= R40492.3;
xMBStop_MoveTargetPos_FillerCentrR		:= R40493.3;

IF  xMBRun_MoveTargetPos_FillerCentrR AND (NOT xMBRun_Go_Step_FillerCentrR_Up) AND (NOT xMBRun_Go_Step_FillerCentrR_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrR:= FALSE;
	machine.pseFillerCentr_R.param.workPos				:= WORD_TO_REAL (wMB_FillerCentrRPosition) /10;
	machine.pseFillerCentr_R.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_0111);
ELSIF xMBRun_MoveTargetPos_FillerCentrR AND (xMBRun_Go_Step_FillerCentrR_Up OR xMBRun_Go_Step_FillerCentrR_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrR:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_0111);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrR THEN
	xMBStop_MoveTargetPos_FillerCentrR:= FALSE;
	machine.pseFillerCentr_R.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_0111);
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentr		:= R40492.0;
xMBStop_MoveTargetPos_FillerCentr		:= R40493.0;

IF  xMBRun_MoveTargetPos_FillerCentr AND (NOT xMBRun_Go_Step_FillerCentr_Up) AND (NOT xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveTargetPos_FillerCentr:= FALSE;
	machine.pseCentrFiller.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_1110);
ELSIF xMBRun_MoveTargetPos_FillerCentr AND (xMBRun_Go_Step_FillerCentr_Up OR xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveTargetPos_FillerCentr:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_1110);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentr THEN
	xMBStop_MoveTargetPos_FillerCentr:= FALSE;
	machine.pseCentrFiller.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_1110);
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveCleaningPos_FillerCentr		:= R40492.8;
xMBStop_MoveCleaningPos_FillerCentr		:= R40493.8;

IF  xMBRun_MoveCleaningPos_FillerCentr AND (NOT xMBRun_Go_Step_FillerCentr_Up) AND (NOT xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveCleaningPos_FillerCentr:= FALSE;
	//machine.pseCentrFiller.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1110_1111_1111);
ELSIF xMBRun_MoveCleaningPos_FillerCentr AND (xMBRun_Go_Step_FillerCentr_Up OR xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveCleaningPos_FillerCentr:= FALSE;
	R40492:= R40492 AND ( 2#1111_1110_1111_1111);
END_IF

IF  xMBStop_MoveCleaningPos_FillerCentr THEN
	xMBStop_MoveCleaningPos_FillerCentr:= FALSE;
	machine.pseCentrFiller.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1110_1111_1111);
END_IF



(* ################################################################################################################################ *)
machine.pseCentrFiller.param.enable			:= machine.safetyStatus.fillerRDY;
machine.pseCentrFiller.param.margin			:= 1.0;
machine.pseCentrFiller.param.maxDiff		:= 1.0;
machine.pseCentrFiller.param.targetPos		:= WORD_TO_REAL (wMB_FillerCentrPosition) /10;;
machine.pseCentrFiller.param.targetLPos		:= WORD_TO_REAL (wMB_FillerCentrLPosition) /10;;
machine.pseCentrFiller.param.targetMPos		:= WORD_TO_REAL (wMB_FillerCentrMPosition) /10;;
machine.pseCentrFiller.param.targetRPos		:= WORD_TO_REAL (wMB_FillerCentrRPosition) /10;;
machine.pseCentrFiller.param.homePos		:= 79.0;

machine.pseCentrFiller.drive(
	enable:= TRUE,//machine.safetyStatus.fillerRDY, 
	Jog_Ccw:= xFillerCentr_Up OR xJogCwFillerCenter, 
	Jog_Cw:= xFillerCentr_Down OR xJogCcwFillerCenter, 
	JogL_Ccw:= xFillerCentrL_Up OR xJogCwFillerCenterL, 
	JogL_Cw:= xFillerCentrL_Down OR xJogCcwFillerCenterL, 
	JogM_Ccw:= xFillerCentrM_Up OR xJogCwFillerCenterM, 
	JogM_Cw:= xFillerCentrM_Down OR xJogCcwFillerCenterM, 
	JogR_Ccw:= xFillerCentrR_Up OR xJogCwFillerCenterR, 
	JogR_Cw:= xFillerCentrR_Down OR xJogCcwFillerCenterR, 	Move_Execute:= , 
	Man_Move_Run:= , 
	Man_Move_Stop:= , 
	param:= machine.pseCentrFiller.param, 
	PSE_Adj_CentrL:= machine.pseFillerCentr_L, 
	PSE_Adj_CentrM:= machine.pseFillerCentr_M, 
	PSE_Adj_CentrR:= machine.pseFillerCentr_R, 

	state=> machine.pseCentrFiller.state);


wMB_ActPosFillerCentr_PSE	:= REAL_TO_WORD (machine.pseCentrFiller.state.actualPos_mm) * 10;
wMB_ActPosFillerCentrL_PSE	:= REAL_TO_WORD (machine.pseCentrFiller.state.actualPosL_mm) * 10;
wMB_ActPosFillerCentrM_PSE	:= REAL_TO_WORD (machine.pseCentrFiller.state.actualPosM_mm) * 10;
wMB_ActPosFillerCentrR_PSE	:= REAL_TO_WORD (machine.pseCentrFiller.state.actualPosR_mm) * 10;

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

//IF machine.pseCentrFiller.state.posDifference	
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
