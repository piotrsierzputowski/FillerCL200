__METADATA__
{
  "v3Meta": {
    "objectGuid": "0889e411-0590-4316-857e-e5b28d2fbf56",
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
METHOD PRIVATE SetAlarm
VAR_INPUT
END_VAR
VAR
	index_i : DINT := 1;
END_VAR
__IMPLEMENTATION__
(* machine mode changed *)

// Producing Mode Selected
PackML.FC_SetAlarm(
	i_xSetAlarm							:= packMLStatus.UnitModeCurrent = PackML.ET_Modes.Producing,
	i_xAlarmAck							:= TRUE,
	iq_stSetAlarm						:= stAlarm1,
	iq_astActiveAlarms					:= packMLAdmin.Alarm,
	iq_astAlarmHistory					:= packMLAdmin.AlarmHistory,
	iq_diNumberOfActiveAlarms			:= diNumberOfActiveAlarms
);

// Maintenance Mode Selected
PackML.FC_SetAlarm(
	i_xSetAlarm							:= packMLStatus.UnitModeCurrent = PackML.ET_Modes.Maintenance,
	i_xAlarmAck							:= TRUE,
	iq_stSetAlarm						:= stAlarm2,
	iq_astActiveAlarms					:= packMLAdmin.Alarm,
	iq_astAlarmHistory					:= packMLAdmin.AlarmHistory,
	iq_diNumberOfActiveAlarms			:= diNumberOfActiveAlarms
);

// Manual Mode Selected
PackML.FC_SetAlarm(
	i_xSetAlarm							:= packMLStatus.UnitModeCurrent = PackML.ET_Modes.Manual,
	i_xAlarmAck							:= TRUE,
	iq_stSetAlarm						:= stAlarm3,
	iq_astActiveAlarms					:= packMLAdmin.Alarm,
	iq_astAlarmHistory					:= packMLAdmin.AlarmHistory,
	iq_diNumberOfActiveAlarms			:= diNumberOfActiveAlarms
);

(* user alarms *)
FOR	index_i := 1 TO maxUserAlarms BY 1 DO
	PackML.FC_SetAlarm(
		i_xSetAlarm							:= stAlarmUser[index_i].activate,
		i_xAlarmAck							:= xAlarmAck,
		iq_stSetAlarm						:= stAlarmUser[index_i].stAlarm,
		iq_astActiveAlarms					:= packMLAdmin.Alarm,
		iq_astAlarmHistory					:= packMLAdmin.AlarmHistory,
		iq_diNumberOfActiveAlarms			:= diNumberOfActiveAlarms
	);
	
	IF xAlarmAck THEN stAlarmUser[index_i].activate := FALSE; END_IF
END_FOR

IF state.alarm.numberOfActiveAlarms < 1 THEN xAlarmAck := FALSE; END_IF
