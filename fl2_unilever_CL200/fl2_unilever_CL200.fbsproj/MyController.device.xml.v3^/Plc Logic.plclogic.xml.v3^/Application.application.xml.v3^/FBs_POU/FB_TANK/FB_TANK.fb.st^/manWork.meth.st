__METADATA__
{
  "v3Meta": {
    "objectGuid": "ab249c58-c23c-41bc-91e9-13c5a51c8584",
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
METHOD manWork
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
IF xTankRunPause AND xTankStartMan AND (NOT state.xUpLevel) THEN
	xOutPump:= TRUE;
	xTankStartMan:= FALSE;
END_IF
	
IF xTankRunPause AND (state.xUpLevel OR state.xOvrLevel) THEN
	xOutPump:= FALSE;
	xTankRunPause:= FALSE;
END_IF


(* ################################################################################################################################ *)
