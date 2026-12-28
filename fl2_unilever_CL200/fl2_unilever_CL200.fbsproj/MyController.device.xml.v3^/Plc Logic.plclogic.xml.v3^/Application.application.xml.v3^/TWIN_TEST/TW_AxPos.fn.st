__METADATA__
{
  "v3Meta": {
    "objectGuid": "946676b4-7430-43e0-8602-50ff227c3369",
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
// Digital twin: Axis.lrPosition, or the position of the axis model while twin_xSimAxes = TRUE
FUNCTION TW_AxPos : LREAL
VAR_INPUT
	Axis	: DAL.MOIN.IF_Axis;
END_VAR
VAR
	i		: INT;
END_VAR
__IMPLEMENTATION__
i:= TW_AxIdx(Axis);
IF i > 0 THEN
	TW_AxPos:= twin_aAx[i].lrPos;
ELSE
	TW_AxPos:= Axis.lrPosition;
END_IF
