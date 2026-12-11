__METADATA__
{
  "v3Meta": {
    "objectGuid": "2e7c5948-e2bf-4c6a-ba86-c911118bd4fa",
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
METHOD init
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done				:= FALSE;
state.doneCycle			:= FALSE;
state.doneBack			:= FALSE;
state.runing			:= FALSE;
state.inCycle			:= FALSE;
state.noDosing			:= FALSE;
state.noBottle			:= FALSE;
state.dosingRun			:= FALSE;
state.nozzleOnDownPos	:= FALSE;
iCountCycleNoBottle		:= 0;
xStartFiller			:= FALSE;
xStopFiller				:= FALSE;

IF param.pumpStartStop THEN
	dosingModule.drive.stopModule ();
	dosingModule.drive.init ();
END_IF
clr_error ();
