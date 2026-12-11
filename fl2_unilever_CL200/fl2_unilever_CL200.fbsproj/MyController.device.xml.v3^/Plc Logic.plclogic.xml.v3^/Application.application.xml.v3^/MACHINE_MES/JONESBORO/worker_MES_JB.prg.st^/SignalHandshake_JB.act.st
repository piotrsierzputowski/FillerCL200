__METADATA__
{
  "v3Meta": {
    "objectGuid": "b1152600-e9e6-4c25-89cf-58cd615567e8",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(*Run permissive receive - only in outfeed*)
IF MachineMES.Command.RunPermissive THEN
	MachineMES.Status.RunPermissiveReceived := TRUE;
ELSE
	MachineMES.Status.RunPermissiveReceived := FALSE;
END_IF

(*Remote line control enable*)
IF (MachineMES.Command.EnableLineControl AND NOT MachineMES.Command.DisableLineControl) THEN
	MachineMES.Status.EnableLineControlReceived := TRUE;
	MachineMES.Status.RemoteLineControlEnabled := TRUE;
ELSE	
	MachineMES.Status.EnableLineControlReceived := FALSE;
END_IF
IF MachineMES.Command.DisableLineControl THEN
	MachineMES.Status.RemoteLineControlEnabled := FALSE;
END_IF

(*Remote reset counters*)
IF MachineMES.Command.ResetDataCounters THEN
	MachineMES.Status.ResetDataCountersReceived := TRUE;
	userCounter := 0;
	userBadCounter := 0;
ELSE
	MachineMES.Status.ResetDataCountersReceived := FALSE;
END_IF

IF (MachineMES.Command.ResetDataCounters AND userCounter=0 AND userBadCounter=0) THEN
	MachineMES.Status.ResetDataCountersDone := TRUE;
ELSE
	MachineMES.Status.ResetDataCountersDone := FALSE;
END_IF

