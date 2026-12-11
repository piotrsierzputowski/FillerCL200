__METADATA__
{
  "v3Meta": {
    "objectGuid": "f23095b9-8f89-453e-ab20-f3d56ca0c191",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
IF (NOT i_stParam.config) THEN
	RETURN;	
END_IF

fbGET_STATE_ATV320(
NETWORK:= UINT_TO_USINT(i_uiNetworkID),
Enable:= NOT fbGET_STATE_ATV320.CONFIRM, 
Timeout:= 1500,
Device:= UINT_TO_USINT(i_uiNodeID),
); 

//############## Can OK status elaboration ############## 

IF fbGET_STATE_ATV320.STATE = CIA405.DEVICE_STATE.OPERATIONAL THEN
	q_stState.can_OK := TRUE ;
ELSIF fbGET_STATE_ATV320.STATE = CIA405.DEVICE_STATE.NOT_AVAIL OR 
		fbGET_STATE_ATV320.STATE = CIA405.DEVICE_STATE.UNKNOWN OR 
	 	fbGET_STATE_ATV320.STATE = CIA405.DEVICE_STATE.STOPPED OR 
	 	fbGET_STATE_ATV320.STATE = CIA405.DEVICE_STATE.PRE_OPERATIONAL 
THEN 
	 q_stState.can_OK := FALSE ; 
END_IF 

//############## Can node reset ############## 
(*
fbNMT_ATV320
(
	NETWORK:= UINT_TO_USINT(i_uiNetworkID), 
	ENABLE:= xCanNodeReset, 
	TIMEOUT:= 1000, 
	CONFIRM=> , 
	ERROR=> , 
	DEVICE:= UINT_TO_USINT (i_uiNodeID), 
	STATE:= CIA405.TRANSITION_STATE.RESET_NODE
); 

IF fbNMT_ATV320.ENABLE THEN
	xCanNodeReset := FALSE;
END_IF;
*)
