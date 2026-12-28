__METADATA__
{
  "v3Meta": {
    "objectGuid": "8aceafe7-e5ca-4492-a79b-7853d9e337b0",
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
// Digital twin: position in the period of a modulo axis (linear axis: unchanged)
FUNCTION TW_AxWrap : LREAL
VAR_INPUT
	i		: INT;
	lrRaw	: LREAL;
END_VAR
VAR
	lrM		: LREAL;
	lrP		: LREAL;
END_VAR
__IMPLEMENTATION__
lrM:= twin_aAx[i].lrModulo;
IF lrM <= 0 THEN
	TW_AxWrap:= lrRaw;
	RETURN;
END_IF
lrP:= lrRaw - lrM * DINT_TO_LREAL(LREAL_TO_DINT(lrRaw / lrM));
IF lrP < 0 THEN
	lrP:= lrP + lrM;
END_IF
IF lrP >= lrM THEN
	lrP:= lrP - lrM;
END_IF
TW_AxWrap:= lrP;
