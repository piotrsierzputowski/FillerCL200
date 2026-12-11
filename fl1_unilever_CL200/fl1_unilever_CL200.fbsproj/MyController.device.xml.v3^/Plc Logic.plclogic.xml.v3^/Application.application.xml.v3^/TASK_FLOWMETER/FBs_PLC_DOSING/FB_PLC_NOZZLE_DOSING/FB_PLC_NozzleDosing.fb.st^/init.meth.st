__METADATA__
{
  "v3Meta": {
    "objectGuid": "d37d1ba3-10f7-4cdd-8d46-183809395e69",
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
nozzleValve				:= FALSE;

xStartDosing			:= FALSE;
xStopDosing				:= FALSE;

clr_error ();

state.done				:= FALSE;
state.doneCycle			:= FALSE;
state.inCycle			:= FALSE;
state.runing			:= FALSE;
state.dosing			:= FALSE;

state.flowNC			:= FALSE;
state.flowWC			:= FALSE;

state.inxStat:= 1;
FOR inx:= 1 TO 10 DO
	state.dosingStat[inx].rActDose:= 0;
	state.dosingStat[inx].rCalcDose:= 0;
	state.dosingStat[inx].rCycleTime:= 0;
	state.dosingStat[inx].rOverfill:= 0;
END_FOR

state.cntReset			:= TRUE;
