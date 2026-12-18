__METADATA__
{
  "v3Meta": {
    "objectGuid": "b1b2988e-b579-42a8-857e-5a47acfdbe5b",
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
// Digital twin: hides selected alarms in the simulator (no PSE / PDP / FL2 / MC / CPX in the simulator -> communication
// alarms -> globalAlarm -> PackML Abort). Called right before ALARMS (filler words) and ALARMS_TANK (tank words), after the
// words were rebuilt from the xMBErr_* bits, so the masked bits do not reach xMBErr_FAULT / xTank_MBErr_FAULT.
// The xMBErr_* bits themselves stay set; only the alarm words are masked. Inactive while twin_xAlarmMask = FALSE.
PROGRAM worker_twinAlarmMask
VAR_INPUT
	xTank	: BOOL;		// FALSE: wMBErr0..9 (before ALARMS), TRUE: g_W_Tank_MBErr0..4 (before ALARMS_TANK)
END_VAR
__IMPLEMENTATION__
IF NOT xTank THEN
	twin_wErrRaw0:= wMBErr0;	IF twin_xAlarmMask THEN wMBErr0:= wMBErr0 AND NOT twin_wErrMask0; END_IF
	twin_wErrRaw1:= wMBErr1;	IF twin_xAlarmMask THEN wMBErr1:= wMBErr1 AND NOT twin_wErrMask1; END_IF
	twin_wErrRaw2:= wMBErr2;	IF twin_xAlarmMask THEN wMBErr2:= wMBErr2 AND NOT twin_wErrMask2; END_IF
	twin_wErrRaw3:= wMBErr3;	IF twin_xAlarmMask THEN wMBErr3:= wMBErr3 AND NOT twin_wErrMask3; END_IF
	twin_wErrRaw4:= wMBErr4;	IF twin_xAlarmMask THEN wMBErr4:= wMBErr4 AND NOT twin_wErrMask4; END_IF
	twin_wErrRaw5:= wMBErr5;	IF twin_xAlarmMask THEN wMBErr5:= wMBErr5 AND NOT twin_wErrMask5; END_IF
	twin_wErrRaw6:= wMBErr6;	IF twin_xAlarmMask THEN wMBErr6:= wMBErr6 AND NOT twin_wErrMask6; END_IF
	twin_wErrRaw7:= wMBErr7;	IF twin_xAlarmMask THEN wMBErr7:= wMBErr7 AND NOT twin_wErrMask7; END_IF
	twin_wErrRaw8:= wMBErr8;	IF twin_xAlarmMask THEN wMBErr8:= wMBErr8 AND NOT twin_wErrMask8; END_IF
	twin_wErrRaw9:= wMBErr9;	IF twin_xAlarmMask THEN wMBErr9:= wMBErr9 AND NOT twin_wErrMask9; END_IF
ELSE
	twin_wTankRaw0:= g_W_Tank_MBErr0;	IF twin_xAlarmMask THEN g_W_Tank_MBErr0:= g_W_Tank_MBErr0 AND NOT twin_wTankMask0; END_IF
	twin_wTankRaw1:= g_W_Tank_MBErr1;	IF twin_xAlarmMask THEN g_W_Tank_MBErr1:= g_W_Tank_MBErr1 AND NOT twin_wTankMask1; END_IF
	twin_wTankRaw2:= g_W_Tank_MBErr2;	IF twin_xAlarmMask THEN g_W_Tank_MBErr2:= g_W_Tank_MBErr2 AND NOT twin_wTankMask2; END_IF
	twin_wTankRaw3:= g_W_Tank_MBErr3;	IF twin_xAlarmMask THEN g_W_Tank_MBErr3:= g_W_Tank_MBErr3 AND NOT twin_wTankMask3; END_IF
	twin_wTankRaw4:= g_W_Tank_MBErr4;	IF twin_xAlarmMask THEN g_W_Tank_MBErr4:= g_W_Tank_MBErr4 AND NOT twin_wTankMask4; END_IF
END_IF
