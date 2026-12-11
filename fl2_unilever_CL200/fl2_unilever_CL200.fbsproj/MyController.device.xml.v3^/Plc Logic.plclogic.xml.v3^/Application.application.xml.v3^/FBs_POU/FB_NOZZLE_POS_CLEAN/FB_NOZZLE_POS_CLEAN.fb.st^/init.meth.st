__METADATA__
{
  "v3Meta": {
    "objectGuid": "2db32a10-3b22-4280-a297-86f36827f614",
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
state.doneBack			:= FALSE;
state.runing			:= FALSE;
xStartCleanPos			:= FALSE;
xStopCleanPos			:= FALSE;
xStartBack				:= FALSE;
clr_error ();
