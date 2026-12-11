__METADATA__
{
  "v3Meta": {
    "objectGuid": "08931f6e-550a-4c10-8e59-81208e508368",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(*From Line Control*)
TON_Heartbeat(IN:=(NOT MachineMES.Command.HeartbeatCommunications ), PT:=T#5S);
IF TON_Heartbeat.Q THEN
	CommOK := FALSE;
ELSE
	CommOK := TRUE;
END_IF
TON_HeartbeatProcess(IN:=(NOT FillerProcessCom.Command.Heartbeat), PT:=T#5S);
IF TON_HeartbeatProcess.Q THEN
	CommProcessOk := FALSE;
ELSE
	CommProcessOk := TRUE;
END_IF

(*To Line Control*)
MachineMES.Status.HeartbeatCommunications := TRUE;
FillerProcessCom.Status.Heartbeat := TRUE;
