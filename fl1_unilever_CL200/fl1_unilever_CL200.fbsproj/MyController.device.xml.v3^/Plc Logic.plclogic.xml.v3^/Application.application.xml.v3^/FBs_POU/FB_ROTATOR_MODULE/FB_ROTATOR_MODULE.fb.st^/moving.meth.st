__METADATA__
{
  "v3Meta": {
    "objectGuid": "38d2a6c4-5de0-4c9b-be9f-d923b53b7d7a",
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
METHOD moving
VAR_INPUT
END_VAR

VAR
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################# *)
(* ################################################################################################################# *)
maxTorque:= ABS (actTorque);
TON_MaxTorrque(IN:= state.runing AND (maxTorque > param.maxTorque), PT:= T#20MS, Q=> , ET=> );
IF TON_MaxTorrque.Q THEN
	state.errMaxTorque:= TRUE;
END_IF


(* ################################################################################################################# *)
(* ################################################################################################################# *)
CASE distep_FB_RotatorModule OF

(* ################################################# *)
0:
IF enable AND xStartRotate  THEN
	state.done:= FALSE;
	clrError ();
	state.runing:= TRUE;
	iCntRst:= 0;
	state.productOk:= 2;
	TON_DelayRotate(IN:= FALSE, PT:= , Q=> , ET=> );
	IF (NOT TON_DelayRotate.Q) THEN
		distep_FB_RotatorModule:= 10;	
	END_IF 
ELSIF NOT enable AND xStartRotate THEN
	xStartRotate:= FALSE;
END_IF

(* ################################################# *)
10:
IF (Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill) THEN
	distep_FB_RotatorModule:= 100;	
ELSE
	distep_FB_RotatorModule:= 20;
END_IF

(* ################################################# *)
20:
wMaxCntErr:= 0;
xResetFB:= TRUE;
distep_FB_RotatorModule:= 30;

(* ################################################# *)
30:
IF (NOT xResetFB) THEN
	distep_FB_RotatorModule:= 40;	
END_IF


(* ################################################# *)
40:
IF (Axis.etAxisState = DAL.MOIN.ET_AxisState.Standstill) THEN
	distep_FB_RotatorModule:= 100;	
ELSE
	iCntRst:= iCntRst + 1;	
	IF (iCntRst >= 10) THEN
		wErrAxis:= 10;
		state.errAxis:= TRUE;
		distep_FB_RotatorModule:= 2000;
	ELSE
		distep_FB_RotatorModule:= 50;		
	END_IF
END_IF

(* ################################################# *)
50:
TON_WaitForNextRst(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForNextRst.Q) THEN
	distep_FB_RotatorModule:= 60;	
END_IF

(* ################################################# *)
60:
TON_WaitForNextRst(IN:= TRUE, PT:= T#100MS, Q=> , ET=> );
IF TON_WaitForNextRst.Q THEN
	distep_FB_RotatorModule:= 20;	
END_IF



(* ################################################################ *)
(* ################################################# *)
100:
TON_CheckRotate(IN:= FALSE, PT:= , Q=> , ET=> );
TON_DelayRotate(IN:= FALSE, PT:= timDelayRotate, Q=> , ET=> );
IF param.delayRotate > 0 THEN
	IF (NOT TON_DelayRotate.Q) AND (NOT TON_CheckRotate.Q) THEN
		distep_FB_RotatorModule:= 105;		
	END_IF
ELSE
	distep_FB_RotatorModule:= 110;	
END_IF

(* ################################################# *)
105:
TON_DelayRotate(IN:= TRUE, PT:= timDelayRotate, Q=> , ET=> );
IF TON_DelayRotate.Q THEN
	distep_FB_RotatorModule:= 110;	
END_IF

(* ################################################# *)
110:
TON_CheckRotate(IN:= TRUE, PT:= T#1000MS, Q=> , ET=> );
IF TON_CheckRotate.Q THEN
	IF activeState THEN
		state.errVacumSensor:= TRUE;
		distep_FB_RotatorModule:= 2000;	
	ELSE
		distep_FB_RotatorModule:= 120;	
	END_IF
ELSIF (vacumLevel > param.vacumSetLevel) OR xMoveHome THEN
	distep_FB_RotatorModule:= 120;
END_IF 

(* ################################################# *)
120:
MC_MoveAbsFB.Execute:= FALSE;
MC_MoveRelFB.Execute:= FALSE;
iErrStopConv:= 0;
TON_MoveTimeout (IN:= FALSE, PT:= , Q=> , ET=> );
IF  (NOT MC_MoveAbsFB.Done) AND (NOT TON_MoveTimeout.Q) THEN
	IF releasingMode THEN
		distep_FB_RotatorModule:= 500;
	ELSE
		distep_FB_RotatorModule:= 130;
	END_IF
ELSIF (NOT xStartRotate) OR (NOT enable) THEN
	distep_FB_RotatorModule:= 1010;	
END_IF

(* ################################################# *)
130:
MC_MoveAbsFB.Acceleration	:= param.acc;
MC_MoveAbsFB.Deceleration	:= param.dcc;
MC_MoveAbsFB.Jerk			:= param.jerk;

IF NOT xMoveHome THEN
	IF xDirectionSwitch THEN
		MC_MoveAbsFB.Direction		:= PLCO.MC_Direction.PositiveDirection;
		MC_MoveAbsFB.Position		:= param.rHomePos+param.rTurnPos;//state.actPos+1800.0;//param.rTurnPos;
		//MC_MoveRelFB.Distance		:= param.distance;
		xDirectionSwitch:=FALSE;
	ELSE 
		MC_MoveAbsFB.Direction		:= PLCO.MC_Direction.NegativeDirection;
		MC_MoveAbsFB.Position		:= param.rHomePos;//state.actPos-1800.0;//rHomePos;
		//MC_MoveAbsFB.Distance		:= -param.distance;
		xDirectionSwitch:=TRUE;
	END_IF
ELSE
	IF state.actPos > param.rHomePos - 100 AND state.actPos < param.rHomePos + 100 THEN
		MC_MoveAbsFB.Position		:= param.rHomePos;
		MC_MoveAbsFB.Direction		:= PLCO.MC_Direction.ShortestWay;
		xDirectionSwitch:=TRUE;
	ELSIF state.actPos > param.rHomePos+param.rTurnPos - 100 AND state.actPos < param.rHomePos +param.rTurnPos +100 THEN
		MC_MoveAbsFB.Position		:= param.rHomePos+param.rTurnPos;
		MC_MoveAbsFB.Direction		:= PLCO.MC_Direction.ShortestWay;
		xDirectionSwitch:=FALSE;
	ELSE
		MC_MoveAbsFB.Position		:= param.rHomePos;
		MC_MoveAbsFB.Direction		:= PLCO.MC_Direction.ShortestWay;
		xDirectionSwitch:=TRUE;
	END_IF
END_IF

MC_MoveAbsFB.Velocity		:= param.speed;

TON_MoveTimeout (IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_MoveTimeout.Q) AND (Axis.etAxisState <> DAL.MOIN.ET_AxisState.ErrorStop) THEN
	state.runing:= TRUE;
	distep_FB_RotatorModule:= 140;
ELSIF (Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
	wErrAxis:= 30;
	state.errAxis:= TRUE;
	distep_FB_RotatorModule:= 2000;	
END_IF


(* ################################################# *)
140:
TON_MoveTimeout (IN:= TRUE, PT:= timMaxMove, Q=> , ET=> );
MC_MoveAbsFB.Execute:= TRUE;
IF MC_MoveAbsFB.Done THEN
	IF xMoveHome THEN
		state.initDone:= TRUE;
	END_IF
	xMoveHome := FALSE;
	distep_FB_RotatorModule:= 500;
ELSIF MC_MoveAbsFB.Error THEN
	MC_MoveAbsFB.Execute:= FALSE;
	IF  (wMaxCntErr < 3) AND (NOT Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
		wMaxCntErr:= wMaxCntErr + 1;
		distep_FB_RotatorModule:= 100;
	ELSE
		state.errAxis:= TRUE;
		distep_FB_RotatorModule:= 2000;	
	END_IF
ELSIF MC_MoveAbsFB.CommandAborted THEN
	MC_MoveAbsFB.Execute:= FALSE;
	IF  (wMaxCntErr < 3) AND (NOT Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
		wMaxCntErr:= wMaxCntErr + 1;
		distep_FB_RotatorModule:= 100;
	ELSE
		state.errAxis:= TRUE;
		distep_FB_RotatorModule:= 2000;	
	END_IF
ELSIF state.errMaxTorque THEN
	xHaltFB:= TRUE;
	state.errMaxTorque:= TRUE;
	distep_FB_RotatorModule:= 2000;	
ELSIF TON_MoveTimeout.Q AND (wMaxCntErr < 3) AND (NOT Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
	MC_MoveAbsFB.Execute:= FALSE;
	wMaxCntErr:= wMaxCntErr + 1;
	distep_FB_RotatorModule:= 150;
ELSIF TON_MoveTimeout.Q AND ((wMaxCntErr >= 3) OR (Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop)) THEN
	//state.errSensNotFound:= TRUE;
	distep_FB_RotatorModule:= 2000;
END_IF

(* ################################################# *)
150:
MC_MoveAbsFB.Execute:= FALSE;
IF (NOT MC_MoveAbsFB.Execute) THEN
	distep_FB_RotatorModule:= 120;
END_IF
	

(* ################################################################ *)
(* ################################################# *)
500:
state.productOk:= 1;
MC_MoveAbsFB.Execute:= FALSE;
distep_FB_RotatorModule:= 1000;


(* ################################################################ *)
(* ################################################# *)
1000:
MC_MoveAbsFB.Execute:= FALSE;
state.runing:= FALSE;
state.posOK:= TRUE;
state.done:= TRUE;
intCycleCnt:= intCycleCnt + 1;
distep_FB_RotatorModule:= 1010;

(* ################################################# *)
1010:
state.runing:= FALSE;
xStartRotate:= FALSE;
xStopRotate:= FALSE;
distep_FB_RotatorModule:= 0;

(* ################################################################ *)
(* ################################################# *)
2000:
xHaltFB:= TRUE;
MC_MoveAbsFB.Execute:= FALSE;
state.productOk:= 2;
state.runing:= FALSE;
state.posOK:= FALSE;
state.done:= FALSE;
distep_FB_RotatorModule:= 2010;

(* ################################################# *)
2010:
state.runing:= FALSE;
xStartRotate:= FALSE;
xStopRotate:= FALSE;
distep_FB_RotatorModule:= 0;


END_CASE
(* ################################################################################################################# *)
(* ################################################################################################################# *)
