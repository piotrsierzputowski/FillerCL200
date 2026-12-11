__METADATA__
{
  "v3Meta": {
    "objectGuid": "dfbd20e8-0392-4ec3-b0c0-8ec7f4c1a501",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "get": {
        "objectGuid": "20bbc381-2b0b-411e-8fdc-ab7535454726",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "set": {
        "objectGuid": "04937253-f2ce-4f1a-8140-46ca0c494a8a",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      }
    }
  }
}
__DECLARATION__
PROPERTY xDone0 : bool
__GETTERDECLARATION__
VAR
END_VAR
__GETTERIMPLEMENTATION__
xDone0:=stationDataInterface.StationOut.Done[0];
__SETTERDECLARATION__

VAR
END_VAR
__SETTERIMPLEMENTATION__
stationDataInterface.StationOut.Done[0]:=xDone0;
