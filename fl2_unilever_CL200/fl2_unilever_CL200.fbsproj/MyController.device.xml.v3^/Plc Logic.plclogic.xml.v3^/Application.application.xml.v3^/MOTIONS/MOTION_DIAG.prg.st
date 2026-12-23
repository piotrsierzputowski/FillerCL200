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
	Purpose     : Evaluates drive error codes and status for nozzle (Y), centring (P) and station (rotator) drives, error text for MB_SendAlarm.
	Called from : POU_Slow
*)
VAR
END_VAR
__IMPLEMENTATION__
machine.Y_errorCode(
	wErrorCode:=iuiDRV_Y_ErrorCode,
	wDriveStatus:=iuiDRV_Y_Status,
	xAlarm := xMBErr_NozzleAxis);
	
(* ################################################################ *)
machine.P_errorCode(
	wErrorCode:=iuiDRV_P_ErrorCode,
	wDriveStatus:=iuiDRV_P_Status,
	xAlarm := xMBErr_HNozzleDriveAxis);

(* ################################################################ *)
worker_station.stAxisDiag ();
