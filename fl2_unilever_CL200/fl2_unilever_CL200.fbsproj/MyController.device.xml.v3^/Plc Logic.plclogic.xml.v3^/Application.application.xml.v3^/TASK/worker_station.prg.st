__METADATA__
{
  "v3Meta": {
    "objectGuid": "75ecef57-f5c0-4ad9-a886-156451494d16",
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
PROGRAM worker_station
(*
	Purpose     : FIL-30b: code that exists on one filler only. FL1: rotators, centring PSE drives and global HMI buttons.
				  FL2: answers to the FL1 commands, other actions empty, axis states constant.
				  The program itself is not called, only its actions, from the common programs.
	Called from : POU_Main (stMachine, stPackML), POU_Medium (stMedium), POU_Slow (stSlow), worker_drives (stPump),
				  MOTION_DIAG (stAxisDiag), MB_SendAlarm (stAlarmText, stAlarmSend),
				  SR_Motion (stMotionData), MOTIONS_PWR (stSercosCheck, stAxisPower), MOTIONS_INIT (stAxisType, stAxisInit),
				  MOTIONS_MAIN (stMotions), MOTIONS_P1_GUARD (stPushIn), MB_StartStop (stHmiCmd), worker_Filler_packTagStCtrl (stCmdIn, stCmdAck),
				  MB_REFRESH (stHmiData), worker_Filler_PackML_U2 (stPackMLState, stInitLost),
				  worker_Filler_PML_station_ctrl (stClearing), MAN_AX_NOZZLES (stCentrHomeCmd, stCentrHome),
				  worker_actuators (stActSens, stActOut), worker_mc_filler (stComm),
				  worker_machine (stSafetyIn, stStacklight, stAirIn, stAirCheck), worker_machine.config (stFillerMode),
				  MAN_INIT (stInitIn, stCentrWorkCheck, stCentrWorkStart, stCentrWork, stInitEnd)
*)
VAR_OUTPUT
	xSercosLost		: BOOL;		// any station axis without Sercos communication
	xAxesPowered	: BOOL;		// all station axes powered on
	xAxesError		: BOOL;		// any station axis in ErrorStop
	xAbortCmd		: BOOL;		// abort command from the other filler
	wFillerMode		: WORD;		// own mode: 0 production, 1 cleaning, 2 venting, 3 off
	diGoodCounter	: DINT;		// good bottles shown on HMI
	wPerformance	: WORD;		// performance shown on HMI
	xCentrHomeDone	: BOOL;		// centring PSE drives in home position
	xCentrHomeError	: BOOL;		// centring PSE drives: homing stopped by error or alarm
	xCentrSensSkip	: BOOL;		// centring sensors checked by the other filler
	xOtherPushValid	: BOOL;		// P1 position of the other filler valid
	rOtherPushReach	: REAL;		// [0.1 mm] farthest P1 position of the other filler: actual or target
	iOtherCnt		: INT;		// life counter of the other filler
	xCentrInWorkPos	: BOOL;		// centring PSE in work position, no move needed
	xCentrWorkStarted	: BOOL;	// centring PSE: move to work position started
	xCentrWorkDone	: BOOL;		// centring PSE in work position after the move
	xCentrWorkError	: BOOL;		// centring PSE: move stopped by error, HMI stop or alarm
END_VAR
VAR
	byteMode		: BYTE;
	wGlobalState	: WORD;
	nStackState		: DINT;
	xStackTankLow	: BOOL;
	TON_CentrWork	: TON;
	TON_CentrStop	: TON;
END_VAR
VAR CONSTANT
	CENTR_POS_TOL		: REAL := 1.0;		// [mm] centring PSE in work position
	CENTR_WORK_SKIP_TOL	: REAL := 1.5;		// [mm] centring PSE closer to the work position: no move
	TIM_CENTR_START		: TIME := T#3S;		// FL1 takes the request of the work position
	TIM_CENTR_WORK		: TIME := T#130S;	// longer than start + move timeout of FB_PSE_x3 (5 s + 120 s)
	TIM_CENTR_STOP		: TIME := T#500MS;	// stop request long enough for FL1 to read it
END_VAR
__IMPLEMENTATION__
;
