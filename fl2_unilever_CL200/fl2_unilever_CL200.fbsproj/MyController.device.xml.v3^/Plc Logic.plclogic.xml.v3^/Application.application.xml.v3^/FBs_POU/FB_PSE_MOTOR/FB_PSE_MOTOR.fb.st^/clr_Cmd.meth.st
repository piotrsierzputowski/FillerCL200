__METADATA__
{
  "v3Meta": {
    "objectGuid": "21dc5bb5-429e-466f-8171-4915adcace3f",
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
METHOD clr_Cmd
VAR_INPUT
END_VAR
__IMPLEMENTATION__
cmd.Home 			:= FALSE;
cmd.ServiceHome 	:= FALSE;
//cmd.Stop	 		:= FALSE;
cmd.MoveAbsolute 	:= FALSE;
cmd.JogPositive 	:= FALSE;
cmd.JogNegative 	:= FALSE;
cmd.AckError 		:= FALSE;
cmd.SetDirection 	:= FALSE;
cmd.SetStopReaction := FALSE;
cmd.SaveParam		:= FALSE;

