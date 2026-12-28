__METADATA__
{
  "v3Meta": {
    "objectGuid": "719ab3b3-ad30-4778-ac5f-9dc4c207720c",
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
METHOD Define_Unit_Modes : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################### *)
// Define Unit Mode Production
IF NOT xUnitModeProdDefined THEN
	fbUnitModeManager.DefineUnitModeWithHandler(i_sName := TO_STRING(ET_UnitModes.Production),
												i_diValue   := ET_UnitModes.Production,// ET_UnitModes.Production,
												i_diStatesDisabled := PackML.ET_StateModelDefinition.NoStateDisabled,
												i_diStatesModeChangeAllowed := PackML.ET_StateModelDefinition.AbortedAndStopped,
												i_etInitialState := PackML.ET_States.Stopped,
												i_ifStateModelHandler := fbStateModelUnitMode1,
												q_etResult => etResultModeManager,
												q_sResultMsg => sResultMsgModeManager);			

	IF etResultModeManager <> PackML.ET_Result.Ok THEN
		RETURN;
	ELSE
		xUnitModeProdDefined := TRUE;
	END_IF
END_IF							
			
(* ################################################################################################################################### *)

// Define Unit Mode Maintenance
IF NOT xUnitModeMaintenanceDefined THEN
	fbUnitModeManager.DefineUnitModeWithHandler(i_sName := TO_STRING(ET_UnitModes.Maintenance),
												i_diValue   := ET_UnitModes.Maintenance,
												i_diStatesDisabled := PackML.ET_StateModelDefinition.SuspendDisabled OR PackML.ET_StateModelDefinition.CompleteDisabled,
												i_diStatesModeChangeAllowed := PackML.ET_StateModelDefinition.AbortedAndStopped,
												i_etInitialState := PackML.ET_States.Stopped,
												i_ifStateModelHandler := fbStateModelUnitMode2,
												q_etResult => etResultModeManager,
												q_sResultMsg => sResultMsgModeManager);	
										
	IF etResultModeManager <> PackML.ET_Result.Ok THEN
		RETURN;
	ELSE
		xUnitModeMaintenanceDefined := TRUE;
	END_IF
END_IF


		
(* ################################################################################################################################### *)
// Define Unit Mode Manual
IF NOT xUnitModeManualDefined THEN								
	fbUnitModeManager.DefineUnitModeWithHandler(i_sName := TO_STRING(ET_UnitModes.Manual),
												i_diValue   := ET_UnitModes.Manual,// ET_UnitModes.Manual,
												i_diStatesDisabled := PackML.ET_StateModelDefinition.SuspendDisabled OR PackML.ET_StateModelDefinition.HoldDisabled OR PackML.ET_StateModelDefinition.CompleteDisabled,
												i_diStatesModeChangeAllowed := PackML.ET_StateModelDefinition.AbortedAndStopped,
												i_etInitialState := PackML.ET_States.Stopped,
												i_ifStateModelHandler := fbStateModelUnitMode3,
												q_etResult => etResultModeManager,
												q_sResultMsg => sResultMsgModeManager);	
										
	IF etResultModeManager <> PackML.ET_Result.Ok THEN
		RETURN;
	ELSE
		xUnitModeManualDefined := TRUE;
	END_IF
END_IF		


(* ################################################################################################################################### *)
(* Define additional modes*)
(* ################################################################################################################################### *)
// Define Unit Mode Changeover
IF NOT xUnitModeChangeoverDefined THEN								
	fbUnitModeManager.DefineUnitModeWithHandler(i_sName :=  TO_STRING(ET_UnitModes.changeover),//     TO_STRING(ET_UnitModes.Changeover ),
												i_diValue   := ET_UnitModes.changeover, //ET_UnitModes.Changeover,
												i_diStatesDisabled := PackML.ET_StateModelDefinition.SuspendDisabled OR PackML.ET_StateModelDefinition.HoldDisabled OR PackML.ET_StateModelDefinition.CompleteDisabled,
												i_diStatesModeChangeAllowed := PackML.ET_StateModelDefinition.AbortedAndStopped,
												i_etInitialState := PackML.ET_States.Stopped,
												i_ifStateModelHandler := fbStateModelUnitModeChg,
												q_etResult => etResultModeManager,
												q_sResultMsg => sResultMsgModeManager);	
										
	IF etResultModeManager <> PackML.ET_Result.Ok THEN
		RETURN;
	ELSE
		xUnitModeChangeoverDefined := TRUE;
	END_IF
END_IF		

(* ################################################################################################################################### *)
// Define Unit Mode Cleaning
IF NOT xUnitModeCleaningDefined THEN								
	fbUnitModeManager.DefineUnitModeWithHandler(i_sName := TO_STRING(ET_UnitModes.cleaning),//TO_STRING(ET_UnitModes ),
												i_diValue   := ET_UnitModes.cleaning,// ET_UnitModes.Changeover,
												i_diStatesDisabled := PackML.ET_StateModelDefinition.SuspendDisabled OR PackML.ET_StateModelDefinition.HoldDisabled OR PackML.ET_StateModelDefinition.CompleteDisabled,
												i_diStatesModeChangeAllowed := PackML.ET_StateModelDefinition.AbortedAndStopped,
												i_etInitialState := PackML.ET_States.Stopped,
												i_ifStateModelHandler := fbStateModelUnitModeCleaning,
												q_etResult => etResultModeManager,
												q_sResultMsg => sResultMsgModeManager);	
										
	IF etResultModeManager <> PackML.ET_Result.Ok THEN
		RETURN;
	ELSE
		xUnitModeCleaningDefined := TRUE;
	END_IF
END_IF		


(* ################################################################################################################################### *)
// Define Unit Mode Venting
IF NOT xUnitModeVentingDefined THEN								
	fbUnitModeManager.DefineUnitModeWithHandler(i_sName := TO_STRING(ET_UnitModes.venting),//TO_STRING(ET_UnitModes ),
												i_diValue   := ET_UnitModes.venting,// ET_UnitModes.Changeover,
												i_diStatesDisabled := PackML.ET_StateModelDefinition.SuspendDisabled OR PackML.ET_StateModelDefinition.HoldDisabled OR PackML.ET_StateModelDefinition.CompleteDisabled,
												i_diStatesModeChangeAllowed := PackML.ET_StateModelDefinition.AbortedAndStopped,
												i_etInitialState := PackML.ET_States.Stopped,
												i_ifStateModelHandler := fbStateModelUnitModeVenting,
												q_etResult => etResultModeManager,
												q_sResultMsg => sResultMsgModeManager);	
										
	IF etResultModeManager <> PackML.ET_Result.Ok THEN
		RETURN;
	ELSE
		xUnitModeVentingDefined := TRUE;
	END_IF
END_IF

// Define Unit Mode Emptying
IF NOT xUnitModeEmptyingDefined THEN								
	fbUnitModeManager.DefineUnitModeWithHandler(i_sName := TO_STRING(ET_UnitModes.Emptying),
												i_diValue   := ET_UnitModes.Emptying,
												i_diStatesDisabled := PackML.ET_StateModelDefinition.SuspendDisabled OR PackML.ET_StateModelDefinition.HoldDisabled OR PackML.ET_StateModelDefinition.CompleteDisabled,
												i_diStatesModeChangeAllowed := PackML.ET_StateModelDefinition.AbortedAndStopped,
												i_etInitialState := PackML.ET_States.Stopped,
												i_ifStateModelHandler := fbStateModelUnitModeEmptying,
												q_etResult => etResultModeManager,
												q_sResultMsg => sResultMsgModeManager);	
										
	IF etResultModeManager <> PackML.ET_Result.Ok THEN
		RETURN;
	ELSE
		xUnitModeEmptyingDefined := TRUE;
	END_IF
END_IF		

