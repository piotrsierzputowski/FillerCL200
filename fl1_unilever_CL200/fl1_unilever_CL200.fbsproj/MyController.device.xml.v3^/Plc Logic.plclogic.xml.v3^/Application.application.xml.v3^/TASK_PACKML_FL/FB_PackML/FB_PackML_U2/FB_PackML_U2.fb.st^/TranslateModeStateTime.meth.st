__METADATA__
{
  "v3Meta": {
    "objectGuid": "716139f7-da93-416f-b516-153646265c37",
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
METHOD PRIVATE TranslateModeStateTime : PackML_ModeStatesTimes_Type
VAR_INPUT
	mode : DINT;
END_VAR
__IMPLEMENTATION__
TranslateModeStateTime.current.mode							:= packMLAdmin.ModeCurrentTime[mode];
TranslateModeStateTime.current.state.undefined				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Undefined];
TranslateModeStateTime.current.state.clearing				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Clearing];
TranslateModeStateTime.current.state.stopped				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Stopped];
TranslateModeStateTime.current.state.starting				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Starting];
TranslateModeStateTime.current.state.idle					:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Idle];
TranslateModeStateTime.current.state.suspended				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Suspended];
TranslateModeStateTime.current.state.execute				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Execute];
TranslateModeStateTime.current.state.stopping				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Stopping];
TranslateModeStateTime.current.state.aborting				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Aborting];
TranslateModeStateTime.current.state.aborted				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Aborted];
TranslateModeStateTime.current.state.holding				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Holding];
TranslateModeStateTime.current.state.held					:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Held];
TranslateModeStateTime.current.state.unHolding				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.UnHolding];
TranslateModeStateTime.current.state.suspending				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Suspending];
TranslateModeStateTime.current.state.unSuspending			:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.UnSuspending];
TranslateModeStateTime.current.state.resetting				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Resetting];
TranslateModeStateTime.current.state.completing				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Completing];
TranslateModeStateTime.current.state.complete				:= packMLAdmin.StateCurrentTime[mode,PackML.ET_States.Complete];

TranslateModeStateTime.total.mode							:= packMLAdmin.ModeCumulativeTime[mode];
TranslateModeStateTime.total.state.undefined				:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Undefined];
TranslateModeStateTime.total.state.clearing					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Clearing];
TranslateModeStateTime.total.state.stopped					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Stopped];
TranslateModeStateTime.total.state.starting					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Starting];
TranslateModeStateTime.total.state.idle						:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Idle];
TranslateModeStateTime.total.state.suspended				:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Suspended];
TranslateModeStateTime.total.state.execute					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Execute];
TranslateModeStateTime.total.state.stopping					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Stopping];
TranslateModeStateTime.total.state.aborting					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Aborting];
TranslateModeStateTime.total.state.aborted					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Aborted];
TranslateModeStateTime.total.state.holding					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Holding];
TranslateModeStateTime.total.state.held						:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Held];
TranslateModeStateTime.total.state.unHolding				:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.UnHolding];
TranslateModeStateTime.total.state.suspending				:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Suspending];
TranslateModeStateTime.total.state.unSuspending				:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.UnSuspending];
TranslateModeStateTime.total.state.resetting				:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Resetting];
TranslateModeStateTime.total.state.completing				:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Completing];
TranslateModeStateTime.total.state.complete					:= packMLAdmin.StateCumulativeTime[mode,PackML.ET_States.Complete];
RETURN ;
