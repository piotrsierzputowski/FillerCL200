__METADATA__
{
  "v3Meta": {
    "objectGuid": "f3701a6e-0eb2-40d4-8b8f-b378a1fbb8a8",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
FUNCTION_BLOCK FB_Cleaning_U2 EXTENDS PackML.FB_StateModelHandlerBase
VAR_INPUT
END_VAR
VAR_OUTPUT
END_VAR
VAR
	fbTimerActingStateAutoComplete : Standard.TON;
	xTimerDone : BOOL;
END_VAR
__IMPLEMENTATION__

