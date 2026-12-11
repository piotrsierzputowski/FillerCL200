__METADATA__
{
  "v3Meta": {
    "objectGuid": "5a0963cd-a9f3-45f9-bb97-3c37d47c5689",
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
IF (Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
	xMCReset:= TRUE;	
END_IF

xStart					:= FALSE;
xStop					:= FALSE;
xContinue				:= FALSE;
clrError ();
clrDone ();
state.done				:= FALSE;
state.running			:= FALSE;

