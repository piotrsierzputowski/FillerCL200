__METADATA__
{
  "v3Meta": {
    "objectGuid": "a7fa85fb-ac73-4369-bd8b-c208bff71fac",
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
METHOD PRIVATE Init
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(***************************************************************************************************************************)
(*																														   *)
(*												Producing Mode															   *)
(*																														   *)
(***************************************************************************************************************************)
(*Existing States*)
PackML.FC_InitStateModelExistingStates(
						i_xModeExistent	:= TRUE,
						i_xStopping		:= TRUE,
						i_xStopped		:= TRUE,
						i_xResetting	:= TRUE,
						i_xIdle			:= TRUE,
						i_xStarting		:= TRUE,
						i_xExecute		:= TRUE,
						i_xHolding		:= TRUE,
						i_xHeld			:= TRUE,
						i_xUnHolding	:= TRUE,
						i_xSuspending	:= TRUE,
						i_xSuspended	:= TRUE,
						i_xUnsuspending	:= TRUE,
						i_xCompleting	:= TRUE,
						i_xComplete		:= TRUE,
						i_xAborting		:= TRUE,
						i_xAborted		:= TRUE,
						i_xClearing		:= TRUE,
						iq_stStateModel	:= astMode[ET_UnitModes.Production]);

(*Change States*)
PackML.FC_InitStateModelChangeStates(
						i_xStopping 	:= FALSE,
						i_xStopped 		:= TRUE,
						i_xResetting 	:= FALSE,
						i_xIdle 		:= FALSE,
						i_xStarting 	:= FALSE,
						i_xExecute 		:= FALSE,
						i_xHolding 		:= FALSE,
						i_xHeld 		:= FALSE,
						i_xUnHolding 	:= FALSE,
						i_xSuspending 	:= FALSE,
						i_xSuspended 	:= FALSE,
						i_xUnsuspending := FALSE,
						i_xCompleting 	:= FALSE,
						i_xComplete 	:= FALSE,
						i_xAborting 	:= FALSE,
						i_xAborted 		:= TRUE,
						i_xClearing 	:= FALSE,
						iq_stStateModel := astMode[ET_UnitModes.Production]);


(***************************************************************************************************************************)
(*																														   *)
(*												Maintenance Mode														   *)
(*																														   *)
(***************************************************************************************************************************)
(*Existing States*)
PackML.FC_InitStateModelExistingStates(
						i_xModeExistent	:= TRUE,
						i_xStopping		:= TRUE,
						i_xStopped		:= TRUE,
						i_xResetting	:= TRUE,
						i_xIdle			:= TRUE,
						i_xStarting		:= TRUE,
						i_xExecute		:= TRUE,
						i_xHolding		:= TRUE,
						i_xHeld			:= TRUE,
						i_xUnHolding	:= TRUE,
						i_xSuspending	:= FALSE,
						i_xSuspended	:= FALSE,
						i_xUnsuspending	:= FALSE,
						i_xCompleting	:= FALSE,
						i_xComplete		:= FALSE,
						i_xAborting		:= TRUE,
						i_xAborted		:= TRUE,
						i_xClearing		:= TRUE,
						iq_stStateModel	:= astMode[ET_UnitModes.Maintenance]);

(*Change States*)
PackML.FC_InitStateModelChangeStates(	
						i_xStopping 	:= FALSE,
						i_xStopped 		:= TRUE,
						i_xResetting 	:= FALSE,
						i_xIdle 		:= FALSE,
						i_xStarting 	:= FALSE,
						i_xExecute 		:= FALSE,
						i_xHolding 		:= FALSE,
						i_xHeld 		:= FALSE,
						i_xUnHolding 	:= FALSE,
						i_xSuspending 	:= FALSE,
						i_xSuspended 	:= FALSE,
						i_xUnsuspending := FALSE,
						i_xCompleting 	:= FALSE,
						i_xComplete 	:= FALSE,
						i_xAborting 	:= FALSE,
						i_xAborted 		:= TRUE,
						i_xClearing 	:= FALSE,
						iq_stStateModel := astMode[ET_UnitModes.Maintenance]);

(***************************************************************************************************************************)
(*																														   *)
(*												Manual Mode																*)
(*																														   *)
(***************************************************************************************************************************)
(*Existing States*)
PackML.FC_InitStateModelExistingStates(
						i_xModeExistent	:= TRUE,
						i_xStopping		:= TRUE,
						i_xStopped		:= TRUE,
						i_xResetting	:= TRUE,
						i_xIdle			:= TRUE,
						i_xStarting		:= TRUE,
						i_xExecute		:= TRUE,
						i_xHolding		:= FALSE,
						i_xHeld			:= FALSE,
						i_xUnHolding	:= FALSE,
						i_xSuspending	:= FALSE,
						i_xSuspended	:= FALSE,
						i_xUnsuspending	:= FALSE,
						i_xCompleting	:= FALSE,
						i_xComplete		:= FALSE,
						i_xAborting		:= TRUE,
						i_xAborted		:= TRUE,
						i_xClearing		:= TRUE,
						iq_stStateModel	:= astMode[ET_UnitModes.Manual]);

(*Change States*)
PackML.FC_InitStateModelChangeStates(	
						i_xStopping 	:= FALSE,
						i_xStopped 		:= TRUE,
						i_xResetting 	:= FALSE,
						i_xIdle 		:= FALSE,
						i_xStarting 	:= FALSE,
						i_xExecute 		:= FALSE,
						i_xHolding 		:= FALSE,
						i_xHeld 		:= FALSE,
						i_xUnHolding 	:= FALSE,
						i_xSuspending 	:= FALSE,
						i_xSuspended 	:= FALSE,
						i_xUnsuspending := FALSE,
						i_xCompleting 	:= FALSE,
						i_xComplete 	:= FALSE,
						i_xAborting 	:= FALSE,
						i_xAborted 		:= TRUE,
						i_xClearing 	:= FALSE,
						iq_stStateModel := astMode[ET_UnitModes.Manual]);
						
			
(***************************************************************************************************************************)
(*																														   *)
(*												Changeover Mode																*)
(*																														   *)
(***************************************************************************************************************************)
(*Existing States*)
PackML.FC_InitStateModelExistingStates(
						i_xModeExistent	:= TRUE,
						i_xStopping		:= TRUE,
						i_xStopped		:= TRUE,
						i_xResetting	:= TRUE,
						i_xIdle			:= TRUE,
						i_xStarting		:= TRUE,
						i_xExecute		:= TRUE,
						i_xHolding		:= FALSE,
						i_xHeld			:= FALSE,
						i_xUnHolding	:= FALSE,
						i_xSuspending	:= FALSE,
						i_xSuspended	:= FALSE,
						i_xUnsuspending	:= FALSE,
						i_xCompleting	:= FALSE,
						i_xComplete		:= FALSE,
						i_xAborting		:= TRUE,
						i_xAborted		:= TRUE,
						i_xClearing		:= TRUE,
						iq_stStateModel	:= astMode[ET_UnitModes.Changeover]);

(*Change States*)
PackML.FC_InitStateModelChangeStates(	
						i_xStopping 	:= FALSE,
						i_xStopped 		:= TRUE,
						i_xResetting 	:= FALSE,
						i_xIdle 		:= FALSE,
						i_xStarting 	:= FALSE,
						i_xExecute 		:= FALSE,
						i_xHolding 		:= FALSE,
						i_xHeld 		:= FALSE,
						i_xUnHolding 	:= FALSE,
						i_xSuspending 	:= FALSE,
						i_xSuspended 	:= FALSE,
						i_xUnsuspending := FALSE,
						i_xCompleting 	:= FALSE,
						i_xComplete 	:= FALSE,
						i_xAborting 	:= FALSE,
						i_xAborted 		:= TRUE,
						i_xClearing 	:= FALSE,
						iq_stStateModel := astMode[ET_UnitModes.Changeover]);
						
(***************************************************************************************************************************)
(*																														   *)
(*												Cleaning Mode																*)
(*																														   *)
(***************************************************************************************************************************)
(*Existing States*)
PackML.FC_InitStateModelExistingStates(
						i_xModeExistent	:= TRUE,
						i_xStopping		:= TRUE,
						i_xStopped		:= TRUE,
						i_xResetting	:= TRUE,
						i_xIdle			:= TRUE,
						i_xStarting		:= TRUE,
						i_xExecute		:= TRUE,
						i_xHolding		:= FALSE,
						i_xHeld			:= FALSE,
						i_xUnHolding	:= FALSE,
						i_xSuspending	:= FALSE,
						i_xSuspended	:= FALSE,
						i_xUnsuspending	:= FALSE,
						i_xCompleting	:= FALSE,
						i_xComplete		:= FALSE,
						i_xAborting		:= TRUE,
						i_xAborted		:= TRUE,
						i_xClearing		:= TRUE,
						iq_stStateModel	:= astMode[ET_UnitModes.Cleaning]);

(*Change States*)
PackML.FC_InitStateModelChangeStates(	
						i_xStopping 	:= FALSE,
						i_xStopped 		:= TRUE,
						i_xResetting 	:= FALSE,
						i_xIdle 		:= FALSE,
						i_xStarting 	:= FALSE,
						i_xExecute 		:= FALSE,
						i_xHolding 		:= FALSE,
						i_xHeld 		:= FALSE,
						i_xUnHolding 	:= FALSE,
						i_xSuspending 	:= FALSE,
						i_xSuspended 	:= FALSE,
						i_xUnsuspending := FALSE,
						i_xCompleting 	:= FALSE,
						i_xComplete 	:= FALSE,
						i_xAborting 	:= FALSE,
						i_xAborted 		:= TRUE,
						i_xClearing 	:= FALSE,
						iq_stStateModel := astMode[ET_UnitModes.Cleaning]);
			
		
(***************************************************************************************************************************)
(*																														   *)
(*												Venting Mode																*)
(*																														   *)
(***************************************************************************************************************************)
(*Existing States*)
PackML.FC_InitStateModelExistingStates(
						i_xModeExistent	:= TRUE,
						i_xStopping		:= TRUE,
						i_xStopped		:= TRUE,
						i_xResetting	:= TRUE,
						i_xIdle			:= TRUE,
						i_xStarting		:= TRUE,
						i_xExecute		:= TRUE,
						i_xHolding		:= FALSE,
						i_xHeld			:= FALSE,
						i_xUnHolding	:= FALSE,
						i_xSuspending	:= FALSE,
						i_xSuspended	:= FALSE,
						i_xUnsuspending	:= FALSE,
						i_xCompleting	:= FALSE,
						i_xComplete		:= FALSE,
						i_xAborting		:= TRUE,
						i_xAborted		:= TRUE,
						i_xClearing		:= TRUE,
						iq_stStateModel	:= astMode[ET_UnitModes.Venting]);

(*Change States*)
PackML.FC_InitStateModelChangeStates(	
						i_xStopping 	:= FALSE,
						i_xStopped 		:= TRUE,
						i_xResetting 	:= FALSE,
						i_xIdle 		:= FALSE,
						i_xStarting 	:= FALSE,
						i_xExecute 		:= FALSE,
						i_xHolding 		:= FALSE,
						i_xHeld 		:= FALSE,
						i_xUnHolding 	:= FALSE,
						i_xSuspending 	:= FALSE,
						i_xSuspended 	:= FALSE,
						i_xUnsuspending := FALSE,
						i_xCompleting 	:= FALSE,
						i_xComplete 	:= FALSE,
						i_xAborting 	:= FALSE,
						i_xAborted 		:= TRUE,
						i_xClearing 	:= FALSE,
						iq_stStateModel := astMode[ET_UnitModes.Venting]);

(***************************************************************************************************************************)
(*																														   *)
(*												Emptying Mode																*)
(*																														   *)
(***************************************************************************************************************************)
(*Existing States*)
PackML.FC_InitStateModelExistingStates(
						i_xModeExistent	:= TRUE,
						i_xStopping		:= TRUE,
						i_xStopped		:= TRUE,
						i_xResetting	:= TRUE,
						i_xIdle			:= TRUE,
						i_xStarting		:= TRUE,
						i_xExecute		:= TRUE,
						i_xHolding		:= FALSE,
						i_xHeld			:= FALSE,
						i_xUnHolding	:= FALSE,
						i_xSuspending	:= FALSE,
						i_xSuspended	:= FALSE,
						i_xUnsuspending	:= FALSE,
						i_xCompleting	:= FALSE,
						i_xComplete		:= FALSE,
						i_xAborting		:= TRUE,
						i_xAborted		:= TRUE,
						i_xClearing		:= TRUE,
						iq_stStateModel	:= astMode[ET_UnitModes.Emptying]);

(*Change States*)
PackML.FC_InitStateModelChangeStates(	
						i_xStopping 	:= FALSE,
						i_xStopped 		:= TRUE,
						i_xResetting 	:= FALSE,
						i_xIdle 		:= FALSE,
						i_xStarting 	:= FALSE,
						i_xExecute 		:= FALSE,
						i_xHolding 		:= FALSE,
						i_xHeld 		:= FALSE,
						i_xUnHolding 	:= FALSE,
						i_xSuspending 	:= FALSE,
						i_xSuspended 	:= FALSE,
						i_xUnsuspending := FALSE,
						i_xCompleting 	:= FALSE,
						i_xComplete 	:= FALSE,
						i_xAborting 	:= FALSE,
						i_xAborted 		:= TRUE,
						i_xClearing 	:= FALSE,
						iq_stStateModel := astMode[ET_UnitModes.Emptying]);
				
//=================================================================================					
(* Error of FBs *)
stAlarmDataManagement.diID 		:= 9000;
stAlarmDataManagement.diValue   := etResultDataManagement;
stAlarmDataManagement.sMessage  := sResultTextDataManagement;

stAlarmModeManager.diID			:= 9000;
stAlarmModeManager.diValue		:= etResult;
stAlarmModeManager.sMessage		:= sResultText;

//=================================================================================	
(* machine mode changed *)
stAlarm1.diID		:= 9001;
stAlarm1.diValue	:= 0;
stAlarm1.sMessage	:= 'Producing Mode Selected';

stAlarm2.diID		:= 9002;
stAlarm2.diValue   	:= 0;
stAlarm2.sMessage   := 'Maintenance Mode Selected';

stAlarm3.diID		:= 9003;
stAlarm3.diValue   	:= 0;
stAlarm3.sMessage   := 'Manual Mode Selected';

stAlarm4.diID		:= 9004;
stAlarm4.diValue   	:= 0;
stAlarm4.sMessage   := 'Changeover Mode Selected';

stAlarm5.diID		:= 9005;
stAlarm5.diValue   	:= 0;
stAlarm5.sMessage   := 'Cleaning Mode Selected';

stAlarm6.diID		:= 9006;
stAlarm6.diValue   	:= 0;
stAlarm6.sMessage   := 'Venting Mode Selected';

//=================================================================================
(* machine setpoints *) 
