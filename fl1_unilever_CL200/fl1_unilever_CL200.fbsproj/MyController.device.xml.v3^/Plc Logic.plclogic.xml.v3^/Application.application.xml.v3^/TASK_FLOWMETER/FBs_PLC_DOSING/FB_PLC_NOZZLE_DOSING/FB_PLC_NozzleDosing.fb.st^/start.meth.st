__METADATA__
{
  "v3Meta": {
    "objectGuid": "75025884-8b37-436d-a018-670e905438f8",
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
METHOD start
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.flowWC			:= FALSE;
state.flowLatchWC		:= FALSE;
state.done				:= FALSE;
state.doneCycle			:= FALSE;
state.inCycle			:= FALSE;
state.runing			:= FALSE;
state.dosing			:= FALSE;
state.valveClosed		:= FALSE;
state.doneNotOk			:= FALSE;	// FIL-52
xStopDosing				:= FALSE;
state.cntReset			:= FALSE;
xShowAwgFlow			:= FALSE;
xStartDosing			:= TRUE;




