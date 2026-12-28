__METADATA__
{
  "v3Meta": {
    "objectGuid": "33d49c0c-2c4f-40b0-9053-11ea95bd4afe",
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
PROGRAM MOTIONS_P1_GUARD
(*
	Purpose     : FIL-74: collision guard of the horizontal axes P1 of both fillers. The axes move towards each other, each counted
				  from its own home, so the distance is safe while the sum of both positions stays below P1_SUM_MAX.
				  Position of the other filler unknown: only positions up to P1_FREE_POS and the service jog are allowed.
				  Moves towards the own home are always allowed.
	Called from : MOTIONS_MAIN, before MOTIONS_JOG and MOTIONS_DRIVES
*)
VAR_OUTPUT
	xPosValid		: BOOL;		// own position valid: homed, no axis error, Sercos ok (sent to the other filler)
	rReach			: REAL;		// [0.1 mm] farthest own position: actual or target of the running move (sent to the other filler)
	xOtherKnown		: BOOL;		// position of the other filler valid and up to date
	rMaxPos			: REAL;		// [0.1 mm] farthest position allowed now
	xMoveDenied		: BOOL;		// move to MovePos_P1.param.target not allowed
	xMoveActive		: BOOL;		// MovePos_P1 is working
	xJogOutOk		: BOOL;		// jog towards the bottles allowed
END_VAR
VAR
	rPos			: REAL;		// [0.1 mm] actual position
	iOtherCntOld	: INT;
	TON_OtherData	: TON;
END_VAR
VAR CONSTANT
	P1_SUM_MAX		: REAL := 8780.0;	// [0.1 mm] distance between the homes - smallest allowed distance of the axes, to be measured on the machine
	P1_FREE_POS		: REAL := 300.0;	// [0.1 mm] position always allowed, wait position must be below
	P1_POS_TOL		: REAL := 15.0;		// [0.1 mm] target closer than this: no real move
	TIM_OTHER_DATA	: TIME := T#300MS;	// counter of the other filler stands still: position unknown
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################### *)
// Own position
rPos:= LREAL_TO_REAL (TW_AxPos(P1_Axis.Axis));
xPosValid:= xPushAxisHomed AND (TW_AxState(P1_Axis.Axis) <> DAL.MOIN.ET_AxisState.ErrorStop) AND
	(twin_xSimInputs OR		// digital twin: no Sercos in the simulator
	((P1_Axis.SercosDiagnostics.ConnectionState <> S3M.ET_SlaveCommunicationState.NoCommunication) AND
	(P1_Axis.SercosDiagnostics.ConnectionState <> S3M.ET_SlaveCommunicationState.NoData)));

// step of the block: state.runing is cleared by every call of startMove
xMoveActive:= (machine.MovePos_P1.state.distep <> 0);
rReach:= rPos;
IF xMoveActive THEN
	rReach:= MAX (rPos, machine.MovePos_P1.param.target);
END_IF

(* ############################################################################################################################### *)
// Position of the other filler
worker_station.stPushIn ();
TON_OtherData(IN:= (worker_station.iOtherCnt = iOtherCntOld), PT:= SEL(twin_xSimInputs, TIM_OTHER_DATA, T#3S), Q=> , ET=> );	// digital twin: 3 s, slower relay
iOtherCntOld:= worker_station.iOtherCnt;
xOtherKnown:= worker_station.xOtherPushValid AND (NOT TON_OtherData.Q);

(* ############################################################################################################################### *)
// Farthest allowed position
rMaxPos:= P1_FREE_POS;
IF xOtherKnown THEN
	rMaxPos:= MAX (P1_SUM_MAX - worker_station.rOtherPushReach, P1_FREE_POS);
END_IF

// Positioning: used as autorisation of MovePos_P1, also during the move
xMoveDenied:= (machine.MovePos_P1.param.target > (rPos + P1_POS_TOL)) AND (machine.MovePos_P1.param.target > rMaxPos);

(* ############################################################################################################################### *)
// Jog towards the bottles
IF (NOT xOtherKnown) THEN
	xJogOutOk:= TRUE;	// service jog, no distance check
ELSIF xPosValid THEN
	xJogOutOk:= (rPos < rMaxPos);
ELSE
	xJogOutOk:= (worker_station.rOtherPushReach <= P1_FREE_POS);	// own position unknown: only when the other filler is at its home
END_IF

// The jog command is cleared: autorisation of the jog block does not stop a running move
IF xCcw_Push AND (NOT xJogOutOk) THEN
	xCcw_Push:= FALSE;
	IF machine.Jog_P1.runing THEN
		xMBErr_HNozzleDriveCollision:= TRUE;
	ELSE
		xMBErr_OtherFillerInWrongPos:= TRUE;
	END_IF
END_IF
