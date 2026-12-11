__METADATA__
{
  "v3Meta": {
    "objectGuid": "d86d10d3-0f06-4ec9-b9ec-9d2682144816",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
packTag.stations[STATION_ROTATOR].cmd.reset := ETH_PackMLToFl1_RotCmd.resetCmd;
packTag.stations[STATION_ROTATOR].cmd.start := ETH_PackMLToFl1_RotCmd.startCmd;
packTag.stations[STATION_ROTATOR].cmd.stop := ETH_PackMLToFl1_RotCmd.stopCmd;
packTag.stations[STATION_ROTATOR].cmd.abort := ETH_PackMLToFl1_RotCmd.abortCmd;
