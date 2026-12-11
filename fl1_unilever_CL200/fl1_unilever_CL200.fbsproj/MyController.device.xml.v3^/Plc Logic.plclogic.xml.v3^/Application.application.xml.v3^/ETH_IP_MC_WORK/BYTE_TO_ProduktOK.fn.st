__METADATA__
{
  "v3Meta": {
    "objectGuid": "a7fe403c-3a9e-4087-a428-ee4b848589a3",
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
FUNCTION BYTE_TO_ProduktOK : EN_ProductOk
VAR_INPUT
	in_data	: BYTE;
	pos		: BYTE;	
END_VAR
VAR
END_VAR
__IMPLEMENTATION__
IF pos=0 THEN
	IF  in_data.0 AND (NOT in_data.1) THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.0) AND in_data.1 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.0 AND in_data.1 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=1 THEN
	IF  in_data.2 AND (NOT in_data.3) THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.2) AND in_data.3 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.2 AND in_data.3 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=2 THEN
	IF  in_data.4 AND (NOT in_data.5) THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.4) AND in_data.5 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.4 AND in_data.5 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=3 THEN
	IF  in_data.6 AND (NOT in_data.7) THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.6) AND in_data.7 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.6 AND in_data.7 THEN
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		BYTE_TO_ProduktOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF


