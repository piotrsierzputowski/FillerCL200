__METADATA__
{
  "v3Meta": {
    "objectGuid": "41f3ae32-727a-4a43-9dd3-0473c3031260",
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
// Digital twin: servo axes N1, P1, Rotator1..4 as a model in the PLC. The M262 simulator cannot bring Sercos up, so the
// DAL axes stay in ErrorStop; with twin_xSimAxes = TRUE every TW_MC_* block runs its command on twin_aAx instead
// (trapezoid profile with the block's velocity / acceleration / deceleration), and TW_AxState / TW_AxPos / TW_AxVel
// read the model. Called from worker_twinInputs (SR_Motion.InOut); the time step comes from the clock.
PROGRAM worker_twinAxes
VAR
	i		: INT;
	tNow	: TIME;
	tLast	: TIME;
	xFirst	: BOOL:= TRUE;
	lrDt	: LREAL;
	lrD		: LREAL;
	lrVdes	: LREAL;
	lrA		: LREAL;
	lrStep	: LREAL;
END_VAR
__IMPLEMENTATION__
// axes and their models (index = TW_AxIdx)
twin_aAx[1].itf:= N1_Axis.Axis;			twin_aAx[1].sName:= 'N1';
twin_aAx[2].itf:= P1_Axis.Axis;			twin_aAx[2].sName:= 'P1';
twin_aAx[3].itf:= Rotator1_Axis.Axis;	twin_aAx[3].sName:= 'R1';
twin_aAx[4].itf:= Rotator2_Axis.Axis;	twin_aAx[4].sName:= 'R2';
twin_aAx[5].itf:= Rotator3_Axis.Axis;	twin_aAx[5].sName:= 'R3';
twin_aAx[6].itf:= Rotator4_Axis.Axis;	twin_aAx[6].sName:= 'R4';
twin_aAx[1].lrHomeStart:= twin_lrHomeStartN1;	twin_aAx[1].lrHomeVel:= twin_lrHomeVelN1;
twin_aAx[2].lrHomeStart:= twin_lrHomeStartP1;	twin_aAx[2].lrHomeVel:= twin_lrHomeVelP1;
FOR i:= 3 TO 6 DO
	twin_aAx[i].lrModulo:= 3600.0;		// as MOTIONS_INIT: SetAxisTypeModulo(3600)
	twin_aAx[i].lrHomeVel:= 1000.0;
END_FOR

tNow:= TIME();
IF xFirst THEN
	tLast:= tNow;
	xFirst:= FALSE;
END_IF
lrDt:= TIME_TO_LREAL(tNow - tLast) / 1000.0;
tLast:= tNow;
IF lrDt > 0.1 THEN		// breakpoint / stop of the simulator
	lrDt:= 0.1;
END_IF

FOR i:= 1 TO TW_NAX DO
	IF NOT twin_aAx[i].xPowered THEN
		twin_aAx[i].iMode:= 0;
		twin_aAx[i].lrVel:= 0;
	ELSIF (twin_aAx[i].iMode <> 0) AND (lrDt > 0) THEN
		// velocity wanted now
		IF (twin_aAx[i].iMode = 1) OR (twin_aAx[i].iMode = 4) THEN
			IF twin_aAx[i].lrVmax <= 0 THEN twin_aAx[i].lrVmax:= 100; END_IF
			IF twin_aAx[i].lrDec <= 0 THEN twin_aAx[i].lrDec:= 1.0E6; END_IF
			lrD:= twin_aAx[i].lrTarget - twin_aAx[i].lrRaw;
			lrVdes:= MIN(twin_aAx[i].lrVmax, SQRT(2.0 * twin_aAx[i].lrDec * ABS(lrD)));
			IF lrD < 0 THEN lrVdes:= -lrVdes; END_IF
		ELSIF twin_aAx[i].iMode = 2 THEN
			lrVdes:= twin_aAx[i].lrVcmd;
		ELSE
			lrVdes:= 0;
		END_IF
		// ramp to it: acceleration when speeding up, deceleration when slowing down
		IF (ABS(lrVdes) > ABS(twin_aAx[i].lrVel)) AND (lrVdes * twin_aAx[i].lrVel >= 0) THEN
			lrA:= twin_aAx[i].lrAcc;
		ELSE
			lrA:= twin_aAx[i].lrDec;
		END_IF
		IF lrA <= 0 THEN lrA:= 1.0E6; END_IF
		IF twin_aAx[i].lrVel < lrVdes THEN
			twin_aAx[i].lrVel:= MIN(twin_aAx[i].lrVel + lrA * lrDt, lrVdes);
		ELSE
			twin_aAx[i].lrVel:= MAX(twin_aAx[i].lrVel - lrA * lrDt, lrVdes);
		END_IF
		lrStep:= twin_aAx[i].lrVel * lrDt;
		// end of the command
		IF (twin_aAx[i].iMode = 1) OR (twin_aAx[i].iMode = 4) THEN
			IF (ABS(lrD) < 1.0E-6) OR ((lrD > 0) AND (lrStep >= lrD)) OR ((lrD < 0) AND (lrStep <= lrD)) THEN
				twin_aAx[i].lrRaw:= twin_aAx[i].lrTarget;
				twin_aAx[i].lrVel:= 0;
				twin_aAx[i].iMode:= 0;
				twin_aAx[i].xDone:= TRUE;
			ELSE
				twin_aAx[i].lrRaw:= twin_aAx[i].lrRaw + lrStep;
			END_IF
		ELSE
			twin_aAx[i].lrRaw:= twin_aAx[i].lrRaw + lrStep;
			IF (twin_aAx[i].iMode = 3) AND (twin_aAx[i].lrVel = 0) THEN
				twin_aAx[i].iMode:= 0;
				twin_aAx[i].xDone:= TRUE;
			END_IF
		END_IF
	END_IF
	twin_aAx[i].lrPos:= TW_AxWrap(i:= i, lrRaw:= twin_aAx[i].lrRaw);
	IF twin_aAx[i].iMode = 0 THEN		// standing: no growth of the raw position of a modulo axis
		twin_aAx[i].lrRaw:= twin_aAx[i].lrPos;
	END_IF
	IF NOT twin_aAx[i].xPowered THEN
		twin_aAx[i].etState:= DAL.MOIN.ET_AxisState.Disabled;
	ELSIF twin_aAx[i].iMode = 0 THEN
		twin_aAx[i].etState:= DAL.MOIN.ET_AxisState.Standstill;
	ELSIF twin_aAx[i].iMode = 2 THEN
		twin_aAx[i].etState:= DAL.MOIN.ET_AxisState.ContinuousMotion;
	ELSIF twin_aAx[i].iMode = 3 THEN
		twin_aAx[i].etState:= DAL.MOIN.ET_AxisState.Stopping;
	ELSIF twin_aAx[i].iMode = 4 THEN
		twin_aAx[i].etState:= DAL.MOIN.ET_AxisState.Homing;
	ELSE
		twin_aAx[i].etState:= DAL.MOIN.ET_AxisState.DiscreteMotion;
	END_IF
END_FOR
twin_lrPosN1:= twin_aAx[1].lrPos;
twin_lrPosP1:= twin_aAx[2].lrPos;
