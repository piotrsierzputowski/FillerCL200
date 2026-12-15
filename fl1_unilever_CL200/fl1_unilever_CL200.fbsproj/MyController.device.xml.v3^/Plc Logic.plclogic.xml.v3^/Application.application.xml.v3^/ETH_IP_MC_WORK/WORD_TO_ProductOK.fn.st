__METADATA__
{
  "v3Meta": {
    "objectGuid": "db7fd5aa-c801-41da-b101-f92d8995c804",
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
FUNCTION WORD_TO_ProductOK : EN_ProductOk
(*
	Purpose     : Decodes a 2-bit product status from a WORD at the given position into OK, NOT_OK or NO_PRODUCT_MODE.
	Called from : work_ethIP_mc_in
	Returns     : EN_ProductOk
	Inputs      : in_data, pos
*)
VAR_INPUT
	in_data	: WORD;
	pos		: WORD;	
END_VAR
(*VAR_IN_OUT
	pOut : EN_ProductOk;
END_VAR*)
VAR
END_VAR
__IMPLEMENTATION__
IF pos=0 THEN
	IF  in_data.0 AND (NOT in_data.1) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.0) AND in_data.1 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.0 AND in_data.1 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=1 THEN
	IF  in_data.2 AND (NOT in_data.3) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.2) AND in_data.3 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.2 AND in_data.3 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=2 THEN
	IF  in_data.4 AND (NOT in_data.5) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.4) AND in_data.5 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.4 AND in_data.5 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=3 THEN
	IF  in_data.6 AND (NOT in_data.7) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.6) AND in_data.7 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.6 AND in_data.7 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=4 THEN
	IF  in_data.8 AND (NOT in_data.9) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.8) AND in_data.9 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.8 AND in_data.9 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=5 THEN
	IF  in_data.10 AND (NOT in_data.11) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.10) AND in_data.11 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.10 AND in_data.11 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=6 THEN
	IF  in_data.12 AND (NOT in_data.13) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.12) AND in_data.13 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.12 AND in_data.13 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

IF pos=7 THEN
	IF  in_data.14 AND (NOT in_data.15) THEN
		WORD_TO_ProductOK:= EN_ProductOk.OK;
	ELSIF (NOT in_data.14) AND in_data.15 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NOT_OK;
	ELSIF in_data.14 AND in_data.15 THEN
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	ELSE
		WORD_TO_ProductOK:= EN_ProductOk.NO_PRODUCT_MODE;
	END_IF	
END_IF

