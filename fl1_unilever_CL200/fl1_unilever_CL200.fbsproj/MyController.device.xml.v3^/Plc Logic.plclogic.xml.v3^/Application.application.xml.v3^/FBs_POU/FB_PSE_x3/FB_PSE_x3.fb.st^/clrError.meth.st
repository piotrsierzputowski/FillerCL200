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
// clear errors only of drives that have one (clr_Error restarts the drive configuration)
IF PSE_Adj_CentrL.state.error THEN	PSE_Adj_CentrL.drive.clr_Error();	END_IF
IF PSE_Adj_CentrM.state.error THEN	PSE_Adj_CentrM.drive.clr_Error();	END_IF
IF PSE_Adj_CentrR.state.error THEN	PSE_Adj_CentrR.drive.clr_Error();	END_IF
state.errCentrL:= FALSE;
state.errCentrM:= FALSE;
state.errCentrR:= FALSE;
state.errDiff:= FALSE;
state.errPowerMissing:= FALSE;
