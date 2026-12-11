__METADATA__
{
  "v3Meta": {
    "objectGuid": "b3e318d4-5384-487f-ad14-18f7fa29beef",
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
FUNCTION_BLOCK FB_ADJUST
VAR_INPUT
	enable			: BOOL;
	safety			: BOOL;
	upKey			: BOOL;
	downKey			: BOOL;
	maxUpSensor		: BOOL;
	maxDownSensor	: BOOL;
	clearSafety		: BOOL;
END_VAR
VAR_OUTPUT
	outEnable		: BOOL;
	outDir			: BOOL;
	outSafety		: BOOL;
END_VAR
VAR
	xMove			: BOOL;
	TON_Move		: TON;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################################## *)
IF upKey 	THEN	outDir:= TRUE;	END_IF
IF downKey 	THEN	outDir:= FALSE;	END_IF

(* ############################################################################################################################## *)
IF enable AND safety THEN
	outSafety:= FALSE;
	xMove:= (upKey AND (NOT maxUpSensor)) OR (downKey AND (NOT maxDownSensor));
	TON_Move (IN:= xMove , PT:= T#200MS , Q=> outEnable , ET=> );	
ELSIF enable AND (NOT safety) AND (upKey OR downKey) THEN
	outSafety:= TRUE;	
END_IF

IF (NOT upKey) AND (NOT downKey) THEN
	outEnable:= FALSE;	
END_IF

IF clearSafety THEN
	clearSafety:=FALSE;
	outSafety:= FALSE;
END_IF
(* ############################################################################################################################## *)
