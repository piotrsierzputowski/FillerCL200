__METADATA__
{
  "v3Meta": {
    "objectGuid": "deaffcf3-4db8-4844-9de6-4b107aa45a50",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Centring PSE drives moving to work position: done, error on drive error, stop from HMI or alarm
xCentrWorkDone:= FALSE;
xCentrWorkError:= FALSE;

IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
	xMBErr_pseFillerCentr_MissingPwr:= FALSE;
	machine.pseCentrFiller.drive.moveWorkPostion();
END_IF

IF machine.pseCentrFiller.state.done OR (ABS (machine.pseCentrFiller.state.actualPos_mm - machine.pseCentrFiller.param.targetPos) <= CENTR_POS_TOL) THEN
	xCentrWorkDone:= TRUE;
ELSIF machine.pseCentrFiller.state.err THEN
	machine.pseCentrFiller.drive.stopMove ();
	xMBErr_PozCentr:= TRUE;
	xCentrWorkError:= TRUE;
ELSIF xMBStop_INIT OR machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	xCentrWorkError:= TRUE;
END_IF
