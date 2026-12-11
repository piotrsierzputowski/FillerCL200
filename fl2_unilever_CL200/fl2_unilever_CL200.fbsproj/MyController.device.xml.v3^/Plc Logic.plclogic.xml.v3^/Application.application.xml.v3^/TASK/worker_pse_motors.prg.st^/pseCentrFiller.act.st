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
xMBRun_MoveTargetPos_FillerCentr		:= R40492.0;
xMBStop_MoveTargetPos_FillerCentr		:= R40493.0;

xMBRun_MoveTargetPos_FillerCentrL		:= R40492.1;
xMBStop_MoveTargetPos_FillerCentrL		:= R40493.1;

xMBRun_MoveTargetPos_FillerCentrM		:= R40492.2;
xMBStop_MoveTargetPos_FillerCentrM		:= R40493.2;

xMBRun_MoveTargetPos_FillerCentrR		:= R40492.3;
xMBStop_MoveTargetPos_FillerCentrR		:= R40493.3;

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
	//xManMove_CentrL:= TRUE;
	machine.pseFillerCentr_L.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_1101);
ELSIF xMBRun_MoveTargetPos_FillerCentrL AND (xMBRun_Go_Step_FillerCentrL_Up OR xMBRun_Go_Step_FillerCentrL_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrL:= FALSE;
	//xManMove_CentrL:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_1101);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrL THEN
	xMBStop_MoveTargetPos_FillerCentrL:= FALSE;
	//xManMove_CentrL:= FALSE;
	machine.pseFillerCentr_L.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_1101);
END_IF

(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrM		:= R40492.2;
xMBStop_MoveTargetPos_FillerCentrM		:= R40493.2;

IF  xMBRun_MoveTargetPos_FillerCentrM AND (NOT xMBRun_Go_Step_FillerCentrM_Up) AND (NOT xMBRun_Go_Step_FillerCentrM_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrM:= FALSE;
	//xManMove_CentrL:= TRUE;
	machine.pseFillerCentr_M.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_1011);
ELSIF xMBRun_MoveTargetPos_FillerCentrM AND (xMBRun_Go_Step_FillerCentrM_Up OR xMBRun_Go_Step_FillerCentrM_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrM:= FALSE;
	//xManMove_CentrL:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_1011);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrM THEN
	xMBStop_MoveTargetPos_FillerCentrM:= FALSE;
	//xManMove_CentrL:= FALSE;
	machine.pseFillerCentr_M.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_1011);
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentrR		:= R40492.3;
xMBStop_MoveTargetPos_FillerCentrR		:= R40493.3;

IF  xMBRun_MoveTargetPos_FillerCentrR AND (NOT xMBRun_Go_Step_FillerCentrR_Up) AND (NOT xMBRun_Go_Step_FillerCentrR_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrR:= FALSE;
	//xManMove_CentrL:= TRUE;
	machine.pseFillerCentr_R.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_0111);
ELSIF xMBRun_MoveTargetPos_FillerCentrR AND (xMBRun_Go_Step_FillerCentrR_Up OR xMBRun_Go_Step_FillerCentrR_Down) THEN
	xMBRun_MoveTargetPos_FillerCentrR:= FALSE;
	//xManMove_CentrL:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_0111);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentrR THEN
	xMBStop_MoveTargetPos_FillerCentrR:= FALSE;
	//xManMove_CentrL:= FALSE;
	machine.pseFillerCentr_R.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_0111);
END_IF


(* ################################################################################################################################ *)
xMBRun_MoveTargetPos_FillerCentr		:= R40492.0;
xMBStop_MoveTargetPos_FillerCentr		:= R40493.0;

IF  xMBRun_MoveTargetPos_FillerCentr AND (NOT xMBRun_Go_Step_FillerCentr_Up) AND (NOT xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveTargetPos_FillerCentr:= FALSE;
	//xManMove_CentrL:= TRUE;
	machine.pseCentrFiller.drive.moveWorkPostion ();
	R40492:= R40492 AND ( 2#1111_1111_1111_1110);
ELSIF xMBRun_MoveTargetPos_FillerCentr AND (xMBRun_Go_Step_FillerCentr_Up OR xMBRun_Go_Step_FillerCentr_Down) THEN
	xMBRun_MoveTargetPos_FillerCentr:= FALSE;
	//xManMove_CentrL:= FALSE;
	R40492:= R40492 AND ( 2#1111_1111_1111_1110);
END_IF

IF  xMBStop_MoveTargetPos_FillerCentr THEN
	xMBStop_MoveTargetPos_FillerCentr:= FALSE;
	//xManMove_CentrL:= FALSE;
	machine.pseCentrFiller.drive.stopMove ();
	R40493:= R40493 AND ( 2#1111_1111_1111_1110);
END_IF


(* ################################################################################################################################ *)
machine.pseCentrFiller.param.enable			:= TRUE;
machine.pseCentrFiller.param.margin			:= 1.0;
machine.pseCentrFiller.param.maxDiff		:= 1.0;
machine.pseCentrFiller.param.targetPos		:= WORD_TO_REAL (wMB_FillerCentrPosition) /10;;
machine.pseCentrFiller.param.targetLPos		:= WORD_TO_REAL (wMB_FillerCentrLPosition) /10;;
machine.pseCentrFiller.param.targetMPos		:= WORD_TO_REAL (wMB_FillerCentrMPosition) /10;;
machine.pseCentrFiller.param.targetRPos		:= WORD_TO_REAL (wMB_FillerCentrRPosition) /10;;

machine.pseCentrFiller.drive(
	enable:= machine.state.emergencyDelayed, 
	Jog_Ccw:= xFillerCentr_Up OR xJogCwFillerCenter, 
	Jog_Cw:= xFillerCentr_Down OR xJogCcwFillerCenter, 
	JogL_Ccw:= xFillerCentrL_Up OR xJogCwFillerCenterL, 
	JogL_Cw:= xFillerCentrL_Down OR xJogCcwFillerCenterL, 
	JogM_Ccw:= xFillerCentrM_Up OR xJogCwFillerCenterM, 
	JogM_Cw:= xFillerCentrM_Down OR xJogCcwFillerCenterM, 
	JogR_Ccw:= xFillerCentrR_Up OR xJogCwFillerCenterR, 
	JogR_Cw:= xFillerCentrR_Down OR xJogCcwFillerCenterR, 
	Move_Execute:= , 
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

	
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
