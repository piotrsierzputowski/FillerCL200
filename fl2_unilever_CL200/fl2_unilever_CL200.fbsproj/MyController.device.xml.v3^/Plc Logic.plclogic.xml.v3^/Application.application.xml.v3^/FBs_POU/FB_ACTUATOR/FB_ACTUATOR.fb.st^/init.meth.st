__METADATA__
{
  "v3Meta": {
    "objectGuid": "459dd4fe-ec85-483c-a02b-f5f400c602e4",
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
METHOD init
VAR_INPUT
END_VAR
__IMPLEMENTATION__
IF param.initActive THEN
	state.out:= TRUE;
	xCheckingIn:= FALSE;
	xCheckingOUT:= TRUE;	
ELSE
	state.out:= FALSE;
	xCheckingOut:= FALSE;
	xCheckingIn:= TRUE;	
END_IF
state.inErr:= FALSE;
state.outErr:= FALSE;
xActive:= FALSE;
TON_In(IN:= FALSE, PT:= , Q=> , ET=> );
TON_Out(IN:= FALSE, PT:= , Q=> , ET=> );
