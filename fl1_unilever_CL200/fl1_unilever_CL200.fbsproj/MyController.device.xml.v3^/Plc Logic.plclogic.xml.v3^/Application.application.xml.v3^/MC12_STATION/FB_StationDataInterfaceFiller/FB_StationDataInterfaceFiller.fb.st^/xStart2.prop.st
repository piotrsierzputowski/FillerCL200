__METADATA__
{
  "v3Meta": {
    "objectGuid": "013b27ee-bfff-4bf6-85e0-dc978461d285",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "eeebdbc5-337b-4b80-9e42-749b3473bbc4",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "a855a0fd-ec9f-405b-a88c-52c96280ecdb",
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
PROPERTY xStart2 : bool
__SETTERDECLARATION__
VAR
END_VAR
__SETTERIMPLEMENTATION__
stationDataInterface.StationIn.Start[2]:=xStart2;

__GETTERDECLARATION__
VAR
END_VAR
__GETTERIMPLEMENTATION__
xStart2:=stationDataInterface.StationIn.Start[2];
