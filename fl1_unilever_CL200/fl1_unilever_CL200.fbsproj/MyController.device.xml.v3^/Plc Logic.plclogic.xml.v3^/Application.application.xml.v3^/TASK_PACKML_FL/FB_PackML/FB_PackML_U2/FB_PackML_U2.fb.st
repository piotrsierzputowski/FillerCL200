__METADATA__
{
  "v3Meta": {
    "objectGuid": "b97c2991-65e1-4ebc-9880-83d8880be854",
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
FUNCTION_BLOCK FB_PackML_U2
VAR
	k : USINT;
END_VAR
VAR CONSTANT
	numberOfModes				: DINT := 7;
	maxUserAlarms				: DINT := 100;
END_VAR
VAR_INPUT
	enable						: BOOL;
	config						: PackML_CONFIG;
END_VAR
VAR_OUTPUT
	state						: PackML_STATE;
END_VAR
VAR_IN_OUT
	visu						: PackML_U2_visu_Type;
END_VAR
VAR
	InternalCmd					: PackML_InternalCmd_Type;
	
	astMode						: ARRAY[1..numberOfModes] OF PackML.ST_UnitModeDefinition;

	packMLStatus				: PackML.ST_Status;
	packMLAdmin					: PackML.ST_Administration;
	
	packMLCommand				: PackML.ST_Command;
	
	axConsumedProduct			: ARRAY [1..PackML.GPL.Gc_uiNumberOfConsumedProducts] OF BOOL;
	axProcessedProduct			: ARRAY [1..PackML.GPL.Gc_uiNumberOfProcessedProducts] OF BOOL;
	axDefectiveProduct			: ARRAY [1..PackML.GPL.Gc_uiNumberOfDefectiveProducts] OF BOOL;
	
	xCommandAcknowledge 		: BOOL;
	diStateRequested			: DINT;
	
	// packML fb ModeManager
	fbUnitModeManager 			: PackML.FB_UnitModeManager2;
	
	xEnable						: BOOL;
	xActiveModeManager			: BOOL;
	xErrorModeManager			: BOOL;
	xReadyModeManager			: BOOL;
	etResult					: PackML.ET_Result;
	sResultText					: STRING[80];
	xModeChangeDone				: BOOL;
	diEnterMode					: DINT;
	xModeChangeRequestRejected	: BOOL;
	
	// packML fb DataManagement
	fbDataManagement			: PackML.FB_DataManagement;
	xDataManagementActive		: BOOL;
	sResultTextDataManagement	: STRING[80];	
	etResultDataManagement		: PackML.ET_Result;
	xError						: BOOL;
	xReady						: BOOL;
	xReset						: BOOL;
	nOldTimeBefReset			: DINT;
	
	// packMl fb's alarms
	stAlarmDataManagement		: PackML.ST_InitAlarm;
	stAlarmModeManager			: PackML.ST_InitAlarm;
	
	// mode changed
	stAlarm1					: PackML.ST_InitAlarm;
	stAlarm2					: PackML.ST_InitAlarm;
	stAlarm3					: PackML.ST_InitAlarm;
	stAlarm4					: PackML.ST_InitAlarm;
	stAlarm5					: PackML.ST_InitAlarm;
	stAlarm6					: PackML.ST_InitAlarm;
	
	stAlarmUser					: ARRAY[1..maxUserAlarms] OF PackML_UserAlarm_Type;
	xAlarmAck					: BOOL;
	diNumberOfActiveAlarms		: DINT;
	xLeaveStateAborted			: BOOL;
	xLeaveStateStopped			: BOOL;
	xLeaveStateHeld				: BOOL;
	etStateOld					: PackML.ET_States; // auxilliary flag indicateing the old state for determining the PackTag StopReason
	xLeaveStateSuspended		: BOOL;
	xEndProduction: BOOL;


	
	xUnitModeProdDefined		: BOOL;
	xUnitModeMaintenanceDefined	: BOOL;
	xUnitModeManualDefined		: BOOL;
	xUnitModeChangeoverDefined	: BOOL;
	xUnitModeCleaningDefined	: BOOL;
	xUnitModeVentingDefined		: BOOL;
	xUnitModeEmptyingDefined	: BOOL;
	
	
	fbStateModelUnitMode1		 : FB_Production_U2;
	fbStateModelUnitMode2		 : FB_Maintenance_U2;
	fbStateModelUnitMode3		 : FB_Manual_U2;
	fbStateModelUnitModeChg		 : FB_ChangeOver_U2;
	fbStateModelUnitModeCleaning : FB_Cleaning_U2;
	fbStateModelUnitModeVenting	 : FB_Venting_U2;
	fbStateModelUnitModeEmptying : FB_Emptying_U2;
	
	
	etResultModeManager			: PackML.ET_Result;
	sResultMsgModeManager 		: STRING;
	
	iCheckStateFullPackML		: INT;
END_VAR
__IMPLEMENTATION__
IF enable THEN
	Init();
	
	Define_Unit_Modes ();
	//=================================================================================
	CmdInterpretation();
	
	ModeManager();
	DataManagement();
	SetAlarm();
	
	//=================================================================================
	Automatic();
	Maintenance();
	Manual();
	Changeover ();
	Cleaning ();
	Venting ();
	Emptying ();
	
	//=================================================================================
	UpdateOutputState();
	setStationAborted();
END_IF
