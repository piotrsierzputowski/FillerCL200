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

G_Alarm_Array[R1].trigger(CLK:=xMBErr_Rotator1AxisError);
IF G_Alarm_Array[R1].trigger.Q THEN
	G_Alarm_Array[R1].details:=rotatormachine.R1_errorCode.errorString;
	G_Alarm_Array[R1].toSend:=TRUE;
END_IF

G_Alarm_Array[R2].trigger(CLK:=xMBErr_Rotator2AxisError);
IF G_Alarm_Array[R2].trigger.Q THEN
	G_Alarm_Array[R2].details:=rotatormachine.R2_errorCode.errorString;
	G_Alarm_Array[R2].toSend:=TRUE;
END_IF

G_Alarm_Array[R3].trigger(CLK:=xMBErr_Rotator3AxisError);
IF G_Alarm_Array[R3].trigger.Q THEN
	G_Alarm_Array[R3].details:=rotatormachine.R3_errorCode.errorString;
	G_Alarm_Array[R3].toSend:=TRUE;
END_IF

G_Alarm_Array[R4].trigger(CLK:=xMBErr_Rotator4AxisError);
IF G_Alarm_Array[R4].trigger.Q THEN
	G_Alarm_Array[R4].details:=rotatormachine.R4_errorCode.errorString;
	G_Alarm_Array[R4].toSend:=TRUE;
END_IF

G_Alarm_Array[ATV_R1R2].trigger(CLK:=xMBErr_Rotator12VacuumPumpFault);
IF G_Alarm_Array[ATV_R1R2].trigger.Q THEN
	G_Alarm_Array[ATV_R1R2].details:=rotatorMachine.rotator12VacumPump.drive.q_sErrorString;
	G_Alarm_Array[ATV_R1R2].toSend:=TRUE;
END_IF

G_Alarm_Array[ATV_R3R4].trigger(CLK:=xMBErr_Rotator34VacuumPumpFault);
IF G_Alarm_Array[ATV_R3R4].trigger.Q THEN
	G_Alarm_Array[ATV_R3R4].details:=rotatorMachine.rotator34VacumPump.drive.q_sErrorString;
	G_Alarm_Array[ATV_R3R4].toSend:=TRUE;
END_IF

G_Alarm_Array[PSE_Centr_L].trigger(CLK:=xMBErr_pseFillerCentr_L);
IF G_Alarm_Array[PSE_Centr_L].trigger.Q THEN
	G_Alarm_Array[PSE_Centr_L].details:=machine.pseFillerCentr_L.state.q_sErrorString;
	G_Alarm_Array[PSE_Centr_L].toSend:=TRUE;
END_IF

G_Alarm_Array[PSE_Centr_M].trigger(CLK:=xMBErr_pseFillerCentr_M);
IF G_Alarm_Array[PSE_Centr_M].trigger.Q THEN
	G_Alarm_Array[PSE_Centr_M].details:=machine.pseFillerCentr_M.drive.state.q_sErrorString;
	G_Alarm_Array[PSE_Centr_M].toSend:=TRUE;
END_IF

G_Alarm_Array[PSE_Centr_R].trigger(CLK:=xMBErr_pseFillerCentr_R);
IF G_Alarm_Array[PSE_Centr_R].trigger.Q THEN
	G_Alarm_Array[PSE_Centr_R].details:=machine.pseFillerCentr_R.state.q_sErrorString;
	G_Alarm_Array[PSE_Centr_R].toSend:=TRUE;
END_IF

G_Alarm_Array[PSE_Centr_Verif].trigger(CLK:=xMBErr_RotatorCameraMotorAdj);
IF G_Alarm_Array[PSE_Centr_Verif].trigger.Q THEN
	G_Alarm_Array[PSE_Centr_Verif].details:=rotatorMachine.pseRotatorCamera.state.q_sErrorString;
	G_Alarm_Array[PSE_Centr_Verif].toSend:=TRUE;
END_IF
