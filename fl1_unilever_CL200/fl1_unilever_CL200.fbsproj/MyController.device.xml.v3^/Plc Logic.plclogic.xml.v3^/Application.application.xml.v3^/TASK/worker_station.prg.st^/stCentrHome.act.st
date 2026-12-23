__METADATA__
{
  "v3Meta": {
    "objectGuid": "eb6a17ed-d426-454e-a9dd-ed9a6cc6e25b",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Centring PSE drives to home position: done (or within CENTR_HOME_DONE_TOL), error on drive error or alarm
xCentrHomeDone:= FALSE;
xCentrHomeError:= FALSE;

IF (NOT machine.pseCentrFiller.state.runing) AND (NOT machine.pseCentrFiller.state.done) THEN
	machine.pseCentrFiller.drive.moveHomePosition();
END_IF

IF machine.pseCentrFiller.state.done THEN
	xCentrHomeDone:= TRUE;
ELSIF ABS (machine.pseCentrFiller.state.actualPos_mm - machine.pseCentrFiller.param.homePos) < CENTR_HOME_DONE_TOL THEN
	xCentrHomeDone:= TRUE;
ELSIF machine.pseCentrFiller.state.err THEN
	machine.pseCentrFiller.drive.stopMove ();
	xMBErr_PozCentr:= TRUE;
	xCentrHomeError:= TRUE;
ELSIF machine.state.globalAlarm THEN
	machine.pseCentrFiller.drive.stopMove ();
	xCentrHomeError:= TRUE;
END_IF
