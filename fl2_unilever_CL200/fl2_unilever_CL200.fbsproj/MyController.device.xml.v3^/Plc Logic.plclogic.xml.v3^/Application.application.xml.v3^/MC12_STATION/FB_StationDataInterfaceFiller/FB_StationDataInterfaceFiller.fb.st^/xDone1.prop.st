__METADATA__
{
  "v3Meta": {
    "objectGuid": "cd5ebb1f-99bd-41fb-938d-252b19859ae8",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "e8d9b464-3afe-40ca-8706-55f83f75cefa",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "318fa49f-da76-4038-9c84-23a657a12e58",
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
PROPERTY xDone1 : bool
__SETTERDECLARATION__

VAR
END_VAR
__SETTERIMPLEMENTATION__
stationDataInterface.StationOut.Done[1]:=xDone1;
__GETTERDECLARATION__
VAR
END_VAR
__GETTERIMPLEMENTATION__
xDone1:=stationDataInterface.StationOut.Done[1];
