__METADATA__
{
  "v3Meta": {
    "objectGuid": "6f795257-007b-4755-9ba8-0730c9de3e05",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
;

machine.io.in.NozzlePresent:= GVL_E3D.xIn_NozzlePresent;

machine.io.in.PressureMeasureBuffertank		:= GVL_E3D.iIn_PressureMeasureBuffertank;
machine.io.in.VolumeMeasureBuffertank			:= GVL_E3D.iIn_VolumeMeasureBuffertank;


GVL_E3D.iOut_PressureMeasureBuffertank:= machine.io.out.PressureMeasureBuffertank;
