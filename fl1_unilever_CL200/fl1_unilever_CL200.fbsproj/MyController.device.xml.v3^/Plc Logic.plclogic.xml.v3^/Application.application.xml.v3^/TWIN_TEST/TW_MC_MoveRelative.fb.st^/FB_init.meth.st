__METADATA__
{
  "v3Meta": {
    "objectGuid": "9a927e2a-cbf6-41cc-a555-5666a951cc7c",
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
METHOD FB_init : BOOL
VAR_INPUT
	bInitRetains	: BOOL;
	bInCopyCode		: BOOL;
END_VAR
__IMPLEMENTATION__
// production defaults of the inputs = defaults of the PLCopen block (an input not given in a call keeps them)
Distance:= fb.Distance;
Velocity:= fb.Velocity;
Acceleration:= fb.Acceleration;
Deceleration:= fb.Deceleration;
Jerk:= fb.Jerk;
BufferMode:= fb.BufferMode;
