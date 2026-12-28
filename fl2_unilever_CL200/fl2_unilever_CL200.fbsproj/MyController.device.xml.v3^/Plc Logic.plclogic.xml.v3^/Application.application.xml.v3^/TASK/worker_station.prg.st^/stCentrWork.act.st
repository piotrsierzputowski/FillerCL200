__METADATA__
{
  "v3Meta": {
    "objectGuid": "58979c21-93ad-4e89-89b9-cf2560e956b6",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Centring PSE moved by FL1: done, error on drive error, timeout, stop from HMI or alarm
xCentrWorkDone:= FALSE;
xCentrWorkError:= FALSE;

TON_CentrWork(IN:= TRUE, PT:= TIM_CENTR_WORK, Q=> , ET=> );
IF ETH_FL1ToFL2_CenterPSEDone OR (ABS (ETH_FL1ToFL2_CenterPSEActPos - ETH_FL1ToFL2_CenterPSEPos) <= CENTR_POS_TOL) THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	xCentrWorkDone:= TRUE;
ELSIF ETH_FL1ToFL2_CenterPSEError OR TON_CentrWork.Q THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	xMBErr_PozCentr:= TRUE;
	xCentrWorkError:= TRUE;
ELSIF xMBStop_INIT OR machine.state.globalAlarm THEN
	ETH_FL2ToFL1_CentrPSE_MoveWork:= FALSE;
	ETH_FL2ToFL1_CentrPSE_Stop:= TRUE;
	xCentrWorkError:= TRUE;
END_IF
