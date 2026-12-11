__METADATA__
{
  "v3Meta": {
    "objectGuid": "adbd4c7c-3711-42fe-9b26-719b4a4bfe5e",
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
METHOD clrError
VAR_INPUT
END_VAR
__IMPLEMENTATION__
PSE_Adj_CentrL.drive.clr_Error ();
PSE_Adj_CentrM.drive.clr_Error ();
PSE_Adj_CentrR.drive.clr_Error ();
state.errStartCentrL:= FALSE;
state.errStartCentrM:= FALSE;
state.errStartCentrR:= FALSE;
state.errDiff:= FALSE;
state.errPowerMissing:= FALSE;

