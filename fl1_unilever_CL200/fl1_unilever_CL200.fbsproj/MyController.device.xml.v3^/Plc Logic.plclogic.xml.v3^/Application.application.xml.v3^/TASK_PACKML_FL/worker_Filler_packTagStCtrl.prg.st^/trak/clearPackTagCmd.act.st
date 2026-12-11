__METADATA__
{
  "v3Meta": {
    "objectGuid": "bf9bf359-2253-450c-9a42-a49d90ebe832",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
FOR i:=0 TO NBR_STATIONS_1 DO
	machine.packTagStCtrl[i].drive.cmd.reset := FALSE;
	machine.packTagStCtrl[i].drive.cmd.start := FALSE;
	machine.packTagStCtrl[i].drive.cmd.stop := FALSE;
	machine.packTagStCtrl[i].drive.cmd.abort := FALSE;
	machine.packTagStCtrl[i].drive.cmd.finishProd := FALSE;
END_FOR
packtag.stationMaster.cmd.reset := FALSE;
packtag.stationMaster.cmd.start := FALSE;
packtag.stationMaster.cmd.stop := FALSE;
packtag.stationMaster.cmd.abort := FALSE;
packtag.stationMaster.cmd.finishProd := FALSE;
