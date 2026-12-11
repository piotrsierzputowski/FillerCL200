__METADATA__
{
  "v3Meta": {
    "objectGuid": "62af5444-85b5-49f4-b5cd-96843770ec4e",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
packTag.stations[STATION_FILLER].cmd.reset := ETH_PackMLToFl_Cmd.resetCmd;
packTag.stations[STATION_FILLER].cmd.start := ETH_PackMLToFl_Cmd.startCmd;
packTag.stations[STATION_FILLER].cmd.stop := ETH_PackMLToFl_Cmd.stopCmd;
packTag.stations[STATION_FILLER].cmd.abort := ETH_PackMLToFl_Cmd.abortCmd;
