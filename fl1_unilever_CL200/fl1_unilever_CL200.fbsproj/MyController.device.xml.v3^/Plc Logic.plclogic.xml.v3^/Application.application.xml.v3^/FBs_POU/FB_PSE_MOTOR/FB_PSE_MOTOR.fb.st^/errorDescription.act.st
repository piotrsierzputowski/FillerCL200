__METADATA__
{
  "v3Meta": {
    "objectGuid": "c99c6a64-b8b2-4a65-a51c-a798d102c400",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
sAuxString := Concat('A;',INT_TO_STRING(i_iDynamicTextNumber));
sAuxString := Concat(sAuxString,';');
sAuxString := Concat(sAuxString,i_sDriveName);
sAuxString := Concat(sAuxString, ' - ');

IF state.errorType.DragError THEN
	sAuxString := Concat(sAuxString, 'Drag error - the difference between actual target position and actual position exceeds the max value');
END_IF

IF state.errorType.TemperatureExceeded THEN
	sAuxString := Concat(sAuxString, 'Temperature exceeded - internal device temperature device exceeds the limit value');
END_IF

IF state.errorType.GeneralError THEN
	sAuxString := Concat(sAuxString, 'General error - internal problem is detected when calculating a position ');
END_IF

IF state.errorType.PositioningError THEN
	sAuxString := Concat(sAuxString, 'Positioning error - positioning run or a manual run is aborted because the device is overloaded');
END_IF

IF state.errorType.ManualDisplacement THEN
	sAuxString := Concat(sAuxString, 'Manual displacement - drive is turned externally by more than the limit value');
END_IF

IF state.errorType.IncorrectTargetValue THEN
	sAuxString := Concat(sAuxString, 'Incorrect target value - target value lies outside of the limit switches');
END_IF

IF state.powerMissing THEN
	sAuxString := Concat(sAuxString, 'Power missing - power to the motor is less than the Umot limit or above 30V');
END_IF

IF state.errorType.HomeFailed THEN
	sAuxString := Concat(sAuxString, 'Homing failed');
END_IF

IF state.errorType.InvalidRatio THEN
	sAuxString := Concat(sAuxString, 'Invalid ratio');
END_IF

state.q_sErrorString := Concat(sAuxString,' ;');
