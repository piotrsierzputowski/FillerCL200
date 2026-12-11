__METADATA__
{
  "v3Meta": {
    "objectGuid": "9fffede3-5ffa-460c-9e9a-951f9a5f46e8",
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
flowWork				:= FALSE;
flowDosing				:= FALSE;

FOR idxNozzle:= 1 TO param.numberOfNozzles DO
	plcNozzleDosing[idxNozzle].drive.init();
END_FOR

xStartDosing			:= FALSE;
xStopDosing				:= FALSE;
IF param.pumpStartStop AND param.dosingON THEN
	xRunModule				:= FALSE;
END_IF
clr_error ();

xInternalFlowWC			:= FALSE;
xInternalFlowNC			:= FALSE;

state.done				:= FALSE;
state.doneCycle			:= FALSE;
state.inCycle			:= FALSE;
state.runing			:= FALSE;

state.done				:= FALSE;
state.doneCycle			:= FALSE;
state.runing			:= FALSE;

state.flowNC			:= FALSE;
state.flowWC			:= FALSE;
