__METADATA__
{
  "v3Meta": {
    "objectGuid": "d8bafa4c-f4b8-4fb2-bc41-487a02720b59",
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
FUNCTION ProduktOK_TO_BYTE : BYTE
VAR_INPUT
	P1 : EN_ProductOk;
	P2 : EN_ProductOk;
	P3 : EN_ProductOk;
	P4 : EN_ProductOk;
END_VAR
VAR
	p1Temp: BYTE;
	p2Temp: BYTE;
	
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

