__METADATA__
{
  "v3Meta": {
    "objectGuid": "d0511187-1a61-43b7-a529-22184d1ffa18",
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
FUNCTION FUN_POWER_OF_2 : WORD
VAR_INPUT
	diPower	:INT;
END_VAR
VAR
	i: INT;
	twoPowered	:INT;
END_VAR
__IMPLEMENTATION__
twoPowered:=1;

IF diPower > 0 THEN
	FOR i:=1 TO diPower DO
		twoPowered:=twoPowered*2;
	END_FOR
END_IF
FUN_POWER_OF_2:=INT_TO_WORD(twoPowered);
