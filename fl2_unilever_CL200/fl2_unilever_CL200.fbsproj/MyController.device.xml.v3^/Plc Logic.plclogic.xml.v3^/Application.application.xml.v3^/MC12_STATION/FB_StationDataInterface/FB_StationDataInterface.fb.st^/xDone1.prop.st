__METADATA__
{
  "v3Meta": {
    "objectGuid": "0c87ac39-c3e5-441e-bdaf-ec6e5b9e3033",
    "objectTypeGuid": "5a3b8626-d3e9-4f37-98b5-66420063d91e",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94"
    ],
    "properties": {},
    "subObjects": {
      "set": {
        "objectGuid": "aeacd8cc-203c-4092-82e1-410a296428e1",
        "objectTypeGuid": "792f2eb6-721e-4e64-ba20-bc98351056db",
        "embeddedObjectTypeGuids": [
          "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
          "3b83b776-fb25-43b8-99f2-3c507c9143fc"
        ],
        "properties": {},
        "subObjects": {}
      },
      "get": {
        "objectGuid": "91bf2f0e-68f6-40f2-aad6-8fbcd613a297",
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
