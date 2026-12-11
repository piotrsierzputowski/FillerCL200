__METADATA__
{
  "v3Meta": {
    "objectGuid": "a58b1bed-7b50-4d66-a00e-b9c538fb30e6",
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
PSE_Adj_CentrL.drive.clr_Error();
PSE_Adj_CentrR.drive.clr_Error();
state.errCentrL:= FALSE;
state.errCentrR:= FALSE;
state.errDiff:= FALSE;
