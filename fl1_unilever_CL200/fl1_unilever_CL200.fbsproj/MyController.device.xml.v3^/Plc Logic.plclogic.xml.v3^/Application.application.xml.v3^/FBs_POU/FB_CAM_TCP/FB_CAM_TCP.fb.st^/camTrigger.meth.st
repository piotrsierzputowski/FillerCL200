__METADATA__
{
  "v3Meta": {
    "objectGuid": "90031459-6cb3-4332-a958-db77c0b0f0b8",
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
METHOD camTrigger
VAR_INPUT
	val 	: BOOL := FALSE;
END_VAR
__IMPLEMENTATION__
IF xCameraTriggerActive THEN
	state.outTrigger:= val;
	cameraCNT := cameraCNT + 1;
END_IF
