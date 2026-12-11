__METADATA__
{
  "v3Meta": {
    "objectGuid": "b4b89411-72b9-447b-b6ae-102270befb91",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD allProductsNotOkStationIn : BOOL
VAR_INPUT
	udiNumberOfProducts : UDINT;
END_VAR

VAR
	i: UDINT;
END_VAR
__IMPLEMENTATION__
allProductsNotOkStationIn:= TRUE;
IF udiNumberOfProducts > Const_udiMaxNumberOfProducts THEN
	udiNumberOfProducts:= Const_udiMaxNumberOfProducts;
END_IF
FOR i := 1 TO udiNumberOfProducts DO
	IF THIS^.stationDataInterface.StationIn.ProductOk[i] = EN_ProductOk.OK THEN
		allProductsNotOkStationIn:=FALSE;
		EXIT;
	END_IF	
END_FOR
