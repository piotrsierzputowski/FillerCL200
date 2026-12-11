__METADATA__
{
  "v3Meta": {
    "objectGuid": "fd11c3c5-92a5-4b97-906a-98c008fb8e1e",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "7534be98-c7f9-420e-87e7-1011361f9d3a",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "dc08d6cb-3bad-4095-8070-641edf25439d",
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
PROPERTY xSafeToMoveCarriers : bool
__SETTERDECLARATION__
VAR
END_VAR
__SETTERIMPLEMENTATION__
stationDataInterface.StationOut.xSafeToMoveCarriers:=xSafeToMoveCarriers;
__GETTERDECLARATION__
VAR
END_VAR
__GETTERIMPLEMENTATION__
xSafeToMoveCarriers:=stationDataInterface.StationOut.xSafeToMoveCarriers;
