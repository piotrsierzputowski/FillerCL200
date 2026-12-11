__METADATA__
{
  "v3Meta": {
    "objectGuid": "879ca211-21ee-42c2-9f8a-01edb8aa709b",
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
METHOD start
VAR_INPUT
END_VAR
__IMPLEMENTATION__
xStop:= FALSE;
xStart:= TRUE;

xCheckingIn:= FALSE;
xCheckingOUT:= TRUE;
//TON_In(IN:= FALSE, PT:= , Q=> , ET=> );
//TON_Out(IN:= FALSE, PT:= , Q=> , ET=> );
timCheckIn:= timeIn + timOff;
timCheckOut:= timeOut + timOn;

