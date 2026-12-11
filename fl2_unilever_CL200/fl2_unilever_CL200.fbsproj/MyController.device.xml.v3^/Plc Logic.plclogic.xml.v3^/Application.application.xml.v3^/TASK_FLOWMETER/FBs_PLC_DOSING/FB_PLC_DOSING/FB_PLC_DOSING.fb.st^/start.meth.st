__METADATA__
{
  "v3Meta": {
    "objectGuid": "a35c35d6-0256-41c4-a4f4-fa36935e7d0b",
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
state.flowLatchWC		:= FALSE;
state.done				:= FALSE;
state.doneCycle			:= FALSE;
state.inCycle			:= FALSE;
state.runing			:= FALSE;
xStopDosing				:= FALSE;
xStartDosing			:= TRUE;




