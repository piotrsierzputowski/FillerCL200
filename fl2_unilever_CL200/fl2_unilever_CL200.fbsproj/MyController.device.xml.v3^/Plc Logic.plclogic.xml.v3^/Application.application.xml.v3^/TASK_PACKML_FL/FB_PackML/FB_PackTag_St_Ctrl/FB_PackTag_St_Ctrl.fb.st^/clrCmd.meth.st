__METADATA__
{
  "v3Meta": {
    "objectGuid": "55cb23e3-0077-4bf8-9aa8-72420126962b",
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
METHOD clrCmd : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
packtag.cmd.reset := FALSE;
packtag.cmd.start := FALSE;
packtag.cmd.stop := FALSE;
packtag.cmd.abort := FALSE;
packtag.cmd.finishProd := FALSE;
