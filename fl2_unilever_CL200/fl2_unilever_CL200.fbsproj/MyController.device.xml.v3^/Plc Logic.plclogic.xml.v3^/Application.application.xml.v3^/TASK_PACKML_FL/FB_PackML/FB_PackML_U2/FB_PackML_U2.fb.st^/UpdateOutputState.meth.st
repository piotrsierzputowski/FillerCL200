__METADATA__
{
  "v3Meta": {
    "objectGuid": "69479c51-50a7-45d6-9c09-bea049723002",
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
METHOD PRIVATE UpdateOutputState
VAR_INPUT
END_VAR
__IMPLEMENTATION__
// work mode
state.workMode.nMode := packMLStatus.UnitModeCurrent;
IF packMLStatus.UnitModeCurrent = PackML.ET_Modes.Undefined 	THEN state.workMode.undefined := TRUE; visu.sCurrentMode := 'Undefined'; 			ELSE state.workMode.undefined := FALSE; 	END_IF
IF packMLStatus.UnitModeCurrent = PackML.ET_Modes.Producing 	THEN state.workMode.auto := TRUE; visu.sCurrentMode := 'Producing'; 				ELSE state.workMode.auto := FALSE; 			END_IF
IF packMLStatus.UnitModeCurrent = PackML.ET_Modes.Maintenance 	THEN state.workMode.maintenance := TRUE; visu.sCurrentMode := 'Maintenance'; 		ELSE state.workMode.maintenance := FALSE; 	END_IF
IF packMLStatus.UnitModeCurrent = PackML.ET_Modes.Manual 		THEN state.workMode.manual := TRUE; visu.sCurrentMode := 'Manual'; 					ELSE state.workMode.manual := FALSE; 		END_IF	

IF packMLStatus.UnitModeCurrent = 4								THEN state.workMode.changeover := TRUE; visu.sCurrentMode := 'Changeover'; 		ELSE state.workMode.changeover := FALSE;	END_IF
IF packMLStatus.UnitModeCurrent = 5								THEN state.workMode.cleaning := TRUE; 	visu.sCurrentMode := 'Cleaning'; 		ELSE state.workMode.cleaning := FALSE;		END_IF
IF packMLStatus.UnitModeCurrent = 6								THEN state.workMode.venting := TRUE; 	visu.sCurrentMode := 'Venting'; 		ELSE state.workMode.venting := FALSE;		END_IF
IF packMLStatus.UnitModeCurrent = 7								THEN state.workMode.emptying := TRUE; 	visu.sCurrentMode := 'Emptying'; 		ELSE state.workMode.emptying := FALSE;		END_IF

// work state
state.workState.nState := packMLStatus.StateCurrent;
IF packMLStatus.StateCurrent = PackML.ET_States.Undefined 		THEN state.workState.undefined := TRUE; visu.sCurrentState := 'Undefined'; 			ELSE state.workState.undefined := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Clearing 		THEN state.workState.clearing := TRUE; visu.sCurrentState := 'Clearing'; 			ELSE state.workState.clearing := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Stopped 		THEN state.workState.stopped := TRUE; visu.sCurrentState := 'Stopped'; 				ELSE state.workState.stopped := FALSE; 		END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Starting 		THEN state.workState.starting := TRUE; visu.sCurrentState := 'Starting'; 			ELSE state.workState.starting := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Idle 			THEN state.workState.idle := TRUE; visu.sCurrentState := 'Idle'; 					ELSE state.workState.idle := FALSE; 		END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Suspended 		THEN state.workState.suspended := TRUE; visu.sCurrentState := 'Suspended'; 			ELSE state.workState.suspended := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Execute 		THEN state.workState.execute := TRUE; visu.sCurrentState := 'Execute'; 				ELSE state.workState.execute := FALSE; 		END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Stopping 		THEN state.workState.stopping := TRUE; visu.sCurrentState := 'Stopping'; 			ELSE state.workState.stopping := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Aborting 		THEN state.workState.aborting := TRUE; visu.sCurrentState := 'Aborting'; 			ELSE state.workState.aborting := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Aborted 		THEN state.workState.aborted := TRUE; visu.sCurrentState := 'Aborted'; 				ELSE state.workState.aborted := FALSE; 		END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Holding 		THEN state.workState.holding := TRUE; visu.sCurrentState := 'Holding'; 				ELSE state.workState.holding := FALSE; 		END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Held 			THEN state.workState.held := TRUE; visu.sCurrentState := 'Held'; 					ELSE state.workState.held := FALSE; 		END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.UnHolding 		THEN state.workState.unHolding := TRUE; visu.sCurrentState := 'UnHolding'; 			ELSE state.workState.unHolding := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Suspending 		THEN state.workState.suspending := TRUE; visu.sCurrentState := 'Suspending'; 		ELSE state.workState.suspending := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.UnSuspending 	THEN state.workState.unSuspending := TRUE; visu.sCurrentState := 'UnSuspending'; 	ELSE state.workState.unSuspending := FALSE; END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Resetting 		THEN state.workState.resetting := TRUE; visu.sCurrentState := 'Resetting'; 			ELSE state.workState.resetting := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Completing 		THEN state.workState.completing := TRUE; visu.sCurrentState := 'Completing'; 		ELSE state.workState.completing := FALSE; 	END_IF
IF packMLStatus.StateCurrent = PackML.ET_States.Complete 		THEN state.workState.complete := TRUE; visu.sCurrentState := 'Complete'; 			ELSE state.workState.complete := FALSE; 	END_IF

// state for unitouch	
visu.wUnitouchModeState		:= UnitouchModeState(mode := state.workMode.nMode, state := state.workState.nState);

// alarms
// -1 because one alarm describe in the history machine mode change
state.alarm.numberOfActiveAlarms := diNumberOfActiveAlarms - 1;

// times
state.workTime.auto 		:= TranslateModeStateTime(PackML.ET_Modes.Producing);
state.workTime.maintenance 	:= TranslateModeStateTime(PackML.ET_Modes.Maintenance);
state.workTime.manual 		:= TranslateModeStateTime(PackML.ET_Modes.Manual);

// calculate production statistics according to acquired data
CalcStatistics();
