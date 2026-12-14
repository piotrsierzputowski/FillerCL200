__METADATA__
{
  "v3Meta": {
    "objectGuid": "192b55a7-6294-4553-8da8-af10316502ed",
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
METHOD SetCurrentStateFullPackML
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* If no state is requested, set requested state to current state *)
IF packMLStatus.StateRequested = PackML.ET_States.Undefined THEN
	packMLStatus.StateRequested	:= packMLStatus.StateCurrent;
END_IF

(* Verify if a new state is requested *)
packMLStatus.StateChangeInProgress	:= packMLStatus.StateRequested <> packMLStatus.StateCurrent;

iCheckStateFullPackML:= iCheckStateFullPackML + 1;
(* Reset auxiliary flags *)
xLeaveStateAborted := xLeaveStateStopped := xLeaveStateHeld := xLeaveStateSuspended := FALSE;

(*** State machine unit mode "xyz" ***)
(* In this example only one state machine is implemented*)
CASE packMLStatus.StateCurrent OF
	PackML.ET_States.Stopped:
		(***** Stopped *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
			xLeaveStateStopped			:= TRUE;
		END_IF
		
	PackML.ET_States.Resetting:
		(***** Resetting *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xResettingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetResettingDone();
			packMLStatus.StateRequested 			:= PackML.ET_States.Idle;	// after Resetting, IDLE is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Idle:
		(***** Idle *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Starting:
		(***** Starting *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xStartingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetStartingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Execute;	// after Starting, Execute is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Execute:
		(***** Executing *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		(* simulate the completion of the state Execute via HMI command *)
		IF xEndProduction AND NOT packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateRequested			:= PackML.ET_States.Completing;	// after Holding, Held is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
		
	PackML.ET_States.Holding:
		(***** Holding *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xHoldingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetHoldingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Held;	// after Holding, Held is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Held:
		(***** Held *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
			xLeaveStateHeld				:= TRUE;
		END_IF
	
	PackML.ET_States.UnHolding:
		(***** Unholding *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xUnholdingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetUnholdingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Execute;	// after Unholding, Execute is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Suspending:
		(***** Suspending *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		
		IF state.xSuspendingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetSuspendingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Suspended;	// after Suspending, Suspended is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Suspended:
		(***** Suspending *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
			xLeaveStateSuspended			:= TRUE;
		END_IF
	
	PackML.ET_States.UnSuspending:
		(***** Unsuspending *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xUnsuspendingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetUnsuspendingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Execute;	// after Unsuspending, Execute is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Completing:
		(***** Completing *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		
		IF state.xCompletingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetCompletingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Complete;	// after Completing, Complete is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Complete:
		(***** Complete *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Stopping:
		(***** Stopping *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xStoppingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetStoppingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Stopped;	// after Stopping, Stopped is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Aborting:
		(***** Aborting *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xAbortingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetAbortingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Aborted;	// after Aborting, Aborted is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
	
	PackML.ET_States.Aborted:
		(***** Aborted *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
			xLeaveStateAborted			:= TRUE;
		END_IF
	
	PackML.ET_States.Clearing:
		(***** Clearing *****)
		CASE packMLStatus.UnitModeCurrent OF
			PackML.ET_Modes.Producing:
				// your code to be executing comes here
			PackML.ET_Modes.Maintenance:
				// your code to be executing comes here
			PackML.ET_Modes.Manual:
				// your code to be executing comes here
		END_CASE
		
		IF state.xClearingDone AND NOT packMLStatus.StateChangeInProgress THEN
			resetClearingDone();
			packMLStatus.StateRequested			:= PackML.ET_States.Stopped;	// after Clearing, Stopped is expected
			packMLStatus.StateChangeInProgress	:= TRUE;
		END_IF
		
		IF packMLStatus.StateChangeInProgress THEN
			packMLStatus.StateCurrent	:= packMLStatus.StateRequested;
		END_IF
ELSE
	packMLStatus.StateCurrent	:= PackML.ET_States.Stopped;
END_CASE

xEndProduction := FALSE;	// reset the HMI command
