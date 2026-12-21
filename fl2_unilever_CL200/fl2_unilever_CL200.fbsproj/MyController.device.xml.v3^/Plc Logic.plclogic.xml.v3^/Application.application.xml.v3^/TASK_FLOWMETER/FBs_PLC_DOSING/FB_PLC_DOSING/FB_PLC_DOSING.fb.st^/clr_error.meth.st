__METADATA__
{
  "v3Meta": {
    "objectGuid": "ec47e145-adf4-4f82-afcc-3ac7f0187be4",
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
METHOD clr_error
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.err_DosingModule		:= FALSE;
state.err_DosingCycle		:= FALSE;
state.err_DryState			:= FALSE;
state.err_Tray				:= FALSE;
state.warn_DosingCycle		:= FALSE;	// FIL-52
