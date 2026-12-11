__METADATA__
{
  "v3Meta": {
    "objectGuid": "b8cb0a2c-3f00-439b-b573-576a78f04390",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "3572d905-4c01-423f-aca3-1f6c153bccb9",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "91982623-eb6d-4a92-8fb1-8f860740c792",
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
PROPERTY xDone2 : bool
__SETTERDECLARATION__

VAR
END_VAR
__SETTERIMPLEMENTATION__
stationDataInterface.StationOut.Done[2]:=xDone2;
__GETTERDECLARATION__
VAR
END_VAR
__GETTERIMPLEMENTATION__
xDone2:=stationDataInterface.StationOut.Done[2];
