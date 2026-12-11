__METADATA__
{
  "v3Meta": {
    "objectGuid": "bac15baf-df35-4ae6-b550-ef9a19249ea9",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "585aa61f-e847-4b0f-afb5-6588470faf9d",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "6533c762-7f89-4152-98b1-23c3bbcfc698",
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
