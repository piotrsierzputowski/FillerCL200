__METADATA__
{
  "v3Meta": {
    "objectGuid": "6b05e1dd-eb2e-471a-815f-e2d693d36e32",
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
PROGRAM MOTION_DIAG
(*
	Purpose     : Evaluates drive error codes and status for nozzle (Y), centring (P) and rotator R1-R4 drives and raises the related axis alarms.
	Called from : POU_Slow
*)
VAR
END_VAR
__IMPLEMENTATION__
machine.Y_errorCode(
	wErrorCode:=iuiDRV_Y_ErrorCode,
	wDriveStatus:=iuiDRV_Y_Status,
	xAlarm := xMBErr_NozzleAxis,
	dynamicTextNumber:=9);	// HMI FL1.ALARM.2 (11 = FL2.ALARM.2)
	
(* ################################################################ *)
machine.P_errorCode(
	wErrorCode:=iuiDRV_P_ErrorCode,
	wDriveStatus:=iuiDRV_P_Status,
	xAlarm := xMBErr_HNozzleDriveAxis,
	dynamicTextNumber:=10);	// HMI FL1.ALARM.128 (12 = FL2.ALARM.128)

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


