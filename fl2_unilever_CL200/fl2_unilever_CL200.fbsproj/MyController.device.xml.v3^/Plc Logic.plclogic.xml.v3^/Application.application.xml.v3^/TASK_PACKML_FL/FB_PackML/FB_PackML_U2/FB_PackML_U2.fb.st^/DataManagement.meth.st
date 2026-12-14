__METADATA__
{
  "v3Meta": {
    "objectGuid": "371e638c-2044-42df-9224-cd2a1b9d9ca9",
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
METHOD PRIVATE DataManagement
VAR_INPUT
END_VAR
__IMPLEMENTATION__
fbDataManagement(
	i_xEnable							:= TRUE,
	i_xResetTimerCounter				:= xReset,
	i_diUnitModeCurrent					:= packMLStatus.UnitModeCurrent,
	i_diStateCurrent					:= packMLStatus.StateCurrent,
	i_axConsumedProduct					:= axConsumedProduct,
	i_axProcessedProduct				:= axProcessedProduct,
	i_axDefectiveProduct				:= axDefectiveProduct,
	i_pstAdmin							:= ADR(packMLAdmin),
	q_xActive							=> xDataManagementActive,
	q_xError							=> xError,
	q_etResult							=> etResultDataManagement,
	q_sResultMsg						=> sResultTextDataManagement
);

PackML.FC_SetAlarm(
	i_xSetAlarm							:= xError,
	i_xAlarmAck							:= xAlarmAck,
	iq_stSetAlarm						:= stAlarmDataManagement,
	iq_astActiveAlarms					:= packMLAdmin.Alarm,
	iq_astAlarmHistory					:= packMLAdmin.AlarmHistory,
	iq_diNumberOfActiveAlarms			:= diNumberOfActiveAlarms
);

IF nOldTimeBefReset > packMLAdmin.ModeCumulativeTime[packMLStatus.UnitModeCurrent] THEN xReset := FALSE; END_IF

// machine designed efficiency
packMLAdmin.MachDesignSpeed := DINT_TO_REAL(config.machDesignSpeed);
