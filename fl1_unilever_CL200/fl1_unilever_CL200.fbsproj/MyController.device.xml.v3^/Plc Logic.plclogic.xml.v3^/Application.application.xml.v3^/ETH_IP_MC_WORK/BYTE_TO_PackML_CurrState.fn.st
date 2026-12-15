__METADATA__
{
  "v3Meta": {
    "objectGuid": "5fe79f14-38a2-4829-8104-fd8cc865ef64",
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
FUNCTION BYTE_TO_PackML_CurrState : PackML_CurrState_Type
(*
	Purpose     : Converts a PackML state number received as a byte into a PackML current-state structure with state flags.
	Called from : work_ethIP_mc_in
	Returns     : PackML_CurrState_Type
	Inputs      : bState
*)
VAR_INPUT
	bState				: BYTE;
END_VAR
VAR
	packMLState			: PackML_CurrState_Type;
END_VAR
__IMPLEMENTATION__
packMLState.aborted			:= FALSE;
packMLState.aborting		:= FALSE;
packMLState.clearing		:= FALSE;
packMLState.complete		:= FALSE;
packMLState.completing		:= FALSE;
packMLState.execute			:= FALSE;
packMLState.held			:= FALSE;
packMLState.holding			:= FALSE;
packMLState.idle			:= FALSE;
packMLState.resetting		:= FALSE;
packMLState.starting		:= FALSE;
packMLState.stopped			:= FALSE;
packMLState.stopping		:= FALSE;
packMLState.suspended		:= FALSE;
packMLState.suspending		:= FALSE;
packMLState.undefined		:= FALSE;
packMLState.unholding		:= FALSE;
packMLState.unsuspending	:= FALSE;

IF (bState = 0) THEN
	packMLState.nState:= packml.ET_States.Undefined; 
	packMLState.undefined:= TRUE; 
ELSIF (bState = 1) THEN
	packMLState.nState:= packml.ET_States.Clearing;
	packMLState.clearing:= TRUE;	
ELSIF (bState = 2) THEN
	packMLState.nState:= packml.ET_States.Stopped;	
	packMLState.stopped:= TRUE;
ELSIF (bState = 3) THEN
	packMLState.nState:= packml.ET_States.Starting;	
	packMLState.starting:= TRUE;
ELSIF (bState = 4) THEN
	packMLState.nState:= packml.ET_States.Idle;
	packMLState.idle:= TRUE;	
ELSIF (bState = 5) THEN
	packMLState.nState:= packml.ET_States.Suspended;	
	packMLState.suspended:= TRUE;
ELSIF (bState = 6) THEN
	packMLState.nState:= packml.ET_States.Execute;	
	packMLState.execute:= TRUE;
ELSIF (bState = 7) THEN
	packMLState.nState:= packml.ET_States.Stopping;	
	packMLState.stopping:= TRUE;
ELSIF (bState = 8) THEN
	packMLState.nState:= packml.ET_States.Aborting;
	packMLState.aborting:= TRUE;	
ELSIF (bState = 9) THEN
	packMLState.nState:= packml.ET_States.Aborted;	
	packMLState.aborted:= TRUE;
ELSIF (bState = 10) THEN
	packMLState.nState:= packml.ET_States.Holding;
	packMLState.holding:= TRUE;	
ELSIF (bState = 11) THEN
	packMLState.nState:= packml.ET_States.Held;	
	packMLState.held:= TRUE;
ELSIF (bState = 12) THEN
	packMLState.nState:= packml.ET_States.UnHolding;	
	packMLState.unholding:= TRUE;
ELSIF (bState = 13) THEN
	packMLState.nState:= packml.ET_States.Suspending;	
	packMLState.suspending:= TRUE;
ELSIF (bState = 14) THEN
	packMLState.nState:= packml.ET_States.UnSuspending;
	packMLState.unsuspending:= TRUE;	
ELSIF (bState = 15) THEN
	packMLState.nState:= packml.ET_States.Resetting;	
	packMLState.resetting:= TRUE;
ELSIF (bState = 16) THEN
	packMLState.nState:= packml.ET_States.Completing;
	packMLState.completing:= TRUE;	
ELSIF (bState = 17) THEN
	packMLState.nState:= packml.ET_States.Complete;
	packMLState.complete:= TRUE;	
ELSE
	packMLState.nState:= packml.ET_States.Undefined;	
	packMLState.undefined:= TRUE;
END_IF

BYTE_TO_PackML_CurrState:= packMLState;
