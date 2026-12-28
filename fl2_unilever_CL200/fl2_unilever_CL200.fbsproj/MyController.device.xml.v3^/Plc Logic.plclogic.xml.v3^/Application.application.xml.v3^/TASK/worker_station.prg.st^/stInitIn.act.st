__METADATA__
{
  "v3Meta": {
    "objectGuid": "56b27720-b646-4033-8a0a-52cb064f2c85",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
xOtherInFillingPos:= ETH_FL1ToFL2_NozzleH_FillingPos;
machine.state.centerPseSafetyPos:= ETH_FL1ToFL2_CenterPseSafetyPos;

// request of the work position to FL1: released without power and in position
IF (NOT machine.state.emergencyDelayed) OR (ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= CENTR_POS_TOL) THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
END_IF

// stop request to FL1: long enough to be read, then released so that FL1 can move the centring
TON_CentrStop(IN:= ETH_FL2ToFL1_CentrPSE_Stop, PT:= SEL(twin_xSimInputs, TIM_CENTR_STOP, T#2S), Q=> , ET=> );	// digital twin: 2 s, slower relay
IF TON_CentrStop.Q THEN
	ETH_FL2ToFL1_CentrPSE_Stop:= FALSE;
END_IF
