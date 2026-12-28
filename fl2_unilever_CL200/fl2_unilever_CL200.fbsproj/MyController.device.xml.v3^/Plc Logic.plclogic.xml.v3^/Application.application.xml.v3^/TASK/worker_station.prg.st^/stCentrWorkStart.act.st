__METADATA__
{
  "v3Meta": {
    "objectGuid": "578c82cf-612d-454f-b497-8d0d3551777c",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// The centring PSE belongs to FL1: move requested over ETH, FL1 clears Done of the previous move when it takes the request
xCentrWorkStarted:= FALSE;
xCentrWorkError:= FALSE;

ETH_FL2ToFL1_CentrPSE_MoveWork:= TRUE;
TON_CentrWork(IN:= TRUE, PT:= SEL(twin_xSimInputs, TIM_CENTR_START, T#10S), Q=> , ET=> );	// digital twin: 10 s, slower relay
IF (NOT ETH_FL1ToFL2_CenterPSEDone) THEN
	xCentrWorkStarted:= TRUE;
ELSIF TON_CentrWork.Q THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	xMBErr_PozCentr:= TRUE;
	xCentrWorkError:= TRUE;
ELSIF xMBStop_INIT OR machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	xCentrWorkError:= TRUE;
END_IF
