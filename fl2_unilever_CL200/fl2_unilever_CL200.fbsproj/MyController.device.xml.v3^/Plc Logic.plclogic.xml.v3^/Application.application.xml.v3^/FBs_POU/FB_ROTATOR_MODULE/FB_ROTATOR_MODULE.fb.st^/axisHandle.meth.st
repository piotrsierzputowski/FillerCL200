__METADATA__
{
  "v3Meta": {
    "objectGuid": "430e30b1-28de-4ecc-835b-224736b47caa",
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
METHOD axisHandle : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
xSuccessAxisAccess	:= __QUERYINTERFACE(ifAxisDevice, ifAxisAccess);// access the Axis structure within the DeviceAccess interface ifAxis
IF xSuccessAxisAccess THEN
	Axis			:= ifAxisAccess.Axis;
END_IF

(* ###################################################################################################################### *)
