__METADATA__
{
  "v3Meta": {
    "objectGuid": "81d4786c-0fdd-43cd-b42b-5394c26d0554",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "1feda1fd-188d-4a48-bc3d-736d2ffa62df",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "5c3aba69-8a03-4163-96ae-f0a24645be9d",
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
PROPERTY xStart1 : bool
__SETTERDECLARATION__
VAR
END_VAR
__SETTERIMPLEMENTATION__
stationDataInterface.StationIn.Start[1]:=xStart1;

__GETTERDECLARATION__
VAR
END_VAR
__GETTERIMPLEMENTATION__
xStart1:=stationDataInterface.StationIn.Start[1];
