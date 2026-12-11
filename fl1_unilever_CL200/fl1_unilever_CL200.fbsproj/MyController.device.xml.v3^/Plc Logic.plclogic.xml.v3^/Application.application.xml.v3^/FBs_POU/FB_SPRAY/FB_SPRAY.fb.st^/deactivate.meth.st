__METADATA__
{
  "v3Meta": {
    "objectGuid": "cf54dd53-2a68-4a6c-b162-94af33542b3d",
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
METHOD deactivate
VAR_INPUT
END_VAR
__IMPLEMENTATION__
xActiveSpray:= FALSE;
fillerPlateSpray.fastStop ();
cageConveyorSpray.fastStop ();
fillerConveyorSpray.fastStop ();
capperConveyorSpray.fastStop ();
