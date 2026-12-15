__METADATA__
{
  "v3Meta": {
    "objectGuid": "547cbba2-ef6b-4149-bcf4-c2a1630d0bcf",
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
FUNCTION ProductOK_TO_WORD : WORD
(*
	Purpose     : Encodes eight product OK/NOT_OK/no-product statuses into a WORD (2 bits per product) for EtherNet/IP transfer.
	Called from : work_ethIP_mc_out
	Returns     : WORD
	Inputs      : P1, P2, P3, P4, P5, P6, P7, P8
*)
VAR_INPUT
	P1 : EN_ProductOk;
	P2 : EN_ProductOk;
	P3 : EN_ProductOk;
	P4 : EN_ProductOk;
	P5 : EN_ProductOk;
	P6 : EN_ProductOk;
	P7 : EN_ProductOk;
	P8 : EN_ProductOk;
END_VAR
VAR
	p1Temp: WORD;
	p2Temp: WORD;
END_VAR
__IMPLEMENTATION__
IF P1 =  EN_ProductOk.OK THEN
	p1Temp.0:= TRUE;
	p1Temp.1:= FALSE;
ELSIF P1 = EN_ProductOk.NOT_OK THEN
	p1Temp.0:= FALSE;
	p1Temp.1:= TRUE;
ELSIF  P1 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.0:= TRUE;
	p1Temp.1:= TRUE;
ELSE	
	p1Temp.0:= FALSE;
	p1Temp.1:= FALSE;
END_IF

IF P2 =  EN_ProductOk.OK THEN
	p1Temp.2:= TRUE;
	p1Temp.3:= FALSE;
ELSIF P2 = EN_ProductOk.NOT_OK THEN
	p1Temp.2:= FALSE;
	p1Temp.3:= TRUE;
ELSIF  P2 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.2:= TRUE;
	p1Temp.3:= TRUE;
ELSE	
	p1Temp.2:= FALSE;
	p1Temp.3:= FALSE;
END_IF

IF P3 =  EN_ProductOk.OK THEN
	p1Temp.4:= TRUE;
	p1Temp.5:= FALSE;
ELSIF P3 = EN_ProductOk.NOT_OK THEN
	p1Temp.4:= FALSE;
	p1Temp.5:= TRUE;
ELSIF P3 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.4:= TRUE;
	p1Temp.5:= TRUE;
ELSE	
	p1Temp.4:= FALSE;
	p1Temp.5:= FALSE;
END_IF

IF P4 =  EN_ProductOk.OK THEN
	p1Temp.6:= TRUE;
	p1Temp.7:= FALSE;
ELSIF P4 = EN_ProductOk.NOT_OK THEN
	p1Temp.6:= FALSE;
	p1Temp.7:= TRUE;
ELSIF P4 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.6:= TRUE;
	p1Temp.7:= TRUE;
ELSE	
	p1Temp.6:= FALSE;
	p1Temp.7:= FALSE;
END_IF

IF P5 =  EN_ProductOk.OK THEN
	p1Temp.8:= TRUE;
	p1Temp.9:= FALSE;
ELSIF P5 = EN_ProductOk.NOT_OK THEN
	p1Temp.8:= FALSE;
	p1Temp.9:= TRUE;
ELSIF P5 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.8:= TRUE;
	p1Temp.9:= TRUE;
ELSE	
	p1Temp.8:= FALSE;
	p1Temp.9:= FALSE;
END_IF

IF P6 =  EN_ProductOk.OK THEN
	p1Temp.10:= TRUE;
	p1Temp.11:= FALSE;
ELSIF P6 = EN_ProductOk.NOT_OK THEN
	p1Temp.10:= FALSE;
	p1Temp.11:= TRUE;
ELSIF P6 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.10:= TRUE;
	p1Temp.11:= TRUE;
ELSE	
	p1Temp.10:= FALSE;
	p1Temp.11:= FALSE;
END_IF

IF P7 =  EN_ProductOk.OK THEN
	p1Temp.12:= TRUE;
	p1Temp.13:= FALSE;
ELSIF P7 = EN_ProductOk.NOT_OK THEN
	p1Temp.12:= FALSE;
	p1Temp.13:= TRUE;
ELSIF P7 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.12:= TRUE;
	p1Temp.13:= TRUE;
ELSE	
	p1Temp.12:= FALSE;
	p1Temp.13:= FALSE;
END_IF

IF P8 =  EN_ProductOk.OK THEN
	p1Temp.14:= TRUE;
	p1Temp.15:= FALSE;
ELSIF P8 = EN_ProductOk.NOT_OK THEN
	p1Temp.14:= FALSE;
	p1Temp.15:= TRUE;
ELSIF P8 = EN_ProductOk.NO_PRODUCT_MODE THEN
	p1Temp.14:= TRUE;
	p1Temp.15:= TRUE;
ELSE	
	p1Temp.14:= FALSE;
	p1Temp.15:= FALSE;
END_IF

ProductOK_TO_WORD:= p1Temp;
