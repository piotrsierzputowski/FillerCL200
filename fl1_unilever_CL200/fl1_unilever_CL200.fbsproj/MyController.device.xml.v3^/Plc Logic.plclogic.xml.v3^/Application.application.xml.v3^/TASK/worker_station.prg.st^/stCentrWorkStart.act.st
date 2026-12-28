__METADATA__
{
  "v3Meta": {
    "objectGuid": "f3696563-63c4-46ce-afb5-1557c9870c95",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Centring PSE drives to work position
xMBErr_pseFillerCentr_MissingPwr:= FALSE;
machine.pseCentrFiller.drive.init ();
machine.pseCentrFiller.drive.moveWorkPostion();
xCentrWorkStarted:= TRUE;
xCentrWorkError:= FALSE;
