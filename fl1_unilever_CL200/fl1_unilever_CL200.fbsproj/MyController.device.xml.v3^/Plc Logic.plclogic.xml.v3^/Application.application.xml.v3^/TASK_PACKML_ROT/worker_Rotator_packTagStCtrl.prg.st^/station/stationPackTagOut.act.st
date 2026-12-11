__METADATA__
{
  "v3Meta": {
    "objectGuid": "cd3708f1-7e0a-4d09-a63d-91b02b60c9c8",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
ETH_FL1RotToPackML_Ack.resetDone := packTag.stations[STATION_ROTATOR].sts.done.reset;
ETH_FL1RotToPackML_Ack.startDone := packTag.stations[STATION_ROTATOR].sts.done.start;
ETH_FL1RotToPackML_Ack.stopDone := packTag.stations[STATION_ROTATOR].sts.done.stop;
ETH_FL1RotToPackML_Ack.abortDone := packTag.stations[STATION_ROTATOR].sts.done.abort;

ETH_FL1RotToPackML_Ack.resetError := packTag.stations[STATION_ROTATOR].sts.error.reset;
ETH_FL1RotToPackML_Ack.startError := packTag.stations[STATION_ROTATOR].sts.error.start;
ETH_FL1RotToPackML_Ack.stopError := packTag.stations[STATION_ROTATOR].sts.error.stop;
ETH_FL1RotToPackML_Ack.abortError := packTag.stations[STATION_ROTATOR].sts.error.abort;

ETH_FL1RotToPackML_State.workState := packtag.stations[STATION_ROTATOR].sts.packMLState := rotatorMachine.rotator_packML_u2.state.workState;
ETH_FL1RotToPackML_State.workMode := packtag.stations[STATION_ROTATOR].sts.packMLMode := rotatorMachine.rotator_packML_u2.state.workMode;
