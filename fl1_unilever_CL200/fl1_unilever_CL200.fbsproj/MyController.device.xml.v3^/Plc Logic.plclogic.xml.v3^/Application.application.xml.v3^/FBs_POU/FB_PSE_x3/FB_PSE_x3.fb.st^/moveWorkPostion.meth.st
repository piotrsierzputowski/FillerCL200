__METADATA__
{
  "v3Meta": {
    "objectGuid": "718c0b99-dbe0-4996-a012-1f1e60b37743",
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
METHOD moveWorkPostion : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done:= FALSE;
//clrError ();
//xIntJog_Cw:= FALSE;
//xIntJog_Cww:= FALSE;
//iCntMoveJog:= 0;
xStartMoveHome			:= FALSE;
xStartMoveChangeOver	:= FALSE;
xStartMoveTarget		:= TRUE;
