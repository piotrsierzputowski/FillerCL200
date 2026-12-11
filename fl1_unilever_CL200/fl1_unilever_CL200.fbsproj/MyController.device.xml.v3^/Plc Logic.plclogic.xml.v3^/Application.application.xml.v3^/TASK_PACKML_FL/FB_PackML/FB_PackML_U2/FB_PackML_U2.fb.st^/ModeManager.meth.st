__METADATA__
{
  "v3Meta": {
    "objectGuid": "510141ae-4b1f-40cf-8f7f-a31ceea19bbf",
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
METHOD PRIVATE ModeManager
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF packMLCommand.UnitModeChangeRequest THEN
	fbUnitModeManager.CmdChangeUnitMode (i_diValue := packMLCommand.UnitMode,
										 q_etResult => etResultModeManager,
										 q_sResultMsg => sResultMsgModeManager);
END_IF 

IF (etResultModeManager = PackML.ET_Result.Ok)  THEN
	packMLCommand.UnitModeChangeRequest := FALSE;
END_IF


PackML.FC_SetAlarm(
	i_xSetAlarm							:= xErrorModeManager,
	i_xAlarmAck							:= xAlarmAck,
	iq_stSetAlarm						:= stAlarmModeManager,
	iq_astActiveAlarms					:= packMLAdmin.Alarm,
	iq_astAlarmHistory					:= packMLAdmin.AlarmHistory,
	iq_diNumberOfActiveAlarms			:= diNumberOfActiveAlarms
);
IF packMLStatus.UnitModeCurrent = packMLCommand.UnitMode THEN packMLCommand.UnitModeChangeRequest := FALSE; END_IF


// Execute the Method for the current state of the active UnitMode 
fbUnitModeManager.ExecuteCurrentState ();	

// update the Status tags
//GVL.Status.StateCurrent := fbUnitModeManager.etStateCurrent;
//GVL.Status.UnitModeCurrent := fbUnitModeManager.ifUnitModeCurrent.diValue;

//packMLStatus.StateCurrent:= fbUnitModeManager.etStateCurrent;
packMLStatus.UnitModeCurrent:= fbUnitModeManager.ifUnitModeCurrent.diValue;
diEnterMode:= fbUnitModeManager.ifUnitModeCurrent.diValue;

