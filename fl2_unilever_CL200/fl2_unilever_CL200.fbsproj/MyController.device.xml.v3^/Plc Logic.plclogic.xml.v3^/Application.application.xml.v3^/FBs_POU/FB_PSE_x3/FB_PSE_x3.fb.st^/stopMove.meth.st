__METADATA__
{
  "v3Meta": {
    "objectGuid": "c641bb25-87f8-4be2-8965-7041be57a9ff",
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
METHOD stopMove : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.runing:= FALSE;
state.done:= FALSE;
xStartMoveTarget		:= FALSE;
xStartMoveHome			:= FALSE;
xStartMoveChangeOver	:= FALSE;
xIntJog_Cw:= FALSE;
xIntJog_Cww:= FALSE;
PSE_Adj_CentrL.drive.stopMove ();
PSE_Adj_CentrM.drive.stopMove ();
PSE_Adj_CentrR.drive.stopMove ();

