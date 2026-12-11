__METADATA__
{
  "v3Meta": {
    "objectGuid": "8ef7e8b6-4d8a-47e8-bacb-d655831c011c",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION_BLOCK FB_Axis_ErrorCode
VAR_INPUT
	wErrorCode			: WORD;
	motorName			: STRING(INT#255);
	dynamicTextNumber	: INT;
	wDriveStatus		: WORD;
	xAlarm				: BOOL;
END_VAR
VAR_OUTPUT
	errorString			: STRING(INT#255);
	error				: BOOL;
END_VAR
VAR
	lastErrorCode		: WORD;
	lastPowerStatus		: BOOL;
END_VAR
__IMPLEMENTATION__
errorString := 'A;';
errorString := concat(errorString,UDINT_TO_STRING(dynamicTextNumber));
errorString := concat(errorString,';');

errorString := concat(errorString, 'Lexium 32 S: ');
errorString := concat(errorString, motorName);


IF wErrorCode <> 0  THEN
	errorString:= concat(errorString,lexiumGetErrorCode(wExceptionCode:=wErrorCode));
END_IF

IF NOT (wDriveStatus.15) THEN
	errorString:= concat(errorString,' Drive disabled');
END_IF 

errorString := concat(errorString,' ');
errorString := concat(errorString,';');

IF xAlarm THEN
//IF (lastErrorCode <> wErrorCode AND wErrorCode <> 0) OR (lastPowerStatus <> wDriveStatus.15 AND NOT (wDriveStatus.15)) THEN
	error:=TRUE;
ELSE
	error:=FALSE;
END_IF

lastErrorCode := wErrorCode;
lastPowerStatus:=wDriveStatus.15;
