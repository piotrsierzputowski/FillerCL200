__METADATA__
{
  "v3Meta": {
    "objectGuid": "7006cc92-4bb5-428c-9be3-0144e91d5bce",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD PUBLIC initAlarm
VAR_INPUT
	iD		: DINT;
	value	: DINT;
	msg		: STRING[80];
END_VAR
__IMPLEMENTATION__
stAlarmUser[iD].stAlarm.diID := iD;
stAlarmUser[iD].stAlarm.diValue := value;
stAlarmUser[iD].stAlarm.sMessage := msg;
