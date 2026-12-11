__METADATA__
{
  "v3Meta": {
    "objectGuid": "c5b7df0f-8a30-4e3f-9501-3c7f8011a5fd",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "f7617470-51cf-41e7-92fd-7acb428e0f5a",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "b43c1105-6832-48d7-b27a-95e80cb40e98",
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
