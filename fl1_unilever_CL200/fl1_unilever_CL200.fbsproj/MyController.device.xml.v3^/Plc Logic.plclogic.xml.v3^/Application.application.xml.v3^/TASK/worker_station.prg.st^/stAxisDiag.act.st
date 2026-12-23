__METADATA__
{
  "v3Meta": {
    "objectGuid": "3718486b-160f-4e1a-9a1d-888c9b696709",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ################################################################ *)
rotatorMachine.R1_errorCode(
	wErrorCode:=iuiDRV_R1_ErrorCode,
	wDriveStatus:=iuiDRV_R1_Status,
	xAlarm := xMBErr_Rotator1AxisError,
	dynamicTextNumber:=11);
	
(* ################################################################ *)
rotatorMachine.R2_errorCode(
	wErrorCode:=iuiDRV_R2_ErrorCode,
	wDriveStatus:=iuiDRV_R2_Status,
	xAlarm := xMBErr_Rotator2AxisError,
	dynamicTextNumber:=12);

(* ################################################################ *)
rotatorMachine.R3_errorCode(
	wErrorCode:=iuiDRV_R3_ErrorCode,
	wDriveStatus:=iuiDRV_R3_Status,
	xAlarm := xMBErr_Rotator3AxisError,
	dynamicTextNumber:=13);

(* ################################################################ *)
rotatorMachine.R4_errorCode(
	wErrorCode:=iuiDRV_R4_ErrorCode,
	wDriveStatus:=iuiDRV_R4_Status,
	xAlarm := xMBErr_Rotator4AxisError,
	dynamicTextNumber:=14);
