__METADATA__
{
  "v3Meta": {
    "objectGuid": "8f4ed763-598f-428c-bb77-660e99ef90ef",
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
FUNCTION StopReasonIDCalc : DINT
VAR_INPUT
	err0	: WORD;
	err1	: WORD;
	err2	: WORD;
	err3	: WORD;
	err4	: WORD;
	err5	: WORD;
	err6	: WORD;
	err7	: WORD;
	err8	: WORD;
	err9	: WORD;	
END_VAR
VAR
END_VAR
__IMPLEMENTATION__

StopReasonIDCalc:= err0 + err1 + err2 + err3 + err4 + err5 + err6 + err7 + err8 + err9;
