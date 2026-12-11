__METADATA__
{
  "v3Meta": {
    "objectGuid": "7bbe65d6-e06b-4c95-b708-da5588175b6f",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "3b53f24c-9b97-4254-9d61-d2cb943d9b9a",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "0e30b700-952d-4983-8119-6976128b6997",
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
