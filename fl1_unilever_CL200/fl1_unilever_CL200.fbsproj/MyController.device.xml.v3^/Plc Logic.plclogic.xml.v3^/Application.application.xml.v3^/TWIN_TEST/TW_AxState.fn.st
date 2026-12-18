__METADATA__
{
  "v3Meta": {
    "objectGuid": "28533a21-f829-4d59-a423-2fc03ab6e422",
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
// Digital twin: Axis.etAxisState, or the state of the axis model while twin_xSimAxes = TRUE
FUNCTION TW_AxState : DAL.MOIN.ET_AxisState
VAR_INPUT
	Axis	: DAL.MOIN.IF_Axis;
END_VAR
VAR
	i		: INT;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i > 0 THEN
	TW_AxState:= twin_aAx[i].etState;
ELSE
	TW_AxState:= Axis.etAxisState;
END_IF
