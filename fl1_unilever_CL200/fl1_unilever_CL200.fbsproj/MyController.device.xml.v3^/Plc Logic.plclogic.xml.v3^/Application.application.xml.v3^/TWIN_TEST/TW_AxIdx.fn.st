__METADATA__
{
  "v3Meta": {
    "objectGuid": "d0f3d57c-b667-4d02-abf9-382af34b8a25",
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
// Digital twin: index of the axis model in twin_aAx for a DAL axis; 0 = no model (twin off): use the real axis.
FUNCTION TW_AxIdx : INT
VAR_INPUT
	Axis	: DAL.MOIN.IF_Axis;
END_VAR
VAR
	i		: INT;
END_VAR
__IMPLEMENTATION__
TW_AxIdx:= 0;
IF twin_xSimAxes AND (Axis <> 0) THEN
	FOR i:= 1 TO TW_NAX DO
		IF twin_aAx[i].itf = Axis THEN
			TW_AxIdx:= i;
			RETURN;
		END_IF
	END_FOR
END_IF
