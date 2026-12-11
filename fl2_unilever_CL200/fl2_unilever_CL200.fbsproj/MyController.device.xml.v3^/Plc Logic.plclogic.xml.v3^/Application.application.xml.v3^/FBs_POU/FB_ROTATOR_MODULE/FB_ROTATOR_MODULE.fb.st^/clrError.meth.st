__METADATA__
{
  "v3Meta": {
    "objectGuid": "c0bf838f-8414-4ac6-8fe2-077595d8bb3d",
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
METHOD clrError
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.errAxis			:= FALSE;
state.errTimeOut		:= FALSE;
state.errMaxTorque		:= FALSE;
state.errVacumSensor	:= FALSE;
