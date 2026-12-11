__METADATA__
{
  "v3Meta": {
    "objectGuid": "86f8001c-2c33-4c2e-8947-667aad0c1093",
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
METHOD delayStart
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ####################################################################### *)

CASE distep_DelayStart OF
(* ###################################### *)
0:
TON_First_on(IN:= FALSE , PT:= , Q=> , ET=> );
IF (NOT TON_First_on.Q) AND (NOT xFirstOn) THEN
	xEnableProgChange:= FALSE;
	distep_DelayStart:= 10;
END_IF

(* ###################################### *)
10:
timDelayStart:= T#100MS;
IF (param.camType = CAM_TYPE._OMRON) THEN
	timDelayStart:= T#1S;
ELSIF (param.camType = CAM_TYPE._OMRON_FQ) THEN 	
	timDelayStart:= T#1S;
ELSIF (param.camType = CAM_TYPE._OMRON_FQ) THEN 	
	timDelayStart:= T#1S;
ELSIF (param.camType = CAM_TYPE._SICK) THEN 	
	timDelayStart:= T#1S;
ELSIF (param.camType = CAM_TYPE._COGNEX) THEN 	
	timDelayStart:= T#20S;
END_IF
distep_DelayStart:= 20;

(* ###################################### *)
20:
TON_First_on(IN:= TRUE , PT:= timDelayStart, Q=> , ET=> );
IF TON_First_on.Q THEN
	distep_DelayStart:= 30;	
END_IF

(* ###################################### *)
30:
camTCP.Close ();
//camTCP.ResetResult();
ui_previousCameraProgram:= -1;
state.connected:= FALSE;

xFirstOn:= TRUE;
xEnableProgChange:= TRUE;
distep_DelayStart:= 0;

END_CASE
(* ####################################################################### *)
