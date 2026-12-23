__METADATA__
{
  "v3Meta": {
    "objectGuid": "2fb9bfef-5368-4ac6-850e-e929d49ff3b9",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
G_Alarm_Array[Y_Drive].trigger(CLK:=xMBErr_NozzleAxis);
IF G_Alarm_Array[Y_Drive].trigger.Q THEN
	G_Alarm_Array[Y_Drive].details:=machine.Y_errorCode.errorString;
	G_Alarm_Array[Y_Drive].toSend:=TRUE;
END_IF

G_Alarm_Array[P_Drive].trigger(CLK:=xMBErr_HNozzleDriveAxis);
IF G_Alarm_Array[P_Drive].trigger.Q THEN
	G_Alarm_Array[P_Drive].details:=machine.P_errorCode.errorString;
	G_Alarm_Array[P_Drive].toSend:=TRUE;
END_IF

G_Alarm_Array[CPX_1].trigger(CLK:=xMBErr_FestoCPX);
IF G_Alarm_Array[CPX_1].trigger.Q THEN
	G_Alarm_Array[CPX_1].details:=machine.CPX_1.drive.q_sErrorString;
	G_Alarm_Array[CPX_1].toSend:=TRUE;
END_IF

G_Alarm_Array[CPX_2].trigger(CLK:=xMBErr_FestoCPX_Burkert1);
IF G_Alarm_Array[CPX_2].trigger.Q THEN
	G_Alarm_Array[CPX_2].details:=machine.CPX_1_1.drive.q_sErrorString;
	G_Alarm_Array[CPX_2].toSend:=TRUE;
END_IF

G_Alarm_Array[CPX_3].trigger(CLK:=xMBErr_FestoCPX_Burkert2);
IF G_Alarm_Array[CPX_3].trigger.Q THEN
	G_Alarm_Array[CPX_3].details:=machine.CPX_1_2.drive.q_sErrorString;
	G_Alarm_Array[CPX_3].toSend:=TRUE;
END_IF

worker_station.stAlarmText ();
