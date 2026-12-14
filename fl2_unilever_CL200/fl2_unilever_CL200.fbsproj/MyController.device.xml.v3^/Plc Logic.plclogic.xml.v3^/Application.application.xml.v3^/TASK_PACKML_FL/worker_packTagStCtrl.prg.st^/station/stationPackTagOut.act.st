__METADATA__
{
  "v3Meta": {
    "objectGuid": "33f3d219-3138-4c1b-9ed4-405b7840fb76",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
ETH_FLToPackML_Ack.resetDone := packTag.stations[STATION_FILLER].sts.done.reset;
ETH_FLToPackML_Ack.startDone := packTag.stations[STATION_FILLER].sts.done.start;
ETH_FLToPackML_Ack.stopDone := packTag.stations[STATION_FILLER].sts.done.stop;
ETH_FLToPackML_Ack.abortDone := packTag.stations[STATION_FILLER].sts.done.abort;

ETH_FLToPackML_Ack.resetError := packTag.stations[STATION_FILLER].sts.error.reset;
ETH_FLToPackML_Ack.startError := packTag.stations[STATION_FILLER].sts.error.start;
ETH_FLToPackML_Ack.stopError := packTag.stations[STATION_FILLER].sts.error.stop;
ETH_FLToPackML_Ack.abortError := packTag.stations[STATION_FILLER].sts.error.abort;

ETH_FLToPackML_State.workState := packtag.stations[STATION_FILLER].sts.packMLState := machine.packML_u2.state.workState;
ETH_FLToPackML_State.workMode := packtag.stations[STATION_FILLER].sts.packMLMode := machine.packML_u2.state.workMode;
