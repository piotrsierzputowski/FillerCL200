__METADATA__
{
  "v3Meta": {
    "objectGuid": "391dceb9-dec1-4f6c-b988-4281ca9b3bd6",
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
FUNCTION CheckTable : BOOL
(*
	Purpose     : Returns TRUE if any entry of the PackML material interlock table is FALSE.
	Called from : simModePackML, worker_PackOS
	Returns     : BOOL
	Inputs      : Table
*)
VAR_INPUT
	Table : ARRAY[0..MAX_INTERLOCK_NUM_1] OF BOOL;
END_VAR
VAR
	i : USINT;	
END_VAR
__IMPLEMENTATION__
CheckTable := FALSE;
FOR i:=0 TO MAX_INTERLOCK_NUM_1 DO
	IF NOT Table[i] THEN
		CheckTable := TRUE;
		RETURN;
	END_IF;
END_FOR;
