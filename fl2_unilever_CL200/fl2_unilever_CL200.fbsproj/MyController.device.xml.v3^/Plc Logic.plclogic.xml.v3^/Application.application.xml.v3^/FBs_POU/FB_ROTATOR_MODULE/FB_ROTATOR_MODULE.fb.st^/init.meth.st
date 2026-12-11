__METADATA__
{
  "v3Meta": {
    "objectGuid": "a0fd7b5e-0b62-43eb-8707-c22288bf351b",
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
clrError ();
state.done					:= FALSE;
xStartRotate				:= FALSE;
xStopRotate					:= FALSE;
xDirectionSwitch			:= FALSE;
xMoveHome					:= FALSE;
state.initDone				:= TRUE;
