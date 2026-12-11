__METADATA__
{
  "v3Meta": {
    "objectGuid": "dcefa748-b0ef-4e45-af92-04234b3efb66",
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
METHOD clearPMLStatus
VAR_INPUT
END_VAR
__IMPLEMENTATION__
stationPML.clearingDone:= FALSE;
stationPML.clearingError := FALSE;
stationPML.abortingError:= FALSE;
stationPML.abortingError := FALSE;
stationPML.resettingDone:= FALSE;
stationPML.resettingError := FALSE;
stationPML.startingDone:= FALSE;
stationPML.startingError := FALSE;
stationPML.stoppingDone:= FALSE;
stationPML.stoppingError := FALSE;
stationPML.completingDone:= FALSE;
stationPML.completingError:= FALSE;
