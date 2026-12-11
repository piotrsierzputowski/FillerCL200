__METADATA__
{
  "v3Meta": {
    "objectGuid": "0f822dfa-10dd-4dc9-ac8d-727057f3520c",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
stationStatusClear := FALSE;
FOR i:=0 TO NBR_STATIONS_1 DO
	IF (NOT packtag.stations[i].sts.done.reset AND NOT packtag.stations[i].sts.error.reset) AND
		(NOT packtag.stations[i].sts.done.start AND NOT packtag.stations[i].sts.error.start) AND
		(NOT packtag.stations[i].sts.done.stop AND NOT packtag.stations[i].sts.error.stop) AND
		(NOT packtag.stations[i].sts.done.abort AND NOT packtag.stations[i].sts.error.abort) AND
		(NOT packtag.stations[i].sts.done.finishProd AND NOT packtag.stations[i].sts.error.finishProd)
	THEN
		stationStatusClear := TRUE;
	END_IF
END_FOR
