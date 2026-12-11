__METADATA__
{
  "v3Meta": {
    "objectGuid": "1022cbe8-4b6a-4b06-9f76-972b5ef7a16a",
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
METHOD fastStop
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.out:= FALSE;

xCheckingOut:= FALSE;
xCheckingIn:= TRUE;
//TON_In(IN:= FALSE, PT:= , Q=> , ET=> );
//TON_Out(IN:= FALSE, PT:= , Q=> , ET=> );
timCheckIn:= timeIn;
timCheckOut:= timeOut;
